import { test, expect } from "vitest";

test("GET /best-sellers", async () => {
  const response = await fetch("http://localhost:3000/api/best-sellers");

  expect(response.status).toBe(200);
  expect(response.headers.get("content-type")).toBe(
    "application/json; charset=utf-8",
  );

  const body = await response.json();

  expect(body).toBeInstanceOf(Array);
  expect(body.length).toBeGreaterThanOrEqual(1);
  expect(body.length).toBeLessThanOrEqual(10);

  if (Array.isArray(body)) {
    for (const item of body) {
      const ten_sp = "ten_sp" in item ? item.ten_sp : undefined;
      const tong_ban = "tong_ban" in item ? item.tong_ban : undefined;

      expect(ten_sp).not.toBeUndefined();
      expect(tong_ban).not.toBeUndefined();

      const validTenSp = typeof ten_sp === "string" || ten_sp === null;
      const validTongBan = typeof tong_ban === "number";

      expect(validTenSp).toBe(true);
      expect(validTongBan).toBe(true);
    }

    const arr = body.map((b) => b.tong_ban);
    for (let i = 0; i < arr.length - 1; i++) {
      expect(arr[i]).toBeGreaterThanOrEqual(arr[i + 1]);
    }
  }
});
