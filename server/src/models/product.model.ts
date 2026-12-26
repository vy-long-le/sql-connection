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
