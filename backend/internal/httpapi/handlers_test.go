package httpapi_test

import (
	"bytes"
	"encoding/json"
	"net/http"
	"net/http/httptest"
	"testing"
	"time"

	"github.com/mediaflow/backend/internal/auth"
	"github.com/mediaflow/backend/internal/httpapi"
	"github.com/mediaflow/backend/internal/store"
)

func newTestServer() http.Handler {
	mem := store.NewMemoryStore()
	mgr := auth.NewManager("test-secret-key-at-least-32-bytes!", time.Hour)
	srv := httpapi.NewServer(mem, mgr, "*", 2<<20)
	return srv.Routes()
}

func doJSON(t *testing.T, handler http.Handler, method, path, token string, body any) *httptest.ResponseRecorder {
	t.Helper()
	var buf bytes.Buffer
	if body != nil {
		if err := json.NewEncoder(&buf).Encode(body); err != nil {
			t.Fatalf("encode body: %v", err)
		}
	}
	req := httptest.NewRequest(method, path, &buf)
	req.Header.Set("Content-Type", "application/json")
	if token != "" {
		req.Header.Set("Authorization", "Bearer "+token)
	}
	rec := httptest.NewRecorder()
	handler.ServeHTTP(rec, req)
	return rec
}

func TestEndToEndSyncFlow(t *testing.T) {
	srv := newTestServer()

	// Health check
	rec := doJSON(t, srv, http.MethodGet, "/healthz", "", nil)
	if rec.Code != http.StatusOK {
		t.Fatalf("healthz expected 200, got %d: %s", rec.Code, rec.Body.String())
	}

	// Unauthenticated playlists rejected
	rec = doJSON(t, srv, http.MethodGet, "/api/v1/playlists", "", nil)
	if rec.Code != http.StatusUnauthorized {
		t.Fatalf("expected 401 without token, got %d", rec.Code)
	}

	// Register
	rec = doJSON(t, srv, http.MethodPost, "/api/v1/auth/register", "", map[string]string{
		"email":       "listener@example.com",
		"displayName": "Alex",
		"password":    "StrongPass123",
	})
	if rec.Code != http.StatusCreated {
		t.Fatalf("register expected 201, got %d: %s", rec.Code, rec.Body.String())
	}
	var authResp struct {
		Token string `json:"token"`
	}
	if err := json.Unmarshal(rec.Body.Bytes(), &authResp); err != nil {
		t.Fatalf("unmarshal register: %v", err)
	}
	if authResp.Token == "" {
		t.Fatal("expected non-empty JWT token")
	}

	// Register device
	rec = doJSON(t, srv, http.MethodPost, "/api/v1/devices", authResp.Token, map[string]string{
		"id":         "dev-pixel-9",
		"deviceName": "Pixel 9 Pro",
		"platform":   "android",
		"appVersion": "1.0.0",
	})
	if rec.Code != http.StatusOK {
		t.Fatalf("register device expected 200, got %d: %s", rec.Code, rec.Body.String())
	}

	// Sync playlists
	rec = doJSON(t, srv, http.MethodPost, "/api/v1/playlists/sync", authResp.Token, map[string]any{
		"playlists": []map[string]any{
			{
				"clientPlaylistId": "pl-roadtrip",
				"name":             "Roadtrip Mix",
				"description":      "High-res FLAC drives",
				"items": []map[string]any{
					{
						"fileName":   "track01.flac",
						"folderHint": "Music",
						"durationMs": 241000,
						"fileSize":   34000000,
						"mediaType":  "audio",
						"orderIndex": 0,
					},
				},
			},
		},
	})
	if rec.Code != http.StatusOK {
		t.Fatalf("sync playlists expected 200, got %d: %s", rec.Code, rec.Body.String())
	}
	var syncResp struct {
		Playlists []struct {
			ClientPlaylistID string `json:"clientPlaylistId"`
			Version          int    `json:"version"`
		} `json:"playlists"`
	}
	_ = json.Unmarshal(rec.Body.Bytes(), &syncResp)
	if len(syncResp.Playlists) != 1 || syncResp.Playlists[0].ClientPlaylistID != "pl-roadtrip" {
		t.Fatalf("unexpected synced playlists: %+v", syncResp.Playlists)
	}

	// Preferences upsert
	rec = doJSON(t, srv, http.MethodPut, "/api/v1/preferences/equalizer", authResp.Token, map[string]any{
		"payload": map[string]any{
			"preset": "Deep Bass",
			"bands":  []float64{6, 5, 4, 2, 0, 0, 1, 2, 2, 1},
		},
	})
	if rec.Code != http.StatusOK {
		t.Fatalf("upsert pref expected 200, got %d: %s", rec.Code, rec.Body.String())
	}

	// Backup create + fetch + delete
	rec = doJSON(t, srv, http.MethodPost, "/api/v1/backups", authResp.Token, map[string]any{
		"deviceId":      "dev-pixel-9",
		"label":         "Pre-upgrade snapshot",
		"schemaVersion": 1,
		"snapshot":      map[string]any{"playlists": []string{"pl-roadtrip"}, "theme": "amoled"},
	})
	if rec.Code != http.StatusCreated {
		t.Fatalf("create backup expected 201, got %d: %s", rec.Code, rec.Body.String())
	}
	var backupResp struct {
		ID             string `json:"id"`
		ChecksumSHA256 string `json:"checksumSha256"`
	}
	_ = json.Unmarshal(rec.Body.Bytes(), &backupResp)
	if len(backupResp.ChecksumSHA256) != 64 {
		t.Fatalf("expected 64-char sha256 checksum, got %q", backupResp.ChecksumSHA256)
	}

	rec = doJSON(t, srv, http.MethodGet, "/api/v1/backups/"+backupResp.ID, authResp.Token, nil)
	if rec.Code != http.StatusOK {
		t.Fatalf("get backup expected 200, got %d", rec.Code)
	}

	rec = doJSON(t, srv, http.MethodDelete, "/api/v1/playlists/pl-roadtrip", authResp.Token, nil)
	if rec.Code != http.StatusNoContent {
		t.Fatalf("delete playlist expected 204, got %d", rec.Code)
	}

	rec = doJSON(t, srv, http.MethodDelete, "/api/v1/devices/dev-pixel-9", authResp.Token, nil)
	if rec.Code != http.StatusNoContent {
		t.Fatalf("revoke device expected 204, got %d", rec.Code)
	}
}

func TestSecurityHardeningControls(t *testing.T) {
	mem := store.NewMemoryStore()
	mgr := auth.NewManager("test-secret-key-at-least-32-bytes!", time.Hour)
	srv := httpapi.NewServer(mem, mgr, "", 2<<20).Routes()

	// Reject >72-byte passwords cleanly (L3)
	longPass := string(bytes.Repeat([]byte("a"), 73))
	rec := doJSON(t, srv, http.MethodPost, "/api/v1/auth/register", "", map[string]string{
		"email":       "long@example.com",
		"displayName": "Long",
		"password":    longPass,
	})
	if rec.Code != http.StatusBadRequest {
		t.Fatalf("expected 400 for 73-byte password, got %d", rec.Code)
	}

	// Register User A & User B
	recA := doJSON(t, srv, http.MethodPost, "/api/v1/auth/register", "", map[string]string{
		"email": "a@example.com", "displayName": "Alice", "password": "Password123!",
	})
	recB := doJSON(t, srv, http.MethodPost, "/api/v1/auth/register", "", map[string]string{
		"email": "b@example.com", "displayName": "Bob", "password": "Password123!",
	})
	var authA, authB struct {
		Token string `json:"token"`
	}
	_ = json.Unmarshal(recA.Body.Bytes(), &authA)
	_ = json.Unmarshal(recB.Body.Bytes(), &authB)

	// User A registers dev-shared-id
	rec = doJSON(t, srv, http.MethodPost, "/api/v1/devices", authA.Token, map[string]string{
		"id": "dev-shared-id", "deviceName": "Alice Phone", "platform": "android", "appVersion": "1.0.9",
	})
	if rec.Code != http.StatusOK {
		t.Fatalf("Alice register device expected 200, got %d: %s", rec.Code, rec.Body.String())
	}

	// Alice signs in bound to her owned device
	recLoginA := doJSON(t, srv, http.MethodPost, "/api/v1/auth/login", "", map[string]string{
		"email": "a@example.com", "password": "Password123!", "deviceId": "dev-shared-id",
	})
	if recLoginA.Code != http.StatusOK {
		t.Fatalf("Alice login expected 200, got %d", recLoginA.Code)
	}
	var loginA struct {
		Token string `json:"token"`
	}
	_ = json.Unmarshal(recLoginA.Body.Bytes(), &loginA)

	// H1: User B cannot overwrite or steal User A's device ID
	rec = doJSON(t, srv, http.MethodPost, "/api/v1/devices", authB.Token, map[string]string{
		"id": "dev-shared-id", "deviceName": "Evil Phone", "platform": "android", "appVersion": "1.0.9",
	})
	if rec.Code != http.StatusConflict {
		t.Fatalf("H1 expected 409 Conflict for cross-tenant device id, got %d", rec.Code)
	}

	// M3: User B cannot associate backup with User A's device ID
	rec = doJSON(t, srv, http.MethodPost, "/api/v1/backups", authB.Token, map[string]any{
		"deviceId": "dev-shared-id", "label": "Probe", "snapshot": map[string]any{"ok": true},
	})
	if rec.Code != http.StatusBadRequest {
		t.Fatalf("M3 expected 400 for cross-tenant deviceId in backup, got %d", rec.Code)
	}

	// M1: Revoking User A's device invalidates device-bound JWT immediately
	rec = doJSON(t, srv, http.MethodDelete, "/api/v1/devices/dev-shared-id", loginA.Token, nil)
	if rec.Code != http.StatusNoContent {
		t.Fatalf("revoke expected 204, got %d", rec.Code)
	}
	rec = doJSON(t, srv, http.MethodGet, "/api/v1/playlists", loginA.Token, nil)
	if rec.Code != http.StatusUnauthorized {
		t.Fatalf("M1 expected 401 after device revocation, got %d", rec.Code)
	}

	// L5: No wildcard CORS header when allowedOrigins is empty, and generic JSON error
	req := httptest.NewRequest(http.MethodPost, "/api/v1/auth/login", bytes.NewBufferString(`{"unknownField":123}`))
	req.Header.Set("Origin", "https://evil.example")
	req.Header.Set("Content-Type", "application/json")
	w := httptest.NewRecorder()
	srv.ServeHTTP(w, req)
	if got := w.Header().Get("Access-Control-Allow-Origin"); got != "" {
		t.Fatalf("L5 expected no CORS header for disallowed origin, got %q", got)
	}
	if w.Header().Get("X-Content-Type-Options") != "nosniff" {
		t.Fatal("expected X-Content-Type-Options: nosniff")
	}
	if bytes.Contains(w.Body.Bytes(), []byte("unknownField")) {
		t.Fatalf("L5 expected generic JSON error without echoing field names, got %s", w.Body.String())
	}
}
