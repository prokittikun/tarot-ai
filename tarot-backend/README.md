# Tarot AI — Backend

AI tarot reading API: Go (Fiber) + PostgreSQL + Redis + Gemini.

## Architecture (Clean Architecture)

```
cmd/api/main.go          entrypoint + dependency injection (constructor wiring)
internal/
  config/                env -> Config
  domain/                entities + repository/service interfaces + domain errors
  repository/postgres/   pgx repos (user, card, reading)
  repository/redis/      daily card cache
  service/               business logic (auth, tarot, daily, card)
  gemini/                Gemini REST client + prompt + JSON responseSchema + offline stub
  handler/http/          Fiber controllers, DTOs, router
  middleware/            auth, logger, request-id, error handler, validator
  pkg/                   logger (slog), jwt, response envelope
migrations/              SQL migrations + 22 Major Arcana seed
docs/                    generated Swagger
```

Flow per layer: `handler -> service -> repository`, with `domain` interfaces in the middle so
outer layers depend inward only.

## Endpoints

| Method | Path                      | Auth      | Description                         |
|--------|---------------------------|-----------|-------------------------------------|
| POST   | /api/v1/auth/register     | no        | Create account, returns token       |
| POST   | /api/v1/auth/login        | no        | Log in, returns token               |
| POST   | /api/v1/tarot/read        | Bearer    | Draw 3 cards + AI reading           |
| GET    | /api/v1/tarot/daily       | optional  | Shared daily card (Redis cached)    |
| GET    | /api/v1/tarot/history      | Bearer    | Past readings (`?limit&offset`)     |
| GET    | /api/v1/tarot/history/:id | Bearer    | Single reading                      |
| GET    | /api/v1/cards             | no        | All 22 Major Arcana cards           |
| GET    | /health                   | no        | Liveness                            |
| GET    | /swagger/index.html       | no        | Swagger UI                          |

Response envelope: success `{ "data": ... }`, error `{ "error": { "code", "message" } }`.

## Run with Docker (recommended)

```bash
cp .env.example .env          # optionally set GEMINI_API_KEY
docker compose up -d --build  # pg + redis + migrate (one-shot) + api
```

- API: http://localhost:8080
- Swagger: http://localhost:8080/swagger/index.html

The `migrate` service applies `migrations/` (schema + 22-card seed) before `api` starts.

> Redis is published on host port **6380** (not 6379) to avoid clashing with a local Redis.
> The API still talks to Redis internally on `redis:6379`.

## Run locally (no Docker)

```bash
# 1. start pg + redis (e.g. via docker compose up -d postgres redis)
# 2. apply migrations (needs golang-migrate CLI)
make migrate-up
# 3. set DATABASE_URL/REDIS_URL to localhost in .env, then:
make run
```

## Gemini

- With `GEMINI_API_KEY` set: live calls to `generateContent` with a JSON `responseSchema`
  guaranteeing the structured fields (overall_reading, opportunities, risks, advice,
  lucky_color, lucky_number). Output is in Thai.
- Without a key: a deterministic Thai **stub** is returned so the whole app runs offline.

Regenerate Swagger after changing handler annotations: `make swag`.

## Quick test

```bash
curl localhost:8080/health
TOKEN=$(curl -s -XPOST localhost:8080/api/v1/auth/register \
  -H 'content-type: application/json' \
  -d '{"email":"a@b.com","password":"secret1","name":"Ann"}' | jq -r .data.token)
curl localhost:8080/api/v1/cards | jq '.data | length'      # 22
curl -XPOST localhost:8080/api/v1/tarot/read -H "authorization: Bearer $TOKEN" \
  -H 'content-type: application/json' \
  -d '{"question":"งานจะเป็นอย่างไร","category":"career"}' | jq
curl localhost:8080/api/v1/tarot/daily | jq
```
