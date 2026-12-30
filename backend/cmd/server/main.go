package main

import (
	"context"
	"errors"
	"log/slog"
	"net/http"
	"os"
	"os/signal"
	"syscall"
	"time"

	"github.com/mediaflow/backend/internal/auth"
	"github.com/mediaflow/backend/internal/config"
	"github.com/mediaflow/backend/internal/httpapi"
	"github.com/mediaflow/backend/internal/store"
)

func main() {
	logger := slog.New(slog.NewJSONHandler(os.Stdout, nil))
	cfg := config.Load()
	if err := cfg.Validate(); err != nil {
		logger.Error("invalid server configuration", "error", err)
		os.Exit(1)
	}

	ctx, stop := signal.NotifyContext(context.Background(), syscall.SIGINT, syscall.SIGTERM)
	defer stop()

	var (
		dataStore store.Store
		err       error
	)
	switch cfg.StorageMode {
	case "memory":
		logger.Warn("starting MediaFlow backend in ephemeral memory mode (no MySQL)")
		dataStore = store.NewMemoryStore()
	default:
		dataStore, err = store.NewMySQLStore(ctx, cfg.MySQLDSN, cfg.MigrationsPath)
		if err != nil {
			logger.Error("failed to initialize MySQL store", "error", err)
			os.Exit(1)
		}
		logger.Info("connected to MySQL and ensured schema migrations")
	}
	defer func() {
		if closeErr := dataStore.Close(); closeErr != nil {
			logger.Warn("error closing store", "error", closeErr)
		}
	}()

	authMgr := auth.NewManager(cfg.JWTSecret, cfg.JWTExpiry)
	api := httpapi.NewServer(dataStore, authMgr, cfg.AllowedOrigins, cfg.MaxRequestBytes)

	httpServer := &http.Server{
		Addr:              cfg.ListenAddr,
		Handler:           api.Routes(),
		ReadHeaderTimeout: 10 * time.Second,
		ReadTimeout:       20 * time.Second,
		WriteTimeout:      20 * time.Second,
		IdleTimeout:       60 * time.Second,
	}

	go func() {
		logger.Info("MediaFlow sync API listening", "addr", cfg.ListenAddr, "storage", cfg.StorageMode)
		if err := httpServer.ListenAndServe(); err != nil && !errors.Is(err, http.ErrServerClosed) {
			logger.Error("server error", "error", err)
			os.Exit(1)
		}
	}()

	<-ctx.Done()
	shutdownCtx, cancel := context.WithTimeout(context.Background(), 10*time.Second)
	defer cancel()
	logger.Info("shutting down gracefully")
	_ = httpServer.Shutdown(shutdownCtx)
}
