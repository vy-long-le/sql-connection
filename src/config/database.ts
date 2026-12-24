import mysql from "mysql2/promise";

function env(name: string): string {
  const value = process.env[name];
  if (value === undefined) {
    throw new Error(`Missing ${name} in .env file`);
  }
  return value;
}

export const pool = mysql.createPool({
  host: env(`DB_HOST`),
  port: Number(env(`DB_PORT`)),
  user: env(`DB_USER`),
  password: env(`DB_PASSWORD`),
  database: env(`DB_NAME`),
  decimalNumbers: true,
});
