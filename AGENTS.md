# AGENTS.md

## Overview
ESM (`"type": "module"`) Node.js REST API using Express 5 and `pg` against PostgreSQL. No build step, no tests, no lint/typecheck config, no TypeScript.

## Commands
- `npm start` — run `src/index.js` once, loading `.env` via `node --env-file-if-exists=.env` (requires Node >= 22.9).
- `npm run dev` — same with `node --watch` (auto-restart on file change).
- No test runner exists; verify changes by running the server and hitting endpoints with curl.

## Environment
- Config comes from env vars loaded from `.env` (gitignored). Copy `.env.example` to `.env`: `PORT`, `NODE_ENV`, `DB_HOST`, `DB_PORT`, `DB_NAME`, `DB_USER`, `DB_PASSWORD`.
- `src/config.js` validates required DB vars at startup (fails fast if any is `undefined`; `DB_PASSWORD=""` is accepted). `PORT` defaults to `3001`; `DB_PORT` must be a positive integer.
- `src/db.js` exports `pool` built from `config.js`'s `dbConfig`. PostgreSQL must be running with database `BdPlantaTachira`; server logs `Server is running on port 3001` even if DB is unreachable, and connection failures surface on the first query.

## Entry points & structure
- `src/index.js` — Express app: `morgan` (format `combined` in production, `dev` otherwise) -> `express.json()` -> `usuarioRoutes` -> `notFound` -> `errorHandler`.
- `src/routes/usuario.routes.js` — default-exported `Router` with CRUD for `usuario` (lowercase filename; import matches). Routes declare full paths (`/Usuario`, `/Usuario/:usuarioid`), so there is no mount prefix.
- `src/middlewares/errorHandler.js` — `notFound` returns 404 JSON; `errorHandler` returns `{ message }` JSON: 400 for invalid JSON/Postgres validation errors (`23502`, `23514`, `22P02`), 409 for unique/FK violations (`23505`, `23503`), 500 generic for unexpected errors (logged server-side only).
- `src/config.js` / `src/db.js` — env validation and `pg.Pool`.

## Conventions & gotchas
- User columns in SQL are snake_case (`nombre_usuario`, `apellido_usuario`, `username_usuario`, `contrasena_usuario`, `id_rol`, `id_personal_mantenimiento`, PK `id_usuario`). Passwords are still stored/returned in plain text; auth/hashing is not implemented yet.
- Route handlers are `async` and let rejected `pool.query` promises propagate to `errorHandler` (Express 5 handles async errors). Do not swallow errors with ad-hoc 500 responses.
- Routes currently return `SELECT *` results including `contrasena_usuario`; do not add the password to logs.
- SQL schema files at repo root: `database/db.sql` (creation script, uppercase mixed-case identifiers like `Departamento`) and `script_completo_bd.sql` (pg_dump-style export including `CREATE DATABASE "BdPlantaTachira"`). Neither is auto-run by the app; table/column names in `src/routes/*.js` are authoritative for queries.
- Adding a new route: create `src/routes/<name>.routes.js` (lowercase filename) default-exporting a `Router` with full path strings, then import and `app.use()` it before `notFound`.
