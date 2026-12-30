package models

import (
	"encoding/json"
	"time"
)

type User struct {
	ID           string    `json:"id"`
	Email        string    `json:"email"`
	DisplayName  string    `json:"displayName"`
	PasswordHash string    `json:"-"`
	CreatedAt    time.Time `json:"createdAt"`
	UpdatedAt    time.Time `json:"updatedAt"`
}

type Device struct {
	ID         string     `json:"id"`
	UserID     string     `json:"userId"`
	DeviceName string     `json:"deviceName"`
	Platform   string     `json:"platform"` // android | ios | other
	AppVersion string     `json:"appVersion"`
	LastSeenAt time.Time  `json:"lastSeenAt"`
	RevokedAt  *time.Time `json:"revokedAt,omitempty"`
	CreatedAt  time.Time  `json:"createdAt"`
}

// PlaylistItemRef stores portable metadata references only (never raw media files).
type PlaylistItemRef struct {
	FileName   string `json:"fileName"`
	FolderHint string `json:"folderHint,omitempty"`
	DurationMs int64  `json:"durationMs"`
	FileSize   int64  `json:"fileSize"`
	MediaType  string `json:"mediaType"` // video | audio
	OrderIndex int    `json:"orderIndex"`
}

type CloudPlaylist struct {
	ID               string            `json:"id"`
	UserID           string            `json:"userId"`
	ClientPlaylistID string            `json:"clientPlaylistId"`
	Name             string            `json:"name"`
	Description      string            `json:"description"`
	Items            []PlaylistItemRef `json:"items"`
	Version          int               `json:"version"`
	IsDeleted        bool              `json:"isDeleted"`
	UpdatedAt        time.Time         `json:"updatedAt"`
	CreatedAt        time.Time         `json:"createdAt"`
}

type SyncedPreference struct {
	UserID    string          `json:"userId"`
	PrefKey   string          `json:"prefKey"`
	Payload   json.RawMessage `json:"payload"`
	Version   int             `json:"version"`
	UpdatedAt time.Time       `json:"updatedAt"`
}

type BackupMetadata struct {
	ID             string          `json:"id"`
	UserID         string          `json:"userId"`
	DeviceID       *string         `json:"deviceId,omitempty"`
	Label          string          `json:"label"`
	ChecksumSHA256 string          `json:"checksumSha256"`
	SizeBytes      int64           `json:"sizeBytes"`
	SchemaVersion  int             `json:"schemaVersion"`
	Snapshot       json.RawMessage `json:"snapshot,omitempty"`
	CreatedAt      time.Time       `json:"createdAt"`
}
