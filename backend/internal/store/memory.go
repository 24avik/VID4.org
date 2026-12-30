package store

import (
	"context"
	"strings"
	"sync"
	"time"

	"github.com/mediaflow/backend/internal/models"
)

// MemoryStore implements Store in memory for automated tests and zero-dependency dev runs.
type MemoryStore struct {
	mu          sync.RWMutex
	usersByID   map[string]models.User
	usersByMail map[string]string
	devices     map[string]models.Device
	playlists   map[string]models.CloudPlaylist // key: userID + "|" + clientPlaylistID
	prefs       map[string]models.SyncedPreference
	backups     map[string]models.BackupMetadata
}

func NewMemoryStore() *MemoryStore {
	return &MemoryStore{
		usersByID:   make(map[string]models.User),
		usersByMail: make(map[string]string),
		devices:     make(map[string]models.Device),
		playlists:   make(map[string]models.CloudPlaylist),
		prefs:       make(map[string]models.SyncedPreference),
		backups:     make(map[string]models.BackupMetadata),
	}
}

func (m *MemoryStore) Ping(context.Context) error { return nil }
func (m *MemoryStore) Close() error               { return nil }

func (m *MemoryStore) CreateUser(_ context.Context, user models.User) (models.User, error) {
	m.mu.Lock()
	defer m.mu.Unlock()
	email := strings.ToLower(strings.TrimSpace(user.Email))
	if _, exists := m.usersByMail[email]; exists {
		return models.User{}, ErrConflict
	}
	now := time.Now().UTC()
	user.Email = email
	user.CreatedAt = now
	user.UpdatedAt = now
	m.usersByID[user.ID] = user
	m.usersByMail[email] = user.ID
	return user, nil
}

func (m *MemoryStore) GetUserByEmail(_ context.Context, email string) (models.User, error) {
	m.mu.RLock()
	defer m.mu.RUnlock()
	id, ok := m.usersByMail[strings.ToLower(strings.TrimSpace(email))]
	if !ok {
		return models.User{}, ErrNotFound
	}
	return m.usersByID[id], nil
}

func (m *MemoryStore) GetUserByID(_ context.Context, id string) (models.User, error) {
	m.mu.RLock()
	defer m.mu.RUnlock()
	u, ok := m.usersByID[id]
	if !ok {
		return models.User{}, ErrNotFound
	}
	return u, nil
}

func (m *MemoryStore) UpsertDevice(_ context.Context, d models.Device) (models.Device, error) {
	m.mu.Lock()
	defer m.mu.Unlock()
	now := time.Now().UTC()
	if existing, ok := m.devices[d.ID]; ok {
		if existing.UserID != d.UserID {
			return models.Device{}, ErrConflict
		}
		d.CreatedAt = existing.CreatedAt
		d.RevokedAt = nil
	} else {
		d.CreatedAt = now
	}
	d.LastSeenAt = now
	m.devices[d.ID] = d
	return d, nil
}

func (m *MemoryStore) GetDevice(_ context.Context, userID, deviceID string) (models.Device, error) {
	m.mu.RLock()
	defer m.mu.RUnlock()
	d, ok := m.devices[deviceID]
	if !ok || d.UserID != userID {
		return models.Device{}, ErrNotFound
	}
	return d, nil
}

func (m *MemoryStore) ListDevices(_ context.Context, userID string) ([]models.Device, error) {
	m.mu.RLock()
	defer m.mu.RUnlock()
	out := make([]models.Device, 0)
	for _, d := range m.devices {
		if d.UserID == userID {
			out = append(out, d)
		}
	}
	return out, nil
}

func (m *MemoryStore) RevokeDevice(_ context.Context, userID, deviceID string) error {
	m.mu.Lock()
	defer m.mu.Unlock()
	d, ok := m.devices[deviceID]
	if !ok || d.UserID != userID {
		return ErrNotFound
	}
	now := time.Now().UTC()
	d.RevokedAt = &now
	m.devices[deviceID] = d
	return nil
}

func playlistKey(userID, clientID string) string {
	return userID + "|" + clientID
}

func (m *MemoryStore) ListPlaylists(_ context.Context, userID string, updatedSince *time.Time) ([]models.CloudPlaylist, error) {
	m.mu.RLock()
	defer m.mu.RUnlock()
	out := make([]models.CloudPlaylist, 0)
	for _, p := range m.playlists {
		if p.UserID != userID {
			continue
		}
		if updatedSince != nil && !p.UpdatedAt.After(*updatedSince) {
			continue
		}
		out = append(out, p)
	}
	return out, nil
}

func (m *MemoryStore) UpsertPlaylist(_ context.Context, p models.CloudPlaylist) (models.CloudPlaylist, error) {
	m.mu.Lock()
	defer m.mu.Unlock()
	key := playlistKey(p.UserID, p.ClientPlaylistID)
	now := time.Now().UTC()
	if existing, ok := m.playlists[key]; ok {
		p.ID = existing.ID
		p.CreatedAt = existing.CreatedAt
		p.Version = existing.Version + 1
	} else {
		p.CreatedAt = now
		if p.Version <= 0 {
			p.Version = 1
		}
	}
	p.UpdatedAt = now
	if p.Items == nil {
		p.Items = []models.PlaylistItemRef{}
	}
	m.playlists[key] = p
	return p, nil
}

func (m *MemoryStore) DeletePlaylist(_ context.Context, userID, clientPlaylistID string) error {
	m.mu.Lock()
	defer m.mu.Unlock()
	key := playlistKey(userID, clientPlaylistID)
	existing, ok := m.playlists[key]
	if !ok {
		return ErrNotFound
	}
	existing.IsDeleted = true
	existing.Version++
	existing.UpdatedAt = time.Now().UTC()
	m.playlists[key] = existing
	return nil
}

func prefKey(userID, key string) string {
	return userID + "|" + key
}

func (m *MemoryStore) ListPreferences(_ context.Context, userID string) ([]models.SyncedPreference, error) {
	m.mu.RLock()
	defer m.mu.RUnlock()
	out := make([]models.SyncedPreference, 0)
	for _, p := range m.prefs {
		if p.UserID == userID {
			out = append(out, p)
		}
	}
	return out, nil
}

func (m *MemoryStore) UpsertPreference(_ context.Context, p models.SyncedPreference) (models.SyncedPreference, error) {
	m.mu.Lock()
	defer m.mu.Unlock()
	key := prefKey(p.UserID, p.PrefKey)
	if existing, ok := m.prefs[key]; ok {
		p.Version = existing.Version + 1
	} else {
		p.Version = 1
	}
	p.UpdatedAt = time.Now().UTC()
	m.prefs[key] = p
	return p, nil
}

func (m *MemoryStore) CreateBackup(_ context.Context, b models.BackupMetadata) (models.BackupMetadata, error) {
	m.mu.Lock()
	defer m.mu.Unlock()
	b.CreatedAt = time.Now().UTC()
	m.backups[b.ID] = b
	return b, nil
}

func (m *MemoryStore) ListBackups(_ context.Context, userID string) ([]models.BackupMetadata, error) {
	m.mu.RLock()
	defer m.mu.RUnlock()
	out := make([]models.BackupMetadata, 0)
	for _, b := range m.backups {
		if b.UserID != userID {
			continue
		}
		summary := b
		summary.Snapshot = nil
		out = append(out, summary)
	}
	return out, nil
}

func (m *MemoryStore) GetBackup(_ context.Context, userID, backupID string) (models.BackupMetadata, error) {
	m.mu.RLock()
	defer m.mu.RUnlock()
	b, ok := m.backups[backupID]
	if !ok || b.UserID != userID {
		return models.BackupMetadata{}, ErrNotFound
	}
	return b, nil
}

func (m *MemoryStore) DeleteBackup(_ context.Context, userID, backupID string) error {
	m.mu.Lock()
	defer m.mu.Unlock()
	b, ok := m.backups[backupID]
	if !ok || b.UserID != userID {
		return ErrNotFound
	}
	delete(m.backups, backupID)
	return nil
}
