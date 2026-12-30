package config

import (
	"crypto/rand"
	"encoding/hex"
	"errors"
	"os"
	"strconv"
	"strings"
	"time"
)

// Config holds runtime configuration for the MediaFlow sync API.
type Config struct {
	Env             string
	ListenAddr      string
	StorageMode     string // "mysql" or "memory"
	MySQLDSN        string
	JWTSecret       string
	JWTExpiry       time.Duration
	AllowedOrigins  string
	MaxRequestBytes int64
	MigrationsPath  string
}

func Load() Config {
	envName := strings.ToLower(env("MEDIAFLOW_ENV", "production"))
	storage := strings.ToLower(env("MEDIAFLOW_STORAGE", "mysql"))
	secret := os.Getenv("MEDIAFLOW_JWT_SECRET")
	// Only synthesize an ephemeral CSPRNG secret for local memory/dev runs; production fails closed in Validate().
	if secret == "" && (storage == "memory" || envName == "dev" || envName == "development" || envName == "test") {
		buf := make([]byte, 32)
		if _, err := rand.Read(buf); err == nil {
			secret = hex.EncodeToString(buf)
		}
	}
	return Config{
		Env:             envName,
		ListenAddr:      env("MEDIAFLOW_ADDR", ":8080"),
		StorageMode:     storage,
		MySQLDSN:        env("MEDIAFLOW_MYSQL_DSN", "mediaflow:mediaflow@tcp(127.0.0.1:3306)/mediaflow?parseTime=true&charset=utf8mb4"),
		JWTSecret:       secret,
		JWTExpiry:       envDurationHours("MEDIAFLOW_JWT_EXPIRY_HOURS", 24),
		AllowedOrigins:  os.Getenv("MEDIAFLOW_ALLOWED_ORIGINS"),
		MaxRequestBytes: 4 << 20, // 4 MiB JSON snapshots (no media uploads allowed)
		MigrationsPath:  env("MEDIAFLOW_MIGRATIONS_PATH", "migrations/001_initial_schema.sql"),
	}
}

func (c Config) Validate() error {
	if c.StorageMode == "memory" || c.Env == "dev" || c.Env == "development" || c.Env == "test" {
		if len(c.JWTSecret) < 16 {
			return errors.New("MEDIAFLOW_JWT_SECRET must be at least 16 bytes")
		}
		return nil
	}
	lower := strings.ToLower(strings.TrimSpace(c.JWTSecret))
	if len(c.JWTSecret) < 32 {
		return errors.New("MEDIAFLOW_JWT_SECRET must be set to at least 32 random bytes in production")
	}
	if strings.Contains(lower, "change-me") ||
		strings.Contains(lower, "change-in-production") ||
		strings.Contains(lower, "dev-only") ||
		strings.Contains(lower, "replace-with") {
		return errors.New("MEDIAFLOW_JWT_SECRET must not use a placeholder value")
	}
	return nil
}

func env(key, fallback string) string {
	if v := os.Getenv(key); v != "" {
		return v
	}
	return fallback
}

func envDurationHours(key string, fallbackHours int) time.Duration {
	raw := os.Getenv(key)
	if raw == "" {
		return time.Duration(fallbackHours) * time.Hour
	}
	n, err := strconv.Atoi(raw)
	if err != nil || n <= 0 {
		return time.Duration(fallbackHours) * time.Hour
	}
	return time.Duration(n) * time.Hour
}
