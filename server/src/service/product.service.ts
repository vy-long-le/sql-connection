import { customerSegmentData } from "../repositories/product.repository.js";
import type {
  CustomerSegment,
  CustomerSegmentData,
  Segment,
} from "../models/product.model.js";

export async function customerSegment(): Promise<CustomerSegment[]> {
  const data: CustomerSegmentData[] = await customerSegmentData();

  let vipCount = 0;
  let regularCount = 0;
  let occasionalCount = 0;

  for (const d of data) {
    const segment = categorizedSegment(d.luong_mua, d.tong_gia_mua);

    if (segment === "VIP") {
      vipCount++;
    } else if (segment === "Regular") {
      regularCount++;
    } else {
      occasionalCount++;
    }
  }

  const result: CustomerSegment[] = [
    { segment: "VIP", count: vipCount },
    { segment: "Regular", count: regularCount },
    { segment: "Occasional", count: occasionalCount },
  ];

  return result;
}

function categorizedSegment(ordersNum: number, spent: number): Segment {
  if (ordersNum >= 3 && spent >= 1_000_000_000) {
    return "VIP";
  } else if (ordersNum >= 2) {
    return "Regular";
  } else {
    return "Occasional";
  }
}
