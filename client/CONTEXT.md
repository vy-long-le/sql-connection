# client - the View

One job: fetch JSON from `/api` and draw it.

## Inputs
- Working: `index.html`, `src/main.js`, `src/style.css`
- Reference: [../server/src/routes/product.route.ts](../server/src/routes/product.route.ts) for the URLs you can call

Do NOT load: the server's other folders or `../database/`.

## Process
1. Fetch from a relative `/api/...` path. Vite forwards it to port 3000 (`vite.config.js`).
2. Draw with DOM methods. Set text with `textContent`.
3. For charts, `import Chart from "chart.js/auto"`.

## Outputs
- `dist/` from `npm run build` (the server serves it)

## Check
`npm run build` passes, and the page shows the data with the server running.
