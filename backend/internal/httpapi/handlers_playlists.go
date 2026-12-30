package httpapi

import (
	"errors"
	"net/http"
	"strings"
	"time"

	"github.com/google/uuid"
	"github.com/mediaflow/backend/internal/models"
	"github.com/mediaflow/backend/internal/store"
)

type upsertPlaylistRequest struct {
	Name        string                   `json:"name"`
	Description string                   `json:"description"`
	Items       []models.PlaylistItemRef `json:"items"`
	IsDeleted   bool                     `json:"isDeleted"`
}

type syncPlaylistsRequest struct {
	UpdatedSince *time.Time `json:"updatedSince"`
	Playlists    []struct {
		ClientPlaylistID string                   `json:"clientPlaylistId"`
		Name             string                   `json:"name"`
		Description      string                   `json:"description"`
		Items            []models.PlaylistItemRef `json:"items"`
		IsDeleted        bool                     `json:"isDeleted"`
	} `json:"playlists"`
}

func (s *Server) handleListPlaylists(w http.ResponseWriter, r *http.Request) {
	claims := claimsFrom(r)
	var since *time.Time
	if raw := r.URL.Query().Get("updatedSince"); raw != "" {
		t, err := time.Parse(time.RFC3339, raw)
		if err != nil {
			writeError(w, http.StatusBadRequest, "updatedSince must be RFC3339")
			return
		}
		since = &t
	}
	list, err := s.store.ListPlaylists(r.Context(), claims.UserID, since)
	if err != nil {
		writeError(w, http.StatusInternalServerError, "failed to list playlists")
		return
	}
	writeJSON(w, http.StatusOK, map[string]any{"playlists": list})
}

func (s *Server) handleUpsertPlaylist(w http.ResponseWriter, r *http.Request) {
	claims := claimsFrom(r)
	clientID := strings.TrimSpace(r.PathValue("clientId"))
	if clientID == "" {
		writeError(w, http.StatusBadRequest, "clientId is required")
		return
	}
	var req upsertPlaylistRequest
	if err := s.decodeJSON(w, r, &req); err != nil {
		writeError(w, http.StatusBadRequest, err.Error())
		return
	}
	name := strings.TrimSpace(req.Name)
	if name == "" && !req.IsDeleted {
		writeError(w, http.StatusBadRequest, "playlist name is required")
		return
	}

	out, err := s.store.UpsertPlaylist(r.Context(), models.CloudPlaylist{
		ID:               uuid.NewString(),
		UserID:           claims.UserID,
		ClientPlaylistID: clientID,
		Name:             name,
		Description:      strings.TrimSpace(req.Description),
		Items:            req.Items,
		IsDeleted:        req.IsDeleted,
	})
	if err != nil {
		writeError(w, http.StatusInternalServerError, "failed to save playlist")
		return
	}
	writeJSON(w, http.StatusOK, out)
}

func (s *Server) handleSyncPlaylists(w http.ResponseWriter, r *http.Request) {
	claims := claimsFrom(r)
	var req syncPlaylistsRequest
	if err := s.decodeJSON(w, r, &req); err != nil {
		writeError(w, http.StatusBadRequest, err.Error())
		return
	}
	for _, incoming := range req.Playlists {
		if strings.TrimSpace(incoming.ClientPlaylistID) == "" {
			writeError(w, http.StatusBadRequest, "each playlist requires clientPlaylistId")
			return
		}
		_, err := s.store.UpsertPlaylist(r.Context(), models.CloudPlaylist{
			ID:               uuid.NewString(),
			UserID:           claims.UserID,
			ClientPlaylistID: strings.TrimSpace(incoming.ClientPlaylistID),
			Name:             strings.TrimSpace(incoming.Name),
			Description:      strings.TrimSpace(incoming.Description),
			Items:            incoming.Items,
			IsDeleted:        incoming.IsDeleted,
		})
		if err != nil {
			writeError(w, http.StatusInternalServerError, "failed to sync playlists")
			return
		}
	}

	remote, err := s.store.ListPlaylists(r.Context(), claims.UserID, req.UpdatedSince)
	if err != nil {
		writeError(w, http.StatusInternalServerError, "failed to fetch synced playlists")
		return
	}
	writeJSON(w, http.StatusOK, map[string]any{
		"playlists":  remote,
		"serverTime": time.Now().UTC(),
	})
}

func (s *Server) handleDeletePlaylist(w http.ResponseWriter, r *http.Request) {
	claims := claimsFrom(r)
	clientID := strings.TrimSpace(r.PathValue("clientId"))
	err := s.store.DeletePlaylist(r.Context(), claims.UserID, clientID)
	if errors.Is(err, store.ErrNotFound) {
		writeError(w, http.StatusNotFound, "playlist not found")
		return
	}
	if err != nil {
		writeError(w, http.StatusInternalServerError, "failed to delete playlist")
		return
	}
	w.WriteHeader(http.StatusNoContent)
}
