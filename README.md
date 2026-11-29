# WeKan

[![Deploy on Railway](https://railway.app/button.svg)](https://railway.com/deploy/wekan?utm_campaign=wekan)

![WeKan board views](assets/wekan-board-views.png)

Screenshot: WeKan board views — upstream screenshot (wekan.fi), showing the kanban board with swimlanes that ships with this template.

WeKan is the open-source kanban board — a self-hosted Trello alternative for teams that want their boards, cards, and attachments on infrastructure they control. This template ships WeKan v13.36 (MIT) pinned by digest as a single service with its database built in (bundled FerretDB on SQLite — no separate database service), so the first login lands straight on a working board.

## Source Repository

[https://github.com/INAPP-Mobile/wekan](https://github.com/INAPP-Mobile/wekan)

## Deploy and Host

One click deploys a single WeKan service with a persistent volume at `/data` (boards, cards, attachments, and the database survive redeploys). Railway's injected `PORT` is honored on every boot, and the public URL is derived from the live domain, so links and invites work without configuration.

What gets deployed:

- **wekan** — WeKan v13.36 (Meteor) with the bundled FerretDB v1 (SQLite) database running in the same container, volume `/data`
- **Admin account** — the first account registered in the UI becomes the admin; no password to dig out of logs, no email setup needed to sign up

Register the first account (it becomes admin), create a board, add lists and cards, and drag cards between lists. Close registration from the Admin Panel once your team is in.

## Why Deploy

- **Zero-fuss start:** no database service to wire up, no wizard, no SMTP needed to sign up — the bundled FerretDB starts inside the same container.
- **Real kanban:** boards, lists, cards, swimlanes, checklists, due dates, attachments, and WIP limits, with live updates across browsers.
- **Always-on by design:** the board runs continuously, so your team always has a live view of the work.
- **Private by default:** boards, cards, and attachments stay in infrastructure you control.

## Common Use Cases

- Run a team task board: backlog, doing, done — with checklists and due dates per card.
- Replace Trello for a small team or side project with a board you own outright.
- Track a personal project or content pipeline with swimlanes per stream.
- Use as a lightweight project tracker alongside the rest of your self-hosted stack.

## Configuration

| Variable | Default | What it does |
|---|---|---|
| `WEKAN_DB` | `ferretdb` (baked) | Database backend. `ferretdb` starts the bundled FerretDB v1 (SQLite) in-container; `mongodb` uses an external `MONGO_URL` instead. |
| `WRITABLE_PATH` | `/data` (baked) | Data directory: database at `/data/files/db`, attachments and avatars under `/data/files`. The Railway volume is mounted here. |
| `WITH_API` | `true` (baked) | Enables the REST API and board/card exports (PDF/Excel/JSON/CSV). Off by default upstream. |
| `ROOT_URL` | _(derived at boot)_ | Meteor's public URL, derived from the live `RAILWAY_PUBLIC_DOMAIN` on every boot. Do not set it by hand. |
| `PORT` | _(injected by Railway)_ | The app listens on the injected port (upstream entrypoint binds `$PORT`, default 8080). |
| `MAIL_URL` | _(unset)_ | SMTP URL for verification/password-reset emails (e.g. `smtp://user:pass@smtp.example.com:587`). Unset is fine: signup completes without SMTP — the verification email is best-effort and a mail failure no longer blocks registration. |
| `MONGO_URL` / `MONGO_OPLOG_URL` | _(unset)_ | Only for `WEKAN_DB=mongodb` (external MongoDB instead of the bundled FerretDB). Not used by this template. |

Baked internals: `WEKAN_DB=ferretdb`, `WRITABLE_PATH=/data`, `WITH_API=true`, Node heap auto-sized from the container limit by the upstream entrypoint.

### Deployment Dependencies

- Plan: Hobby; one service.
- Runtime: WeKan v13.36 (Meteor/Node) + bundled FerretDB v1 (SQLite).
- Port: Railway's injected `PORT`, honored on every boot (default 8080).
- Persistence: one Railway volume at `/data`.
- Healthcheck: `/sign-in` (unauthenticated 200 when the app is ready; first boot takes a few minutes while FerretDB initializes and Meteor builds its indexes).
