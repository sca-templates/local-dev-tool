# dev — Local S3 & email sink

## What this repo is

Local-only developer tooling: **MinIO** (S3-compatible object storage) and
**MailHog** (SMTP capture). Both join the shared `kafka-network` so local
services reach them by name (`minio`, `mailhog`). This stack is **never
deployed to production** — there, the application talks to AWS S3 and AWS SES
(see the multi-cloud note in sca-docs).

## Skills

| Skill | Use for |
| --- | --- |
| [`dev-lifecycle`](.claude/skills/dev-lifecycle/SKILL.md) | up/down/restart, health checks, port conflicts, volume reset |

## Reference

> Reference: <https://github.com/sca-templates/sca-docs>

Ecosystem conventions and infrastructure notes live there; consult them
before documenting or touching topology/ports/networks:

- `04-infrastructure/dev-tools.md` — canonical note for this component.
- `00-ecosystem/conventions.md` — repo layout, ports, naming, commit style.

Keep the vault in sync when this repo changes.

## Commands

```sh
make help        # all targets
make all         # setup + up + validate
make validate    # containers healthy, MinIO S3/console, MailHog UI/SMTP
```

## Conventions (strict)

- English only.
- Conventional commits (`feat(compose): ...`, `fix(scripts): ...`, `docs(readme): ...`).
- Docs-as-code: every change through PR + review.
- Never commit `.env` or any secret material. Credentials here are non-secret
  local defaults (`.env.example`); there is deliberately no Vault flow.
- Images are pinned to exact tags (`compose.yml`) — no `:latest`.
- Run `make validate` before finishing changes that affect the stack.
