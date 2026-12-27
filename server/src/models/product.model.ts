import type { RowDataPacket } from "mysql2/promise";

export interface Product extends RowDataPacket {
  ma_sp: number;
  ten_sp: string | null;
  thuong_hieu: string | null;
  gia: number | null;
  tong_ban_tuan?: number | null;
}

export interface BestSeller extends RowDataPacket {
  ten_sp: string | null;
  tong_ban: number;
}

export interface RevenueByCategory extends RowDataPacket {
  ten_dm: string | null;
  doanh_thu: number;
}

export interface RevenueByMonth extends RowDataPacket {
  nam_thang: string;
  doanh_thu: number;
}

export interface CustomerSegmentData extends RowDataPacket {
  ma_kh: number;
  luong_mua: number;
  tong_gia_mua: number;
}

export interface CustomerSegment {
  segment: Segment;
  count: number;
}

export type Segment = "VIP" | "Regular" | "Occasional";

export interface BoughtTogetherData extends RowDataPacket {
  ma_sp: number;
  ten_sp: string;
  pair_count: number;
  chosen_orders: number;
  other_orders: number;
  total_orders: number;
}

export interface BoughtTogetherResult {
  ma_sp: number;
  ten_sp: string;
  pair_count: number;
  confidence: number;
  lift: number;
}
