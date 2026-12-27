import {
  customerSegmentData,
  boughtTogetherData,
} from "../repositories/product.repository.js";
import type {
  CustomerSegment,
  CustomerSegmentData,
  Segment,
  BoughtTogetherResult,
  BoughtTogetherData,
} from "../models/product.model.js";

function categorizedSegment(ordersNum: number, spent: number): Segment {
  if (ordersNum >= 3 && spent >= 1_000_000_000) {
    return "VIP";
  } else if (ordersNum >= 2) {
    return "Regular";
  } else {
    return "Occasional";
  }
}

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

export async function boughtTogether(
  productId: number,
): Promise<BoughtTogetherResult[]> {
  const data: BoughtTogetherData[] = await boughtTogetherData(productId);

  const result: BoughtTogetherResult[] = data.map((d) => {
    const confidence = d.chosen_orders > 0 ? d.pair_count / d.chosen_orders : 0;
    const lift =
      d.total_orders > 0 ? confidence / (d.other_orders / d.total_orders) : 0;

    return {
      ma_sp: d.ma_sp,
      ten_sp: d.ten_sp,
      pair_count: d.pair_count,
      confidence: Number(confidence.toFixed(3)),
      lift: Number(lift.toFixed(3)),
    };
  });

  return result;
}
