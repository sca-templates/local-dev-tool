# dev — MinIO + MailHog

Local-only copy of the old `~/projects/development` stack, kept because both
tools remain very useful in local development:

- **MinIO** — object storage compatible with the AWS **S3** API.
- **MailHog** — SMTP capture server for development (never sends email).

> **Status: local developer tooling.** This stack is never deployed to
> production — there the application talks to AWS S3 and AWS SES.

## Stack

| Container | Image | Host port | Purpose |
|---|---|---|---|
| minio | `minio/minio:RELEASE.2025-09-07T16-13-09Z` | 9000 (S3) · 9001 (console) | Object storage |
| mailhog | `mailhog/mailhog:v1.0.1` | 1025 (SMTP) · 8025 (UI) | Email capture |

## Requirements

- Docker ≥ 24 and Docker Compose v2
- `make`

## Quick start

```sh
make all        # setup (.env + network) + up + validate
```

```sh
curl -s -o /dev/null -w '%{http_code}\n' http://127.0.0.1:9000/minio/health/live    # → 200
```

## Commands

`make help`

| Target | Description |
|---|---|
| `make all` | `setup` + `up` + `validate` |
| `make setup` | Creates `.env` (from `.env.example`) and `kafka-network` if missing (idempotent) |
| `make up` / `make down` | Start / stop and remove MinIO + MailHog |
| `make validate` | Containers healthy, S3 API live, console and MailHog UI reachable, SMTP accepting |
| `make restart` / `stop` | Restart / stop without removing |
| `make logs` / `ps` | Live logs / container status |
| `make clean` | `down -v` + remove `.env` (MinIO data lost) |

This component is also managed from the `aws/` root with
`make dev-up` / `make dev-down` / `make dev-stop`, and starts together with
the whole stack via `make all`.

## Access

| Service | Endpoint |
|---|---|
| MinIO (S3 API) | `http://localhost:9000` |
| MinIO (console) | `http://localhost:9001` |
| MailHog (SMTP) | `localhost:1025` |
| MailHog (UI) | `http://localhost:8025` |

MinIO credentials default to `minioadmin` / `minioadmin123`; edit them in
`.env` (gitignored; created by `make env`). They are non-secret local
defaults — deliberately no Vault flow.

## Shared network

Both containers join the shared Docker network `kafka-network` (the Makefile
creates it if missing), like the rest of the local stack, so other local
services reach them by name (`minio`, `mailhog`).

## Moving to production: AWS S3

MinIO implements the S3 API, so application code speaks S3 identically in
local and production. The only changes when migrating to AWS S3:

- **Endpoint**: from `http://localhost:9000` to the S3 bucket
  (`https://<bucket>.s3.<region>.amazonaws.com`).
- **Credentials**: `MINIO_ROOT_USER` / `MINIO_ROOT_PASSWORD` map to an IAM
  access key / secret key; on AWS they are injected via env vars or an IAM
  role. Remember `forcePathStyle: true` (or `use_path_style_endpoint`) for
  MinIO only; AWS S3 with per-bucket endpoints uses virtual-hosted style.

## Validation

- `make validate`: both containers healthy, MinIO liveness probe answering,
  console reachable, MailHog UI serving its inbox, SMTP port accepting.
- Static checks (see [CONTRIBUTING.md](.github/CONTRIBUTING.md)): shellcheck,
  compose config, markdownlint and link check.

## Troubleshooting

- **Network error on up**: `kafka-network` does not exist yet — `make network`,
  or start any sibling service (the root orchestrator creates it too).
- **Port already in use** (9000/9001/1025/8025): free the port before `make up`.
- **Credentials rejected**: check `dev/.env`; defaults live in `.env.example`.
- **MinIO data gone**: `make clean` removes the volume — re-run `make up`
  and re-create buckets.
- **Email not captured**: point the SMTP client at `localhost:1025` and open
  the inbox at `http://localhost:8025`.

## Agent tooling

The canonical agent guide lives in [AGENTS.md](AGENTS.md); skills in
`.claude/skills/` (registered for opencode via `opencode.jsonc`) cover the
stack lifecycle, and `/up`, `/down`, `/ps`, `/validate` commands are available
in opencode.
