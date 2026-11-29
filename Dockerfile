# WeKan v13.36 wrapper for Railway (one-click template).
#
# Upstream: wekan/wekan, MIT, 21k stars. Open-source kanban board
# (Trello alternative) built with Meteor. The template ships a single
# service from this repo.
#
# Pin: manifest-list digest for the v13.36 tag (released 2026-11-27;
# amd64 image sha256:5a8f4a2fae482b911647341aff4d2fbb3194b57938250f1ce332da92d5d8d334).
# Digest-only refs (no tag) — Railpack 0.43.0 fails to detect a Dockerfile
# whose FROM carries both a tag and a digest (proven 2026-11-05,
# TimeTagger); the same digest-only form is used for COPY --from.
#
# Why an Alpine re-base instead of FROM upstream (the image is
# distroless/scratch: no shell, no package manager, entrypoint is a
# Node.js script):
# - The amd64 upstream image is a MUSL build (bundle + node built for
#   musl, Alpine runtime root). COPY --from pulls /build (the Meteor
#   bundle, the bundled FerretDB binary, wekan-entrypoint.mjs) and
#   /usr/local/bin/node (the bundle's own musl node) onto alpine:3.22,
#   which provides the musl runtime the bundle needs plus /bin/sh for
#   this wrapper's entrypoint.
# - WEKAN_DB=ferretdb runs the BUNDLED FerretDB v1 (SQLite) inside the
#   same container on 127.0.0.1:27017 — no MongoDB companion service.
#   FerretDB stores everything in SQLite files under
#   <WRITABLE_PATH>/files/db, next to attachments/avatars, so one volume
#   at /data holds the whole state. Reactivity is polling-only under
#   FerretDB (no OpLog/change streams) — the upstream entrypoint sets
#   that itself; live updates still arrive, on a poll.
# - PORT is honored at boot: the upstream entrypoint binds
#   env.PORT || '8080' (Railway injects PORT; the app never hardcodes
#   one). ROOT_URL is derived at boot from the live
#   RAILWAY_PUBLIC_DOMAIN by entrypoint.sh — never bake a
#   ${{RAILWAY_PUBLIC_DOMAIN}} template expression, it resolves to a
#   bare host on first deploy before any domain exists (same shape as
#   the 2026-10-29 Spliit lesson); deriving every boot also picks the
#   domain up on redeploy (Grist lesson, 2026-11-24).
# - USER root: Railway mounts persistent volumes root-owned; the
#   upstream image runs as uid 999 (wekan) and would EACCES writing
#   to /data. The wrapper runs as root, as the skill prescribes.
# - WITH_API=true enables the REST API (and board/card exports to
#   PDF/Excel/JSON/CSV, which are downloads from /api/...). The API is
#   OFF by default upstream — without it every /api/* call answers
#   "WeKan API is disabled" (proven 2026-11-29, first e2e run).
# - First-run: the first account registered in the UI becomes the
#   admin (standard WeKan behavior); signup completes without SMTP —
#   the verification email is best-effort since v13.x (a mail failure
#   no longer 500s registration). Registration can be closed from the
#   Admin Panel once the admin exists.
# - No Docker HEALTHCHECK: rely on Railway's external healthcheckPath
#   ("/" — the app shell, 200 unauthenticated; the API rejects the
#   hyphenated "/sign-in" as invalid input, proven 2026-11-29).
FROM alpine@sha256:49340b346798875b5592e5d420241f2f9cfba5f47e62ebb1446a1b34734e898f

USER root

# Same runtime libraries the upstream musl root ships (musl, libatomic,
# the C++ runtime node's native modules need, CA certs, tzdata), plus
# curl for in-container debugging. Node links libatomic.so.1 — without
# the libatomic package the bundle's node dies at startup with
# "Error loading shared library libatomic.so.1" (proven 2026-11-29,
# first e2e deploy). No package manager is left installed in the
# upstream image; this wrapper keeps apk out of the final layer too by
# installing at build time only.
RUN apk add --no-cache ca-certificates libatomic libgcc libstdc++ tzdata curl

# Pinned upstream image (v13.36, manifest-list digest above).
COPY --from=wekanteam/wekan@sha256:4dbefe696a704de4f4fe3e5fb518668086fb4aa982cb80e6fc50393baf80b800 /build /build
COPY --from=wekanteam/wekan@sha256:4dbefe696a704de4f4fe3e5fb518668086fb4aa982cb80e6fc50393baf80b800 /usr/local/bin/node /usr/local/bin/node
RUN ln -s /usr/local/bin/node /usr/local/bin/nodejs

ENV WEKAN_DB=ferretdb \
    WRITABLE_PATH=/data \
    WITH_API=true

COPY entrypoint.sh /railway-entrypoint.sh
RUN chmod +x /railway-entrypoint.sh

EXPOSE 8080

# ENTRYPOINT (not CMD): the upstream image's own entrypoint is the Node
# script /build/wekan-entrypoint.mjs (CMD in the image). Our shell script
# derives ROOT_URL, then execs that same script with the bundle's node,
# so PID 1 stays node and signals propagate.
ENTRYPOINT ["/railway-entrypoint.sh"]

LABEL org.opencontainers.image.source="https://github.com/INAPP-Mobile/wekan"
