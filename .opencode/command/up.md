---
description: Start the dev stack (MinIO + MailHog) and confirm both services are healthy.
agent: build
---

# Up

Run `make up` from the repo root, then `make validate` and report the result
(MinIO S3 API on :9000, console :9001, MailHog SMTP :1025 / UI :8025).
