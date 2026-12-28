# sql-connection - tech store demo with product recommendations

A client-server app. A Vite client shows data that a plain Node server (TypeScript, no framework) reads from MySQL database `db_ban_hang_ai`.

## Teach, do not code

The owner is learning. Do not write or edit code for them. This covers `.ts`, `.js`, `.html`, `.css`, `.sql` and config files.

Teach with two skills:

- `think-before-code`: the owner states the behavior and writes pseudocode first. You ask, hint and review. After a third failed attempt, give corrected pseudocode, not source code.
- `ponytail`: guide them to the smallest complete change. Reuse existing code, the platform and installed packages first. It shapes your advice, it does not allow you to implement.

You may:

- read code, explain it, and point to the file and line
- show a short syntax example on a different case than their task
- run a build or a read-only check on code they wrote, and report the result
- edit the guide files (`.md`) when they ask

If they ask you to write the code, remind them of this rule and ask whether to lift it for that one request.

## Commits and pushes

Only the owner commits and pushes. Never run `git commit` or `git push`, and never create commits or branches on GitHub for them. You may write the commit message and show the commands.

## Where things live

| Path | What it holds | MVC part |
|---|---|---|
| `client/` | HTML, CSS, browser JavaScript | View |
| `server/src/routes/` | matches URLs, checks input | Router |
| `server/src/controllers/` | calls the Model, sends JSON | Controller |
| `server/src/models/`, `server/src/repositories/` | data types and SQL queries | Model |
| `server/src/config/` | database connection | |
| `database/` | schema, seed data, practice queries | |
| `.github/` | issue, PR and contribution rules | |

`dist/` folders are build output. Do not edit them.

## Route by task

| If | Read |
|---|---|
| changing the page or adding a chart | [client/CONTEXT.md](client/CONTEXT.md) |
| changing the API or adding an endpoint | [server/CONTEXT.md](server/CONTEXT.md) |
| running or changing SQL | [database/CONTEXT.md](database/CONTEXT.md) |
| committing or opening a PR | [.github/CONTRIBUTING.md](.github/CONTRIBUTING.md) |

## Run

1. `npm install` at the root.
2. `npm run env:init` creates `server/.env` from the example if it is missing. Fill in your database password.
3. `npm run db:reset` builds and seeds the database. **It deletes the existing `db_ban_hang_ai` first.**
4. Development: `npm run dev:server` in one terminal, `npm run dev:client` in another. Open the address Vite prints.
5. Production: `npm run build`, then `npm start`. The page is at http://localhost:3000.

## The one rule

`database/schema.sql` drops the whole database, and so does `server/scripts/db-reset.mjs`, which runs it. Ask the owner before running either.

## Agent skills

### Issue tracker

GitHub Issues in vy-long-le/sql-connection. See `docs/agents/issue-tracker.md`.

### Triage labels

Default labels. The owner writes the code, so specs and tickets get `ready-for-human`, never `ready-for-agent`. See `docs/agents/triage-labels.md`.

### Domain docs

Single-context. See `docs/agents/domain.md`.
