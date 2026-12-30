package store

import (
	"context"
	"errors"
	"time"

	"github.com/mediaflow/backend/internal/models"
)

var (
	ErrNotFound = errors.New("record not found")
	ErrConflict = errors.New("record already exists")
)

type Store interface {
	Ping(ctx context.Context) error
	Close() error

	// Users
	CreateUser(ctx context.Context, user models.User) (models.User, error)
	GetUserByEmail(ctx context.Context, email string) (models.User, error)
	GetUserByID(ctx context.Context, id string) (models.User, error)

	// Devices
	UpsertDevice(ctx context.Context, device models.Device) (models.Device, error)
	GetDevice(ctx context.Context, userID, deviceID string) (models.Device, error)
	ListDevices(ctx context.Context, userID string) ([]models.Device, error)
	RevokeDevice(ctx context.Context, userID, deviceID string) error

	// Playlists
	ListPlaylists(ctx context.Context, userID string, updatedSince *time.Time) ([]models.CloudPlaylist, error)
	UpsertPlaylist(ctx context.Context, playlist models.CloudPlaylist) (models.CloudPlaylist, error)
	DeletePlaylist(ctx context.Context, userID, clientPlaylistID string) error

	// Preferences
	ListPreferences(ctx context.Context, userID string) ([]models.SyncedPreference, error)
	UpsertPreference(ctx context.Context, pref models.SyncedPreference) (models.SyncedPreference, error)

	// Backups
	CreateBackup(ctx context.Context, backup models.BackupMetadata) (models.BackupMetadata, error)
	ListBackups(ctx context.Context, userID string) ([]models.BackupMetadata, error)
	GetBackup(ctx context.Context, userID, backupID string) (models.BackupMetadata, error)
	DeleteBackup(ctx context.Context, userID, backupID string) error
}
