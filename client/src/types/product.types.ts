export interface Product {
  ma_sp: number;
  ten_sp: string | null;
  thuong_hieu: string | null;
  gia: number | null;
  tong_ban_tuan?: number | null;
}

export interface BestSeller {
  ten_sp: string | null;
  tong_ban: number;
}

export interface RevenueByCategory {
  ten_dm: string | null;
  doanh_thu: number;
}

export interface RevenueByMonth {
  nam_thang: string;
  doanh_thu: number;
}

export interface CustomerSegment {
  segment: Segment;
  count: number;
}

export type Segment = "VIP" | "Regular" | "Occasional";

export interface BoughtTogetherResult {
  ma_sp: number;
  ten_sp: string | null;
  pair_count: number;
  confidence: number;
  lift: number;
}

export interface SelectedProduct {
  ma_sp: number;
  ten_sp: string | null;
}
