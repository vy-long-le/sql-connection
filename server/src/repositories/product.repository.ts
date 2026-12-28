import { pool } from "../config/database.js";
import type {
  Product,
  BestSeller,
  RevenueByCategory,
  RevenueByMonth,
  CustomerSegmentData,
  BoughtTogetherData,
} from "../models/product.model.js";

export async function findAll(limit: number) {
  const [rows] = await pool.query<Product[]>(
    "SELECT ma_sp, ten_sp, thuong_hieu, gia FROM san_pham LIMIT ?",
    [limit],
  );

  return rows;
}

export async function findProductById(id: number) {
  const [rows] = await pool.query<Product[]>(
    `SELECT ma_sp, ten_sp, thuong_hieu, gia
    FROM san_pham
    WHERE ma_sp = ?`,
    [id],
  );

  return rows;
}

export async function listTrendingProducts(day: number) {
  const [rows] = await pool.query<Product[]>(
    `SELECT sp.ma_sp, sp.ten_sp, sp.thuong_hieu, sp.gia, SUM(ct.SoLuong) AS tong_ban_tuan
    FROM hoa_don hd
    JOIN chi_tiet_hoa_don ct ON ct.MaHD = hd.ma_hd
    JOIN san_pham sp ON sp.ma_sp = ct.MaSP
    WHERE hd.ngay_mua >= DATE_SUB(NOW(), INTERVAL ? DAY)
    GROUP BY sp.ma_sp, sp.ten_sp
    ORDER BY tong_ban_tuan DESC
    LIMIT 4`,
    [day],
  );

  return rows;
}

export async function personalizedProducts(id: number) {
  const [rows] = await pool.query<Product[]>(
    `WITH user_interest AS (SELECT ct.MaSP AS ma_sp, 40 AS score
    FROM hoa_don hd
    JOIN chi_tiet_hoa_don ct ON hd.ma_hd = ct.MaHD
    WHERE hd.ma_kh = ?
    UNION ALL SELECT ma_sp, 20
      FROM view_history
      WHERE ma_kh = ?
    UNION ALL SELECT ma_sp, 20
      FROM product_like
      WHERE ma_kh = ?
    UNION ALL SELECT ma_sp, 10
      FROM rating
      WHERE ma_kh = ?
    UNION ALL SELECT ma_sp, 10
      FROM comment
      WHERE ma_kh = ?)
    SELECT sp.ma_sp, sp.ten_sp, sp.thuong_hieu, sp.gia, SUM(ui.score) AS total_score
    FROM user_interest ui
    JOIN san_pham sp ON ui.ma_sp = sp.ma_sp
    GROUP BY sp.ma_sp, sp.ten_sp
    ORDER BY total_score DESC
    LIMIT 4`,
    [id, id, id, id, id],
  );

  return rows;
}

// Chart: "Sản phẩm bán chạy" (homepage). Query: database/queries/sheet_2.sql, search "-- 1. BEST SELLER"
export async function bestSellerProducts(limit: number) {
  const [rows] = await pool.query<BestSeller[]>(
    `
    SELECT sp.ten_sp, SUM(ct.SoLuong) AS tong_ban
    FROM hoa_don hd
    JOIN chi_tiet_hoa_don ct ON ct.MaHD = hd.ma_hd
    JOIN san_pham sp ON sp.ma_sp = ct.MaSP
    GROUP BY sp.ma_sp, sp.ten_sp
    ORDER BY tong_ban DESC
    LIMIT ?`,
    [limit],
  );

  return rows;
}

export async function revenueByCategory() {
  const [rows] = await pool.query<RevenueByCategory[]>(
    `
    SELECT dm.ten_dm, SUM(ct.DonGia * ct.SoLuong) AS doanh_thu
    FROM chi_tiet_hoa_don ct
    JOIN san_pham sp ON ct.MaSP = sp.ma_sp
    JOIN danh_muc dm ON dm.ma_dm = sp.ma_dm
    JOIN hoa_don hd ON hd.ma_hd = ct.MaHD
    GROUP BY dm.ma_dm, dm.ten_dm
    ORDER BY doanh_thu DESC`,
  );

  return rows;
}

export async function revenueByMonth() {
  const [rows] = await pool.query<RevenueByMonth[]>(`
    SELECT DATE_FORMAT(hd.ngay_mua, '%Y-%m') AS nam_thang, SUM(ct.DonGia * ct.SoLuong) AS doanh_thu
    FROM chi_tiet_hoa_don ct
    JOIN hoa_don hd ON hd.ma_hd = ct.MaHD
    GROUP BY nam_thang
    ORDER BY nam_thang ASC`);

  return rows;
}

export async function customerSegmentData() {
  const [rows] = await pool.query<CustomerSegmentData[]>(`
    SELECT
      hd.ma_kh,
      COUNT(DISTINCT hd.ma_hd) AS luong_mua,
      SUM(ct.DonGia * ct.SoLuong) AS tong_gia_mua
    FROM hoa_don hd
    JOIN chi_tiet_hoa_don ct ON hd.ma_hd = ct.MaHD
    WHERE DATE_FORMAT(hd.ngay_mua, '%Y-%m-%d') BETWEEN '2026-11-01' AND '2026-11-30'
    GROUP BY hd.ma_kh
    ORDER BY tong_gia_mua DESC
    `);

  return rows;
}

// Table: "Thường được mua cùng" (homepage). Query: database/queries/sheet_2.sql, search "-- 3b." (confidence and lift are calculated by the server)
export async function boughtTogetherData(productId: number) {
  const [rows] = await pool.query<BoughtTogetherData[]>(
    {
      sql: `
        SELECT p.*,
          (SELECT COUNT(DISTINCT ct.MaHD)
            FROM chi_tiet_hoa_don ct JOIN hoa_don h ON h.ma_hd = ct.MaHD
          WHERE ct.MaSP = :productId) AS chosen_orders,
          (SELECT COUNT(DISTINCT ct.MaHD)
            FROM chi_tiet_hoa_don ct JOIN hoa_don h ON h.ma_hd = ct.MaHD
          WHERE ct.MaSP = p.ma_sp) AS other_orders,
          (SELECT COUNT(*) FROM hoa_don) AS total_orders 
        FROM (
          SELECT ct2.MaSP AS ma_sp, sp.ten_sp, COUNT(DISTINCT ct1.MaHD) AS pair_count
            FROM chi_tiet_hoa_don ct1
            JOIN chi_tiet_hoa_don ct2 ON ct1.MaHD = ct2.MaHD AND ct1.MaSP <> ct2.MaSP
            JOIN san_pham sp ON sp.ma_sp = ct2.MaSP
            JOIN hoa_don h ON h.ma_hd = ct2.MaHD
          WHERE ct1.MaSP = :productId
          GROUP BY ct2.MaSP, sp.ten_sp
          ORDER BY pair_count DESC
          LIMIT 10
          ) AS p
        ORDER BY p.pair_count DESC
        `,
      namedPlaceholders: true,
    },
    { productId },
  );

  return rows;
}