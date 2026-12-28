import type { IncomingMessage, ServerResponse } from "node:http";
import http from "node:http";
import { readFile } from "node:fs/promises";
import { join, normalize, extname } from "node:path";
import { fileURLToPath } from "node:url";
import { productRoutes } from "./routes/product.route.js";
import { sentimentRoutes } from "./routes/sentiment.routes.js";

const PORT = 3000;
const publicDir = fileURLToPath(new URL("../../client/dist", import.meta.url));
const contentTypes: Record<string, string> = {
  ".html": "text/html; charset=utf-8",
  ".css": "text/css; charset=utf-8",
  ".js": "text/javascript; charset=utf-8",
};

async function serveStatic(
  req: IncomingMessage,
  res: ServerResponse,
): Promise<void> {
  const url = new URL(req.url ?? "/", "http://localhost");
  const pathname = url.pathname === "/" ? "index.html" : url.pathname;
  const filePath = normalize(join(publicDir, pathname));
  if (!filePath.startsWith(publicDir)) {
    res.writeHead(403);
    res.end();
    return;
  }

  try {
    const data = await readFile(filePath);
    res.writeHead(200, {
      "content-type":
        contentTypes[extname(filePath)] ?? "application/octet-stream",
    });
    res.end(data);
  } catch (error) {
    res.writeHead(404, { "content-type": "text/plain" });
    res.end("Not Found");
  }
}

const server = http.createServer(
  async (req: IncomingMessage, res: ServerResponse) => {
    try {
      if (await productRoutes(req, res)) return;
      if (await sentimentRoutes(req, res)) return;
      await serveStatic(req, res);
    } catch (err) {
      console.error(err);
      res.writeHead(500, { "content-type": "text/plain" });
      res.end("Server Error");
    }
  },
);

server.listen(PORT, () => console.log(`Open http://localhost:${PORT}`));
