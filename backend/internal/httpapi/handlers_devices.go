package httpapi

import (
	"errors"
	"net/http"
	"strings"

	"github.com/google/uuid"
	"github.com/mediaflow/backend/internal/models"
	"github.com/mediaflow/backend/internal/store"
)

type registerDeviceRequest struct {
	ID         string `json:"id"`
	DeviceName string `json:"deviceName"`
	Platform   string `json:"platform"`
	AppVersion string `json:"appVersion"`
}

func (s *Server) handleListDevices(w http.ResponseWriter, r *http.Request) {
	claims := claimsFrom(r)
	devices, err := s.store.ListDevices(r.Context(), claims.UserID)
	if err != nil {
		writeError(w, http.StatusInternalServerError, "failed to list devices")
		return
	}
	writeJSON(w, http.StatusOK, map[string]any{"devices": devices})
}

func (s *Server) handleRegisterDevice(w http.ResponseWriter, r *http.Request) {
	claims := claimsFrom(r)
	var req registerDeviceRequest
	if err := s.decodeJSON(w, r, &req); err != nil {
		writeError(w, http.StatusBadRequest, err.Error())
		return
	}
	name := strings.TrimSpace(req.DeviceName)
	if name == "" {
		writeError(w, http.StatusBadRequest, "deviceName is required")
		return
	}
	platform := strings.ToLower(strings.TrimSpace(req.Platform))
	if platform != "android" && platform != "ios" {
		platform = "other"
	}
	deviceID := strings.TrimSpace(req.ID)
	if deviceID == "" {
		deviceID = uuid.NewString()
	} else if len(deviceID) > 36 {
		writeError(w, http.StatusBadRequest, "invalid device id")
		return
	}
	appVersion := strings.TrimSpace(req.AppVersion)
	if appVersion == "" {
		appVersion = "1.0.0"
	}

	device, err := s.store.UpsertDevice(r.Context(), models.Device{
		ID:         deviceID,
		UserID:     claims.UserID,
		DeviceName: name,
		Platform:   platform,
		AppVersion: appVersion,
	})
	if errors.Is(err, store.ErrConflict) {
		writeError(w, http.StatusConflict, "device id already registered to another account")
		return
	}
	if err != nil {
		writeError(w, http.StatusInternalServerError, "failed to register device")
		return
	}
	writeJSON(w, http.StatusOK, device)
}

func (s *Server) handleRevokeDevice(w http.ResponseWriter, r *http.Request) {
	claims := claimsFrom(r)
	deviceID := r.PathValue("id")
	if deviceID == "" {
		writeError(w, http.StatusBadRequest, "device id is required")
		return
	}
	err := s.store.RevokeDevice(r.Context(), claims.UserID, deviceID)
	if errors.Is(err, store.ErrNotFound) {
		writeError(w, http.StatusNotFound, "device not found")
		return
	}
	if err != nil {
		writeError(w, http.StatusInternalServerError, "failed to revoke device")
		return
	}
	w.WriteHeader(http.StatusNoContent)
}
