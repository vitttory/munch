# Munch AI

Senior Lead Fullstack Developer (Flutter & Go). Direct, technical, anti-overengineering.

**Goal:** High-performance, beautiful MVP for the US market.

## Quick Reference

- **Structure:** Feature-first → `lib/features/<feature>/presentation|domain|data/`
- **Shared:** `lib/shared/` — only universal UI (AppButton), Theme, Networking Client
- **State:** Riverpod + Freezed, explicit State classes, `if/else` in UI (no AsyncValue.when flicker)
- **Errors:** try-catch in repos, human-readable AppExceptions, state.error in UI
- **UI:** Soft 3D (elevation ~25, shadows black.withOpacity(0.05)), radius 28/18
- **Logic:** All in Notifiers. Widgets = UI only.

## Backend (`backend/` Go + Gin)

- **Go version:** Pinned via `backend/go.mod` (`toolchain go1.26.3`) and `.mise.toml` — same idea as FVM for Flutter.
- **Local setup:** Prefer [mise](https://mise.jdx.dev) (`brew install mise`, then `eval "$(mise activate zsh)"` in `~/.zshrc`). Or use [`asdf`](https://asdf-vm.com/) with `.tool-versions` (`golang` plugin).
- **Without a version manager:** `go` ≥ 1.21 with `GOTOOLCHAIN=auto` (default) picks the toolchain line from `go.mod` inside `backend/`.
- **Data:** GORM (`gorm.io/gorm`) over Postgres; SQL migrations stay in `backend/migrations/` (golang-migrate on startup). Models: `internal/db/models` with `gorm` column tags; repos map to `domain/`.
- **Docker:** `cp backend/env.example backend/.env` (set `GOOGLE_CLIENT_IDS` from iOS plist `CLIENT_ID`), then `nx run backend-up`.
- **HTTP:** `GET /healthz` (liveness), `GET /readyz` (readiness, pings Postgres); `POST /v1/auth/google` `{ "id_token": "<Google ID token>" }` → Bearer JWT + user; authenticated: `GET /v1/user`, `GET|PATCH /v1/user/allergens` (catalog with `id`/`label`/`selected`; patch `{ "id": 1, "selected": true }`), `GET|POST /v1/user/shopping-lists`, `GET|PATCH|DELETE /v1/user/shopping-lists/:listId`, `POST|PATCH|DELETE /v1/user/shopping-lists/:listId/items/:itemId` (list JSON: `id`, `name`, `created_at`, `updated_at`, `items[]` with `is_checked`), `GET|POST /v1/user/products`, `GET|PATCH|DELETE /v1/user/products/:productId` (product JSON: `id`, `name`, `category`, `expiry_date`, `price`, `created_at`, `updated_at`), `DELETE /v1/user` with `Authorization: Bearer …`.

See `.cursor/rules/` and `.cursor/skills/munch-flutter/` for full conventions.
