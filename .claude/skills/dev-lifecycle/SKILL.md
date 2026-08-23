---
name: dev-lifecycle
description: Start, stop and troubleshoot the local MinIO + MailHog dev stack. Use when the user asks to make up/down/stop/restart, check MinIO buckets or the MailHog inbox, fix unhealthy containers, or resolve port/network conflicts.
---

# dev lifecycle

- `make up` — start MinIO + MailHog (creates `.env` and `kafka-network` if missing)
- `make all` — `setup` + `up` + `validate`
- `make validate` — containers healthy, S3 API live, console and MailHog UI reachable, SMTP accepting
- `make down` — stop and remove containers
- `make stop` / `make restart` — stop without removing / down + up
- `make ps` — container status
- `make logs` — follow logs
- `make clean` — `down -v` + remove `.env` (MinIO data lost)

## Health checks

- `curl http://127.0.0.1:9000/minio/health/live` — must return 200
- MinIO console <http://localhost:9001> · MailHog UI <http://localhost:8025>
- SMTP probe: connect to `localhost:1025`
- `make ps` — both containers must be `healthy`

## Conventions

- Images are pinned in `compose.yml`; never reintroduce `:latest`.
- Credentials are non-secret local defaults from `.env.example` (no Vault).
- Both containers attach to the external `kafka-network`, shared with the
  whole local stack; services resolve them by name (`minio`, `mailhog`).

## Troubleshooting

- **Network error on up**: `kafka-network` missing — run `make network`
  (or start any sibling stack; the root orchestrator also creates it).
- **Port already in use** (9000/9001/1025/8025): another process owns the
  port — free it before `make up`.
- **Credentials rejected**: check `dev/.env` (`MINIO_ROOT_USER` /
  `MINIO_ROOT_PASSWORD`); defaults are `minioadmin` / `minioadmin123`.
- **MinIO data gone**: `make clean` removes the `minio_data` volume and
  `.env` — re-run `make up` and re-create buckets.
- **Email not captured**: point the client's SMTP host at `localhost:1025`;
  inspect messages at <http://localhost:8025>.
