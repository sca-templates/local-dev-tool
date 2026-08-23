#!/usr/bin/env bash
#
# validate.sh — Verify the dev stack: MinIO and MailHog containers healthy,
# MinIO S3 API answering its liveness probe, console reachable, MailHog UI
# serving its inbox and SMTP port accepting connections.
#
set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
COMPOSE_FILE="${SCRIPT_DIR}/../compose.yml"
PROJECT_NAME=dev

PASS=0
FAIL=0

ok()   { echo "[OK]   $1"; PASS=$((PASS+1)); }
fail() { echo "[FAIL] $1"; FAIL=$((FAIL+1)); }

# ── 1. Containers healthy ─────────────────────────────────────────────────────
STATES="$(docker compose -f "${COMPOSE_FILE}" -p "${PROJECT_NAME}" ps --format '{{.Name}} {{.Health}}' 2>/dev/null)"
for name in minio mailhog; do
    STATE="$(echo "${STATES}" | awk -v n="${name}" '$1==n{print $2}')"
    if [[ "${STATE}" == "healthy" ]]; then
        ok "Container ${name} is healthy"
    else
        fail "Container ${name} health='${STATE:-missing}' (expected healthy)"
    fi
done

# ── 2. MinIO S3 API liveness ──────────────────────────────────────────────────
HTTP_CODE="$(curl -s -o /dev/null -w '%{http_code}' "http://127.0.0.1:${MINIO_PORT:-9000}/minio/health/live" || true)"
if [[ "${HTTP_CODE}" == "200" ]]; then
    ok "MinIO S3 API answers on :${MINIO_PORT:-9000}"
else
    fail "MinIO :${MINIO_PORT:-9000}/minio/health/live returned '${HTTP_CODE}'"
fi

# ── 3. MinIO console reachable ────────────────────────────────────────────────
HTTP_CODE="$(curl -sL -o /dev/null -w '%{http_code}' "http://127.0.0.1:${MINIO_CONSOLE_PORT:-9001}/" || true)"
if [[ "${HTTP_CODE}" == "200" ]]; then
    ok "MinIO console answers on :${MINIO_CONSOLE_PORT:-9001}"
else
    fail "MinIO console :${MINIO_CONSOLE_PORT:-9001} returned '${HTTP_CODE}'"
fi

# ── 4. MailHog UI reachable ───────────────────────────────────────────────────
HTTP_CODE="$(curl -s -o /dev/null -w '%{http_code}' "http://127.0.0.1:${MAILHOG_UI_PORT:-8025}/" || true)"
if [[ "${HTTP_CODE}" == "200" ]]; then
    ok "MailHog UI answers on :${MAILHOG_UI_PORT:-8025}"
else
    fail "MailHog UI :${MAILHOG_UI_PORT:-8025} returned '${HTTP_CODE}'"
fi

# ── 5. MailHog SMTP port accepts connections ──────────────────────────────────
if (exec 3<>"/dev/tcp/127.0.0.1/${MAILHOG_SMTP_PORT:-1025}") 2>/dev/null; then
    ok "MailHog SMTP listening on :${MAILHOG_SMTP_PORT:-1025}"
else
    fail "MailHog SMTP not reachable on :${MAILHOG_SMTP_PORT:-1025}"
fi

echo ""
echo "=== Validation complete: ${PASS} passed, ${FAIL} failed ==="
exit "${FAIL}"
