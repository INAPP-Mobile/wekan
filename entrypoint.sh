#!/bin/sh
# Railway entrypoint for WeKan: derive ROOT_URL from the live public
# domain, then hand off to the upstream Node entrypoint
# (/build/wekan-entrypoint.mjs), which starts the bundled FerretDB v1
# (SQLite) and then the Meteor app on $PORT.
#
# ROOT_URL is derived at boot (not baked as a template expression):
# RAILWAY_PUBLIC_DOMAIN is empty on the very first boot before a domain
# attaches, and deriving every boot picks it up on redeploy (Grist
# lesson, 2026-11-24). When no domain exists yet, ROOT_URL is left
# unset and Meteor falls back to http://localhost:3000 — the app still
# serves; the next boot fixes the URLs.
set -e
if [ -n "$RAILWAY_PUBLIC_DOMAIN" ]; then
  export ROOT_URL="https://${RAILWAY_PUBLIC_DOMAIN}"
fi
mkdir -p /data
exec /usr/local/bin/node /build/wekan-entrypoint.mjs
