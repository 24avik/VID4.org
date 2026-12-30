package httpapi

import (
	"context"
	"encoding/json"
	"errors"
	"io"
	"net/http"
	"strings"
	"time"

	"github.com/mediaflow/backend/internal/auth"
	"github.com/mediaflow/backend/internal/store"
)

type ctxKey string

const claimsCtxKey ctxKey = "mediaflow_claims"

type Server struct {
	store           store.Store
	auth            *auth.Manager
	allowedOrigins  map[string]struct{}
	allowAllOrigins bool
	maxRequestBytes int64
	loginLimiter    *simpleRateLimiter
	registerLimiter *simpleRateLimiter
}

func NewServer(s store.Store, authMgr *auth.Manager, allowedOrigins string, maxBytes int64) *Server {
	allowMap := make(map[string]struct{})
	allowAll := false
	for _, raw := range strings.Split(allowedOrigins, ",") {
		o := strings.TrimSpace(raw)
		if o == "" {
			continue
		}
		if o == "*" {
			allowAll = true
			continue
		}
		allowMap[o] = struct{}{}
	}
	return &Server{
		store:           s,
		auth:            authMgr,
		allowedOrigins:  allowMap,
		allowAllOrigins: allowAll,
		maxRequestBytes: maxBytes,
		loginLimiter:    newRateLimiter(10, time.Minute),
		registerLimiter: newRateLimiter(5, time.Minute),
	}
}

func (s *Server) Routes() http.Handler {
	mux := http.NewServeMux()

	// Health / readiness (unauthenticated)
	mux.HandleFunc("GET /healthz", s.handleHealth)

	// Auth
	mux.HandleFunc("POST /api/v1/auth/register", s.handleRegister)
	mux.HandleFunc("POST /api/v1/auth/login", s.handleLogin)
	mux.Handle("GET /api/v1/auth/me", s.requireAuth(http.HandlerFunc(s.handleMe)))

	// Devices
	mux.Handle("GET /api/v1/devices", s.requireAuth(http.HandlerFunc(s.handleListDevices)))
	mux.Handle("POST /api/v1/devices", s.requireAuth(http.HandlerFunc(s.handleRegisterDevice)))
	mux.Handle("DELETE /api/v1/devices/{id}", s.requireAuth(http.HandlerFunc(s.handleRevokeDevice)))

	// Cloud Playlists (metadata only — never raw media files)
	mux.Handle("GET /api/v1/playlists", s.requireAuth(http.HandlerFunc(s.handleListPlaylists)))
	mux.Handle("PUT /api/v1/playlists/{clientId}", s.requireAuth(http.HandlerFunc(s.handleUpsertPlaylist)))
	mux.Handle("POST /api/v1/playlists/sync", s.requireAuth(http.HandlerFunc(s.handleSyncPlaylists)))
	mux.Handle("DELETE /api/v1/playlists/{clientId}", s.requireAuth(http.HandlerFunc(s.handleDeletePlaylist)))

	// Synced Preferences (theme, EQ presets, video presets, gesture settings)
	mux.Handle("GET /api/v1/preferences", s.requireAuth(http.HandlerFunc(s.handleListPreferences)))
	mux.Handle("PUT /api/v1/preferences/{key}", s.requireAuth(http.HandlerFunc(s.handleUpsertPreference)))

	// Backup metadata + JSON snapshot export/restore
	mux.Handle("GET /api/v1/backups", s.requireAuth(http.HandlerFunc(s.handleListBackups)))
	mux.Handle("POST /api/v1/backups", s.requireAuth(http.HandlerFunc(s.handleCreateBackup)))
	mux.Handle("GET /api/v1/backups/{id}", s.requireAuth(http.HandlerFunc(s.handleGetBackup)))
	mux.Handle("DELETE /api/v1/backups/{id}", s.requireAuth(http.HandlerFunc(s.handleDeleteBackup)))

	return s.securityAndCorsMiddleware(mux)
}

func (s *Server) handleHealth(w http.ResponseWriter, r *http.Request) {
	if err := s.store.Ping(r.Context()); err != nil {
		writeError(w, http.StatusServiceUnavailable, "database unavailable")
		return
	}
	writeJSON(w, http.StatusOK, map[string]string{
		"status":  "ok",
		"service": "mediaflow-sync",
	})
}

func (s *Server) securityAndCorsMiddleware(next http.Handler) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("X-Content-Type-Options", "nosniff")
		w.Header().Set("X-Frame-Options", "DENY")
		w.Header().Set("Referrer-Policy", "no-referrer")
		if strings.HasPrefix(r.URL.Path, "/api/") {
			w.Header().Set("Cache-Control", "no-store")
		}

		reqOrigin := r.Header.Get("Origin")
		if reqOrigin != "" {
			if s.allowAllOrigins {
				w.Header().Set("Access-Control-Allow-Origin", "*")
			} else if _, ok := s.allowedOrigins[reqOrigin]; ok {
				w.Header().Set("Access-Control-Allow-Origin", reqOrigin)
				w.Header().Set("Vary", "Origin")
			}
		}
		if r.Method == http.MethodOptions {
			w.Header().Set("Access-Control-Allow-Headers", "Authorization, Content-Type")
			w.Header().Set("Access-Control-Allow-Methods", "GET, POST, PUT, DELETE, OPTIONS")
			w.WriteHeader(http.StatusNoContent)
			return
		}
		next.ServeHTTP(w, r)
	})
}

func (s *Server) requireAuth(next http.Handler) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		header := r.Header.Get("Authorization")
		if !strings.HasPrefix(header, "Bearer ") {
			writeError(w, http.StatusUnauthorized, "missing bearer token")
			return
		}
		raw := strings.TrimSpace(strings.TrimPrefix(header, "Bearer "))
		claims, err := s.auth.ParseToken(raw)
		if err != nil {
			writeError(w, http.StatusUnauthorized, "invalid or expired token")
			return
		}
		if _, err := s.store.GetUserByID(r.Context(), claims.UserID); err != nil {
			writeError(w, http.StatusUnauthorized, "invalid or expired token")
			return
		}
		if claims.DeviceID != "" {
			dev, err := s.store.GetDevice(r.Context(), claims.UserID, claims.DeviceID)
			if err != nil || dev.RevokedAt != nil {
				writeError(w, http.StatusUnauthorized, "device session revoked")
				return
			}
		}
		ctx := context.WithValue(r.Context(), claimsCtxKey, claims)
		next.ServeHTTP(w, r.WithContext(ctx))
	})
}

func claimsFrom(r *http.Request) *auth.Claims {
	c, _ := r.Context().Value(claimsCtxKey).(*auth.Claims)
	return c
}

func (s *Server) decodeJSON(w http.ResponseWriter, r *http.Request, dst any) error {
	r.Body = http.MaxBytesReader(w, r.Body, s.maxRequestBytes)
	dec := json.NewDecoder(r.Body)
	dec.DisallowUnknownFields()
	if err := dec.Decode(dst); err != nil {
		var maxErr *http.MaxBytesError
		if errors.As(err, &maxErr) {
			return errors.New("request body too large")
		}
		return errors.New("invalid JSON request body")
	}
	if err := dec.Decode(&struct{}{}); err != io.EOF {
		return errors.New("request body must contain a single JSON object")
	}
	return nil
}

func writeJSON(w http.ResponseWriter, status int, payload any) {
	w.Header().Set("Content-Type", "application/json; charset=utf-8")
	w.WriteHeader(status)
	_ = json.NewEncoder(w).Encode(payload)
}

func writeError(w http.ResponseWriter, status int, msg string) {
	writeJSON(w, status, map[string]string{"error": msg})
}
