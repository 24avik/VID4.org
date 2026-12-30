package store

import (
	"context"
	"database/sql"
	"encoding/json"
	"errors"
	"fmt"
	"os"
	"strings"
	"time"

	"github.com/go-sql-driver/mysql"
	"github.com/mediaflow/backend/internal/models"
)

type MySQLStore struct {
	db *sql.DB
}

func dsnWithMultiStatements(dsn string, enable bool) string {
	base, query, hasQuery := strings.Cut(dsn, "?")
	if !hasQuery {
		if enable {
			return base + "?multiStatements=true"
		}
		return base
	}
	parts := strings.Split(query, "&")
	filtered := make([]string, 0, len(parts)+1)
	for _, p := range parts {
		if p == "" || strings.HasPrefix(strings.ToLower(p), "multistatements=") {
			continue
		}
		filtered = append(filtered, p)
	}
	if enable {
		filtered = append(filtered, "multiStatements=true")
	}
	if len(filtered) == 0 {
		return base
	}
	return base + "?" + strings.Join(filtered, "&")
}

func NewMySQLStore(ctx context.Context, dsn, migrationsPath string) (*MySQLStore, error) {
	runtimeDSN := dsnWithMultiStatements(dsn, false)
	db, err := sql.Open("mysql", runtimeDSN)
	if err != nil {
		return nil, fmt.Errorf("open mysql: %w", err)
	}
	db.SetMaxOpenConns(20)
	db.SetMaxIdleConns(5)
	db.SetConnMaxLifetime(5 * time.Minute)

	pingCtx, cancel := context.WithTimeout(ctx, 10*time.Second)
	defer cancel()
	if err := db.PingContext(pingCtx); err != nil {
		_ = db.Close()
		return nil, fmt.Errorf("ping mysql: %w", err)
	}

	s := &MySQLStore{db: db}
	if migrationsPath != "" {
		if err := applyMigrationIsolated(ctx, dsnWithMultiStatements(dsn, true), migrationsPath); err != nil {
			_ = db.Close()
			return nil, fmt.Errorf("apply migration: %w", err)
		}
	}
	return s, nil
}

func applyMigrationIsolated(ctx context.Context, migrationDSN, path string) error {
	raw, err := os.ReadFile(path)
	if err != nil {
		return err
	}
	migDB, err := sql.Open("mysql", migrationDSN)
	if err != nil {
		return err
	}
	defer migDB.Close()
	_, err = migDB.ExecContext(ctx, string(raw))
	return err
}

func (s *MySQLStore) Ping(ctx context.Context) error {
	return s.db.PingContext(ctx)
}

func (s *MySQLStore) Close() error {
	return s.db.Close()
}

func isDuplicateKey(err error) bool {
	var me *mysql.MySQLError
	return errors.As(err, &me) && me.Number == 1062
}

func (s *MySQLStore) CreateUser(ctx context.Context, user models.User) (models.User, error) {
	email := strings.ToLower(strings.TrimSpace(user.Email))
	_, err := s.db.ExecContext(ctx, `
		INSERT INTO users (id, email, display_name, password_hash)
		VALUES (?, ?, ?, ?)`,
		user.ID, email, user.DisplayName, user.PasswordHash,
	)
	if err != nil {
		if isDuplicateKey(err) {
			return models.User{}, ErrConflict
		}
		return models.User{}, err
	}
	return s.GetUserByID(ctx, user.ID)
}

func (s *MySQLStore) GetUserByEmail(ctx context.Context, email string) (models.User, error) {
	var u models.User
	err := s.db.QueryRowContext(ctx, `
		SELECT id, email, display_name, password_hash, created_at, updated_at
		FROM users WHERE email = ?`, strings.ToLower(strings.TrimSpace(email)),
	).Scan(&u.ID, &u.Email, &u.DisplayName, &u.PasswordHash, &u.CreatedAt, &u.UpdatedAt)
	if errors.Is(err, sql.ErrNoRows) {
		return models.User{}, ErrNotFound
	}
	return u, err
}

func (s *MySQLStore) GetUserByID(ctx context.Context, id string) (models.User, error) {
	var u models.User
	err := s.db.QueryRowContext(ctx, `
		SELECT id, email, display_name, password_hash, created_at, updated_at
		FROM users WHERE id = ?`, id,
	).Scan(&u.ID, &u.Email, &u.DisplayName, &u.PasswordHash, &u.CreatedAt, &u.UpdatedAt)
	if errors.Is(err, sql.ErrNoRows) {
		return models.User{}, ErrNotFound
	}
	return u, err
}

func (s *MySQLStore) UpsertDevice(ctx context.Context, d models.Device) (models.Device, error) {
	tx, err := s.db.BeginTx(ctx, nil)
	if err != nil {
		return models.Device{}, err
	}
	defer func() { _ = tx.Rollback() }()

	var ownerID string
	err = tx.QueryRowContext(ctx, `SELECT user_id FROM user_devices WHERE id = ? FOR UPDATE`, d.ID).Scan(&ownerID)
	if err != nil && !errors.Is(err, sql.ErrNoRows) {
		return models.Device{}, err
	}
	if err == nil && ownerID != d.UserID {
		return models.Device{}, ErrConflict
	}

	if errors.Is(err, sql.ErrNoRows) {
		_, err = tx.ExecContext(ctx, `
			INSERT INTO user_devices (id, user_id, device_name, platform, app_version, last_seen_at, revoked_at)
			VALUES (?, ?, ?, ?, ?, CURRENT_TIMESTAMP(3), NULL)`,
			d.ID, d.UserID, d.DeviceName, d.Platform, d.AppVersion,
		)
	} else {
		_, err = tx.ExecContext(ctx, `
			UPDATE user_devices
			SET device_name = ?, platform = ?, app_version = ?, last_seen_at = CURRENT_TIMESTAMP(3), revoked_at = NULL
			WHERE id = ? AND user_id = ?`,
			d.DeviceName, d.Platform, d.AppVersion, d.ID, d.UserID,
		)
	}
	if err != nil {
		return models.Device{}, err
	}
	if err := tx.Commit(); err != nil {
		return models.Device{}, err
	}
	return s.GetDevice(ctx, d.UserID, d.ID)
}

func (s *MySQLStore) GetDevice(ctx context.Context, userID, deviceID string) (models.Device, error) {
	var out models.Device
	var revoked sql.NullTime
	err := s.db.QueryRowContext(ctx, `
		SELECT id, user_id, device_name, platform, app_version, last_seen_at, revoked_at, created_at
		FROM user_devices WHERE id = ? AND user_id = ?`, deviceID, userID,
	).Scan(&out.ID, &out.UserID, &out.DeviceName, &out.Platform, &out.AppVersion, &out.LastSeenAt, &revoked, &out.CreatedAt)
	if errors.Is(err, sql.ErrNoRows) {
		return models.Device{}, ErrNotFound
	}
	if revoked.Valid {
		out.RevokedAt = &revoked.Time
	}
	return out, err
}

func (s *MySQLStore) ListDevices(ctx context.Context, userID string) ([]models.Device, error) {
	rows, err := s.db.QueryContext(ctx, `
		SELECT id, user_id, device_name, platform, app_version, last_seen_at, revoked_at, created_at
		FROM user_devices WHERE user_id = ? ORDER BY last_seen_at DESC`, userID)
	if err != nil {
		return nil, err
	}
	defer rows.Close()

	out := make([]models.Device, 0)
	for rows.Next() {
		var d models.Device
		var revoked sql.NullTime
		if err := rows.Scan(&d.ID, &d.UserID, &d.DeviceName, &d.Platform, &d.AppVersion, &d.LastSeenAt, &revoked, &d.CreatedAt); err != nil {
			return nil, err
		}
		if revoked.Valid {
			d.RevokedAt = &revoked.Time
		}
		out = append(out, d)
	}
	return out, rows.Err()
}

func (s *MySQLStore) RevokeDevice(ctx context.Context, userID, deviceID string) error {
	res, err := s.db.ExecContext(ctx, `
		UPDATE user_devices SET revoked_at = CURRENT_TIMESTAMP(3)
		WHERE id = ? AND user_id = ?`, deviceID, userID)
	if err != nil {
		return err
	}
	affected, _ := res.RowsAffected()
	if affected == 0 {
		return ErrNotFound
	}
	return nil
}

func (s *MySQLStore) ListPlaylists(ctx context.Context, userID string, updatedSince *time.Time) ([]models.CloudPlaylist, error) {
	var (
		rows *sql.Rows
		err  error
	)
	if updatedSince != nil {
		rows, err = s.db.QueryContext(ctx, `
			SELECT id, user_id, client_playlist_id, name, COALESCE(description, ''), items_json, version, is_deleted, updated_at, created_at
			FROM cloud_playlists
			WHERE user_id = ? AND updated_at > ?
			ORDER BY updated_at ASC`, userID, updatedSince.UTC())
	} else {
		rows, err = s.db.QueryContext(ctx, `
			SELECT id, user_id, client_playlist_id, name, COALESCE(description, ''), items_json, version, is_deleted, updated_at, created_at
			FROM cloud_playlists
			WHERE user_id = ?
			ORDER BY updated_at DESC`, userID)
	}
	if err != nil {
		return nil, err
	}
	defer rows.Close()

	out := make([]models.CloudPlaylist, 0)
	for rows.Next() {
		var p models.CloudPlaylist
		var itemsRaw []byte
		if err := rows.Scan(&p.ID, &p.UserID, &p.ClientPlaylistID, &p.Name, &p.Description, &itemsRaw, &p.Version, &p.IsDeleted, &p.UpdatedAt, &p.CreatedAt); err != nil {
			return nil, err
		}
		if len(itemsRaw) > 0 {
			if err := json.Unmarshal(itemsRaw, &p.Items); err != nil {
				return nil, err
			}
		}
		if p.Items == nil {
			p.Items = []models.PlaylistItemRef{}
		}
		out = append(out, p)
	}
	return out, rows.Err()
}

func (s *MySQLStore) UpsertPlaylist(ctx context.Context, p models.CloudPlaylist) (models.CloudPlaylist, error) {
	if p.Items == nil {
		p.Items = []models.PlaylistItemRef{}
	}
	itemsJSON, err := json.Marshal(p.Items)
	if err != nil {
		return models.CloudPlaylist{}, err
	}
	_, err = s.db.ExecContext(ctx, `
		INSERT INTO cloud_playlists (id, user_id, client_playlist_id, name, description, items_json, version, is_deleted)
		VALUES (?, ?, ?, ?, ?, ?, 1, ?)
		ON DUPLICATE KEY UPDATE
			name = VALUES(name),
			description = VALUES(description),
			items_json = VALUES(items_json),
			is_deleted = VALUES(is_deleted),
			version = version + 1,
			updated_at = CURRENT_TIMESTAMP(3)`,
		p.ID, p.UserID, p.ClientPlaylistID, p.Name, p.Description, itemsJSON, p.IsDeleted,
	)
	if err != nil {
		return models.CloudPlaylist{}, err
	}
	var out models.CloudPlaylist
	var raw []byte
	err = s.db.QueryRowContext(ctx, `
		SELECT id, user_id, client_playlist_id, name, COALESCE(description, ''), items_json, version, is_deleted, updated_at, created_at
		FROM cloud_playlists WHERE user_id = ? AND client_playlist_id = ?`, p.UserID, p.ClientPlaylistID,
	).Scan(&out.ID, &out.UserID, &out.ClientPlaylistID, &out.Name, &out.Description, &raw, &out.Version, &out.IsDeleted, &out.UpdatedAt, &out.CreatedAt)
	if err != nil {
		return models.CloudPlaylist{}, err
	}
	_ = json.Unmarshal(raw, &out.Items)
	if out.Items == nil {
		out.Items = []models.PlaylistItemRef{}
	}
	return out, nil
}

func (s *MySQLStore) DeletePlaylist(ctx context.Context, userID, clientPlaylistID string) error {
	res, err := s.db.ExecContext(ctx, `
		UPDATE cloud_playlists
		SET is_deleted = TRUE, version = version + 1, updated_at = CURRENT_TIMESTAMP(3)
		WHERE user_id = ? AND client_playlist_id = ?`, userID, clientPlaylistID)
	if err != nil {
		return err
	}
	affected, _ := res.RowsAffected()
	if affected == 0 {
		return ErrNotFound
	}
	return nil
}

func (s *MySQLStore) ListPreferences(ctx context.Context, userID string) ([]models.SyncedPreference, error) {
	rows, err := s.db.QueryContext(ctx, `
		SELECT user_id, pref_key, payload_json, version, updated_at
		FROM synced_preferences WHERE user_id = ? ORDER BY pref_key ASC`, userID)
	if err != nil {
		return nil, err
	}
	defer rows.Close()

	out := make([]models.SyncedPreference, 0)
	for rows.Next() {
		var p models.SyncedPreference
		var raw []byte
		if err := rows.Scan(&p.UserID, &p.PrefKey, &raw, &p.Version, &p.UpdatedAt); err != nil {
			return nil, err
		}
		p.Payload = json.RawMessage(raw)
		out = append(out, p)
	}
	return out, rows.Err()
}

func (s *MySQLStore) UpsertPreference(ctx context.Context, p models.SyncedPreference) (models.SyncedPreference, error) {
	_, err := s.db.ExecContext(ctx, `
		INSERT INTO synced_preferences (user_id, pref_key, payload_json, version)
		VALUES (?, ?, ?, 1)
		ON DUPLICATE KEY UPDATE
			payload_json = VALUES(payload_json),
			version = version + 1,
			updated_at = CURRENT_TIMESTAMP(3)`,
		p.UserID, p.PrefKey, []byte(p.Payload),
	)
	if err != nil {
		return models.SyncedPreference{}, err
	}
	var out models.SyncedPreference
	var raw []byte
	err = s.db.QueryRowContext(ctx, `
		SELECT user_id, pref_key, payload_json, version, updated_at
		FROM synced_preferences WHERE user_id = ? AND pref_key = ?`, p.UserID, p.PrefKey,
	).Scan(&out.UserID, &out.PrefKey, &raw, &out.Version, &out.UpdatedAt)
	out.Payload = json.RawMessage(raw)
	return out, err
}

func (s *MySQLStore) CreateBackup(ctx context.Context, b models.BackupMetadata) (models.BackupMetadata, error) {
	_, err := s.db.ExecContext(ctx, `
		INSERT INTO backup_metadata (id, user_id, device_id, label, checksum_sha256, size_bytes, schema_version, snapshot_json)
		VALUES (?, ?, ?, ?, ?, ?, ?, ?)`,
		b.ID, b.UserID, b.DeviceID, b.Label, b.ChecksumSHA256, b.SizeBytes, b.SchemaVersion, []byte(b.Snapshot),
	)
	if err != nil {
		return models.BackupMetadata{}, err
	}
	return s.GetBackup(ctx, b.UserID, b.ID)
}

func (s *MySQLStore) ListBackups(ctx context.Context, userID string) ([]models.BackupMetadata, error) {
	rows, err := s.db.QueryContext(ctx, `
		SELECT id, user_id, device_id, label, checksum_sha256, size_bytes, schema_version, created_at
		FROM backup_metadata WHERE user_id = ? ORDER BY created_at DESC`, userID)
	if err != nil {
		return nil, err
	}
	defer rows.Close()

	out := make([]models.BackupMetadata, 0)
	for rows.Next() {
		var b models.BackupMetadata
		var dev sql.NullString
		if err := rows.Scan(&b.ID, &b.UserID, &dev, &b.Label, &b.ChecksumSHA256, &b.SizeBytes, &b.SchemaVersion, &b.CreatedAt); err != nil {
			return nil, err
		}
		if dev.Valid {
			v := dev.String
			b.DeviceID = &v
		}
		out = append(out, b)
	}
	return out, rows.Err()
}

func (s *MySQLStore) GetBackup(ctx context.Context, userID, backupID string) (models.BackupMetadata, error) {
	var b models.BackupMetadata
	var dev sql.NullString
	var raw []byte
	err := s.db.QueryRowContext(ctx, `
		SELECT id, user_id, device_id, label, checksum_sha256, size_bytes, schema_version, snapshot_json, created_at
		FROM backup_metadata WHERE id = ? AND user_id = ?`, backupID, userID,
	).Scan(&b.ID, &b.UserID, &dev, &b.Label, &b.ChecksumSHA256, &b.SizeBytes, &b.SchemaVersion, &raw, &b.CreatedAt)
	if errors.Is(err, sql.ErrNoRows) {
		return models.BackupMetadata{}, ErrNotFound
	}
	if dev.Valid {
		v := dev.String
		b.DeviceID = &v
	}
	b.Snapshot = json.RawMessage(raw)
	return b, err
}

func (s *MySQLStore) DeleteBackup(ctx context.Context, userID, backupID string) error {
	res, err := s.db.ExecContext(ctx, `DELETE FROM backup_metadata WHERE id = ? AND user_id = ?`, backupID, userID)
	if err != nil {
		return err
	}
	affected, _ := res.RowsAffected()
	if affected == 0 {
		return ErrNotFound
	}
	return nil
}
