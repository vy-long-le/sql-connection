import { test, expect, describe, it } from "vitest";

interface BestSellerExpectation {
  ten_sp: string | null;
  tong_ban: number;
}

interface GetBestSellersCase {
  title: string;
  limit?: string | null;
  expected: BestSellerExpectation[] | string;
}

const successDefaultRes: BestSellerExpectation[] = [
  { ten_sp: "iPhone 16", tong_ban: 9790 },
  { ten_sp: "AirPods Pro", tong_ban: 9516 },
  { ten_sp: "Apple Watch Ultra", tong_ban: 8080 },
  { ten_sp: "Sản phẩm 15", tong_ban: 7704 },
  { ten_sp: "Sản phẩm 12", tong_ban: 7626 },
  { ten_sp: "Sản phẩm 20", tong_ban: 7598 },
  { ten_sp: "Sản phẩm 19", tong_ban: 7584 },
  { ten_sp: "Sản phẩm 7", tong_ban: 7570 },
  { ten_sp: "Sản phẩm 8", tong_ban: 7455 },
  { ten_sp: "Sản phẩm 11", tong_ban: 7428 },
];

const successRes40: BestSellerExpectation[] = [
  { ten_sp: "iPhone 16", tong_ban: 9790 },
  { ten_sp: "AirPods Pro", tong_ban: 9516 },
  { ten_sp: "Apple Watch Ultra", tong_ban: 8080 },
  { ten_sp: "Sản phẩm 15", tong_ban: 7704 },
  { ten_sp: "Sản phẩm 12", tong_ban: 7626 },
  { ten_sp: "Sản phẩm 20", tong_ban: 7598 },
  { ten_sp: "Sản phẩm 19", tong_ban: 7584 },
  { ten_sp: "Sản phẩm 7", tong_ban: 7570 },
  { ten_sp: "Sản phẩm 8", tong_ban: 7455 },
  { ten_sp: "Sản phẩm 11", tong_ban: 7428 },
  { ten_sp: "Sản phẩm 16", tong_ban: 7407 },
  { ten_sp: "iPhone 15", tong_ban: 7363 },
  { ten_sp: "Sản phẩm 17", tong_ban: 7206 },
  { ten_sp: "Sản phẩm 9", tong_ban: 7202 },
  { ten_sp: "Samsung Galaxy S24", tong_ban: 7198 },
  { ten_sp: "Sản phẩm 13", tong_ban: 7180 },
  { ten_sp: "Sản phẩm 6", tong_ban: 7046 },
  { ten_sp: "Laptop XYZ", tong_ban: 7040 },
  { ten_sp: "Sản phẩm 14", tong_ban: 7037 },
  { ten_sp: "Sản phẩm 18", tong_ban: 7032 },
  { ten_sp: "Sản phẩm 297", tong_ban: 416 },
  { ten_sp: "Sản phẩm 433", tong_ban: 402 },
  { ten_sp: "Sản phẩm 385", tong_ban: 395 },
  { ten_sp: "Sản phẩm 334", tong_ban: 393 },
  { ten_sp: "Sản phẩm 114", tong_ban: 387 },
  { ten_sp: "Sản phẩm 178", tong_ban: 387 },
  { ten_sp: "Sản phẩm 362", tong_ban: 386 },
  { ten_sp: "Sản phẩm 121", tong_ban: 386 },
  { ten_sp: "Sản phẩm 470", tong_ban: 383 },
  { ten_sp: "Sản phẩm 233", tong_ban: 383 },
  { ten_sp: "Sản phẩm 476", tong_ban: 380 },
  { ten_sp: "Sản phẩm 429", tong_ban: 377 },
  { ten_sp: "Sản phẩm 73", tong_ban: 376 },
  { ten_sp: "Sản phẩm 173", tong_ban: 373 },
  { ten_sp: "Sản phẩm 330", tong_ban: 370 },
  { ten_sp: "Sản phẩm 318", tong_ban: 369 },
  { ten_sp: "Sản phẩm 261", tong_ban: 368 },
  { ten_sp: "Sản phẩm 481", tong_ban: 368 },
  { ten_sp: "Sản phẩm 107", tong_ban: 368 },
  { ten_sp: "Sản phẩm 403", tong_ban: 367 },
];

const cases: GetBestSellersCase[] = [
  {
    title: "no limit",
    expected: successDefaultRes,
  },
  {
    title: "limit=10",
    limit: "10",
    expected: successDefaultRes,
  },
  {
    title: "limit=40",
    limit: "40",
    expected: successRes40,
  },
  {
    title: "limit=-5",
    limit: "-5",
    expected: "Valid limit required",
  },
  {
    title: "limit=2.5",
    limit: "2.5",
    expected: "Valid limit required",
  },
  {
    title: "limit=0",
    limit: "0",
    expected: "Valid limit required",
  },
  {
    title: "limit=51",
    limit: "51",
    expected: "Valid limit required",
  },
];

describe("GET best-sellers?limit=?", () => {
  it.each(cases)("check $title", async ({ limit, expected }) => {
    const url = new URL("http://localhost:3000/api/best-sellers");
    if (limit != null) url.searchParams.set("limit", limit);
    const response = await fetch(url);

    if (typeof expected === "string") {
      expect(response.status).toBe(400);
      expect(await response.text()).toBe(expected);
      return;
    }

    expect(response.status).toBe(200);
    expect(response.headers.get("content-type")).toBe(
      "application/json; charset=utf-8",
    );

    const body: BestSellerExpectation[] = await response.json();
    expect(body).toBeInstanceOf(Array);
    expect(body.length).toBeGreaterThanOrEqual(1);
    expect(body.length).toBeLessThanOrEqual(Number(limit ?? 10));

    for (const item of body) {
      const ten_sp: string | null | undefined =
        "ten_sp" in item ? item.ten_sp : undefined;
      const tong_ban: number | undefined =
        "tong_ban" in item ? item.tong_ban : undefined;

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

    expect(body).toEqual(expected);
  });
});
