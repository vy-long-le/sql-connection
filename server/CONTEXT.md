# server - routes, controllers and model

One job: answer `/api` requests with JSON, and serve the built client in production.

## Request flow

`src/server.ts` -> `src/routes/` -> `src/controllers/` -> `src/repositories/` -> MySQL

A request that no route matches is served from `../client/dist`.

## Inputs
- Working: the files of the one feature you are changing
- Reference: [../database/01_schema.sql](../database/01_schema.sql) for table and column names

Do NOT load: `../database/02_seed.sql` or the practice queries.

## Process: add an endpoint
1. Add the row type in `src/models/`.
2. Add the query in `src/repositories/`. Pass values as `?` parameters.
3. Add the handler in `src/controllers/`.
4. Match the URL and check input in `src/routes/`.

Imports of local files end in `.js`, because the compiled output is what runs.

## Outputs
- `dist/` from `npm run build`

## Check
`npm run build` passes, and the new URL returns the expected JSON.
