import "node:http";

declare module "node:http" {
  interface IncomingMessage {
    user_id?: number;
  }
}
