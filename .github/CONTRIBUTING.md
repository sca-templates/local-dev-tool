# Contributing to local-dev-tool

> Local-only developer tooling: MinIO (S3-compatible object storage) + MailHog (SMTP capture). Docs-as-code: all changes land through a PR with review.

## Ground rules

- **English only** — notes, commits, and PR descriptions are written in English.
- **No secrets in the repo** — `.env` is gitignored. Credentials are non-secret local defaults (`.env.example`); there is deliberately no Vault flow.
- **Docs-as-code** — every change goes through a pull request and is reviewed.

## Repository layout

```text
compose.yml               MinIO + MailHog on the shared kafka-network (pinned images)
Makefile                  help | all | setup | up | validate | down | stop | restart | logs | ps | clean
scripts/                  validate.sh
docs/                     Conceptual docs; operational content lives in README.md
.env.example              Non-secret local defaults
.github/                  PR template, CONTRIBUTING, dependabot, markdown link-check config
```

## Contribution flow

1. Branch off `main`: `git checkout -b feat/<topic>`.
2. Create or edit the files following the conventions above.
3. Run the checks (see Tooling).
4. Open a PR and fill the checklist from the template.

## Definition of done

- [ ] Content is in English.
- [ ] No secrets or tokens are committed (`.env` stays gitignored).
- [ ] Images in `compose.yml` stay pinned (no `:latest`).
- [ ] `bash -n scripts/*.sh` and `shellcheck scripts/*.sh` pass.
- [ ] `docker compose -f compose.yml config --quiet` passes.
- [ ] `make validate` passes locally.
- [ ] `markdownlint` and link check pass.
- [ ] `README.md` is updated when the stack, ports or commands change.

## Tooling

```sh
# Validate (needs the stack running)
make validate

# Lint markdown
npx --yes markdownlint-cli2 README.md AGENTS.md CLAUDE.md .github/PULL_REQUEST_TEMPLATE.md .github/CONTRIBUTING.md docs/**/*.md .claude/skills/**/SKILL.md .opencode/command/*.md

# Check links in a single file (config lives in .github/)
npx --yes markdown-link-check -c .github/markdown-link-check.json <file>
```

## License

This repository is licensed under the MIT License (see [LICENSE](LICENSE)).
