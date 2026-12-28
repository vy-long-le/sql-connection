import mysql2 from "mysql2/promise";
import { readFileSync } from "node:fs";

const DB_HOST = process.env.DB_HOST || "localhost";
const DB_PORT = process.env.DB_PORT || "3306";
const DB_USER = process.env.DB_USER || "root";
const DB_PASSWORD = process.env.DB_PASSWORD || "";
const DB_NAME = process.env.DB_NAME || "db_ban_hang_ai";

if (DB_NAME !== "db_ban_hang_ai") {
  console.error(
    `The SQL files only build db_ban_hang_ai, but DB_NAME=${DB_NAME}.`,
  );
  process.exit(1);
}

if (!["localhost", "127.0.0.1"].includes(DB_HOST)) {
  console.error(`Refusing to reset a non-local database (DB_HOST=${DB_HOST}).`);
  process.exit(1);
}

function toQueries(sql) {
  const parts = sql.split(/^DELIMITER[ \t]+(\S+)[ \t]*\r?$/m);
  const queries = [];
  let delimiter = ";";

  for (let i = 0; i < parts.length; i += 2) {
    if (i > 0) delimiter = parts[i - 1];

    const chunks = delimiter === ";" ? [parts[i]] : parts[i].split(delimiter);
    for (const chunk of chunks) {
      const hasSql =
        chunk.replace(/\/\*[\s\S]*?\*\/|(--|#).*$/gm, "").trim() !== "";
      if (hasSql) queries.push(chunk);
    }
  }

  return queries;
}

let connection;

try {
  connection = await mysql2.createConnection({
    host: DB_HOST,
    port: DB_PORT,
    user: DB_USER,
    password: DB_PASSWORD,
    multipleStatements: true,
    allowPublicKeyRetrieval: true,
  });

  for (const name of ["schema", "seed"]) {
    const file = new URL(`../../database/${name}.sql`, import.meta.url);
    console.log(`Running ${name}.sql`);
    for (const query of toQueries(readFileSync(file, "utf8"))) {
      await connection.query(query);
    }
  }
  console.log("Database ready.");
} catch (error) {
  console.error(
    `Cannot connect to ${DB_HOST}:${DB_PORT}: ${error.code ?? error.message}`,
  );
  process.exit(1);
} finally {
  connection !== undefined ? await connection?.end() : "Setup fail";
}
