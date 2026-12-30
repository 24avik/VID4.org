package httpapi

import (
	"crypto/sha256"
	"encoding/hex"
	"encoding/json"
	"errors"
	"net/http"
	"strings"

	"github.com/google/uuid"
	"github.com/mediaflow/backend/internal/models"
	"github.com/mediaflow/backend/internal/store"
)

type upsertPrefRequest struct {
	Payload json.RawMessage `json:"payload"`
}

func (s *Server) handleListPreferences(w http.ResponseWriter, r *http.Request) {
	claims := claimsFrom(r)
	prefs, err := s.store.ListPreferences(r.Context(), claims.UserID)
	if err != nil {
		writeError(w, http.StatusInternalServerError, "failed to list preferences")
		return
	}
	writeJSON(w, http.StatusOK, map[string]any{"preferences": prefs})
}

func (s *Server) handleUpsertPreference(w http.ResponseWriter, r *http.Request) {
	claims := claimsFrom(r)
	key := strings.TrimSpace(r.PathValue("key"))
	if key == "" || len(key) > 120 {
		writeError(w, http.StatusBadRequest, "valid preference key is required")
		return
	}
	var req upsertPrefRequest
	if err := s.decodeJSON(w, r, &req); err != nil {
		writeError(w, http.StatusBadRequest, err.Error())
		return
	}
	if len(req.Payload) == 0 || !json.Valid(req.Payload) {
		writeError(w, http.StatusBadRequest, "valid JSON payload is required")
		return
	}

	out, err := s.store.UpsertPreference(r.Context(), models.SyncedPreference{
		UserID:  claims.UserID,
		PrefKey: key,
		Payload: req.Payload,
	})
	if err != nil {
		writeError(w, http.StatusInternalServerError, "failed to save preference")
		return
	}
	writeJSON(w, http.StatusOK, out)
}

type createBackupRequest struct {
	DeviceID      *string         `json:"deviceId"`
	Label         string          `json:"label"`
	SchemaVersion int             `json:"schemaVersion"`
	Snapshot      json.RawMessage `json:"snapshot"`
}

func (s *Server) handleListBackups(w http.ResponseWriter, r *http.Request) {
	claims := claimsFrom(r)
	backups, err := s.store.ListBackups(r.Context(), claims.UserID)
	if err != nil {
		writeError(w, http.StatusInternalServerError, "failed to list backups")
		return
	}
	writeJSON(w, http.StatusOK, map[string]any{"backups": backups})
}

func (s *Server) handleCreateBackup(w http.ResponseWriter, r *http.Request) {
	claims := claimsFrom(r)
	var req createBackupRequest
	if err := s.decodeJSON(w, r, &req); err != nil {
		writeError(w, http.StatusBadRequest, err.Error())
		return
	}
	label := strings.TrimSpace(req.Label)
	if label == "" {
		writeError(w, http.StatusBadRequest, "label is required")
		return
	}
	if len(req.Snapshot) == 0 || !json.Valid(req.Snapshot) {
		writeError(w, http.StatusBadRequest, "valid JSON snapshot is required")
		return
	}
	const maxBackupsPerUser = 20
	existingBackups, err := s.store.ListBackups(r.Context(), claims.UserID)
	if err != nil {
		writeError(w, http.StatusInternalServerError, "failed to check backup quota")
		return
	}
	if len(existingBackups) >= maxBackupsPerUser {
		writeError(w, http.StatusTooManyRequests, "backup limit reached; delete older backups first")
		return
	}

	var validatedDeviceID *string
	if req.DeviceID != nil && strings.TrimSpace(*req.DeviceID) != "" {
		devID := strings.TrimSpace(*req.DeviceID)
		dev, derr := s.store.GetDevice(r.Context(), claims.UserID, devID)
		if derr != nil || dev.RevokedAt != nil {
			writeError(w, http.StatusBadRequest, "invalid deviceId")
			return
		}
		validatedDeviceID = &devID
	}

	schemaVersion := req.SchemaVersion
	if schemaVersion <= 0 {
		schemaVersion = 1
	}

	sum := sha256.Sum256(req.Snapshot)
	out, err := s.store.CreateBackup(r.Context(), models.BackupMetadata{
		ID:             uuid.NewString(),
		UserID:         claims.UserID,
		DeviceID:       validatedDeviceID,
		Label:          label,
		ChecksumSHA256: hex.EncodeToString(sum[:]),
		SizeBytes:      int64(len(req.Snapshot)),
		SchemaVersion:  schemaVersion,
		Snapshot:       req.Snapshot,
	})
	if err != nil {
		writeError(w, http.StatusInternalServerError, "failed to save backup")
		return
	}
	writeJSON(w, http.StatusCreated, out)
}

func (s *Server) handleGetBackup(w http.ResponseWriter, r *http.Request) {
	claims := claimsFrom(r)
	id := r.PathValue("id")
	b, err := s.store.GetBackup(r.Context(), claims.UserID, id)
	if errors.Is(err, store.ErrNotFound) {
		writeError(w, http.StatusNotFound, "backup not found")
		return
	}
	if err != nil {
		writeError(w, http.StatusInternalServerError, "failed to load backup")
		return
	}
	writeJSON(w, http.StatusOK, b)
}

func (s *Server) handleDeleteBackup(w http.ResponseWriter, r *http.Request) {
	claims := claimsFrom(r)
	id := r.PathValue("id")
	err := s.store.DeleteBackup(r.Context(), claims.UserID, id)
	if errors.Is(err, store.ErrNotFound) {
		writeError(w, http.StatusNotFound, "backup not found")
		return
	}
	if err != nil {
		writeError(w, http.StatusInternalServerError, "failed to delete backup")
		return
	}
	w.WriteHeader(http.StatusNoContent)
}
