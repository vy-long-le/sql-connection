import { constants, copyFileSync } from "node:fs";

const example = new URL("../.env.example", import.meta.url);
const target = new URL("../.env", import.meta.url);

try {
  copyFileSync(example, target, constants.COPYFILE_EXCL);
  console.log("Created .env. Edit it if your database setup differs.");
} catch (error) {
  if (error.code !== "EEXIST") throw error;
  console.log(".env already exists. Left unchanged.");
}
