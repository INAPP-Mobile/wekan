# Deploy and Host

[![Deploy on Railway](https://railway.app/button.svg)](https://railway.com/deploy/wekan?utm_campaign=wekan)

![WeKan board views](https://raw.githubusercontent.com/INAPP-Mobile/wekan/main/assets/wekan-board-views.png)

WeKan is the open-source kanban board — a self-hosted Trello alternative. This template ships WeKan v13.36 (MIT) pinned by digest as a single service with its database built in, so the deploy form has zero fields: register the first account and it becomes the admin.

## About Hosting

One click deploys a single WeKan service with a persistent volume at `/data`. The bundled FerretDB v1 (SQLite) database runs inside the same container — no separate database service to wire up, and boards, cards, attachments, and the database all survive redeploys on the one volume. Railway's injected `PORT` is honored on every boot, and the public URL is derived from the live domain.

What gets deployed:

- **wekan** — WeKan v13.36 (Meteor) with bundled FerretDB v1 (SQLite), volume `/data`
- **Admin account** — the first account registered in the UI becomes the admin; signup needs no SMTP

## Why Deploy

- **Zero-fuss start:** no database service, no wizard, no email setup — the first registration is the admin.
- **Real kanban:** boards, lists, cards, swimlanes, checklists, due dates, and attachments, with live updates.
- **Always-on by design:** the board runs continuously, so the team always has a live view of the work.

## Common Use Cases

- Run a team task board: backlog, doing, done — with checklists and due dates per card.
- Replace Trello for a small team or side project with a board you own outright.
- Track a personal project or content pipeline with swimlanes per stream.

## Dependencies for WeKan Hosting

- The wekan service with a volume at `/data`, created by the template. A custom domain and an SMTP server are optional.

### Deployment Dependencies

| Setting | Value |
|---|---|
| Runtime | WeKan v13.36 (Meteor/Node) + bundled FerretDB v1 (SQLite) |
| Plan | Hobby; one service |
| Port | Railway's injected `PORT`, honored on every boot (default 8080) |
| Persistence | One Railway volume at `/data` |
| Healthcheck | `/sign-in` (unauthenticated 200 when the app is ready) |

| Variable | Value | Notes |
|---|---|---|
| `WEKAN_DB` | `ferretdb` | Baked in the image; starts the bundled FerretDB (SQLite) in-container |
| `WRITABLE_PATH` | `/data` | Baked in the image; database + attachments on the volume |
| `WITH_API` | `true` | Baked in the image; enables the REST API and board/card exports |
| `ROOT_URL` | _(derived at boot)_ | Derived from the live `RAILWAY_PUBLIC_DOMAIN` on every boot |
| `PORT` | _(injected by Railway)_ | The app listens on the injected port |
| `MAIL_URL` | _(unset)_ | Optional SMTP for verification/reset emails; signup works without it |

Baked internals: `WEKAN_DB=ferretdb`, `WRITABLE_PATH=/data`, `WITH_API=true`, Node heap auto-sized from the container limit.
