# TechStore AI

Trang web demo cửa hàng công nghệ, vẽ biểu đồ Chart.js từ các câu truy vấn SQL.

- **Client:** TypeScript, Vite, Chart.js
- **Server:** Node `http` thuần và TypeScript, `mysql2`
- **Cơ sở dữ liệu:** MySQL 8, schema `db_ban_hang_ai`

## Yêu cầu

- Node.js 22.12 trở lên
- MySQL 8 đang chạy trên máy này

## Cài đặt

Chạy các lệnh sau ở thư mục gốc của dự án.

```bash
npm install
npm run env:init     # tạo server/.env nếu chưa có
```

Mở `server/.env` và điền `DB_PASSWORD` (sửa thêm `DB_USER` hoặc `DB_PORT` nếu máy bạn khác).

```bash
npm run db:reset     # tạo bảng và nạp dữ liệu mẫu (có thể mất một đến hai phút)
npm run build
npm start
```

> **Cảnh báo:** `npm run db:reset` sẽ xoá toàn bộ database `db_ban_hang_ai` đang có trước khi tạo lại.

Sau đó mở:

- http://localhost:3000 : cửa hàng và thống kê bán hàng
- http://localhost:3000/cam-xuc.html : các biểu đồ đánh giá và cảm xúc

## Biểu đồ và câu truy vấn

Câu SQL mà server chạy nằm trong `server/src/repositories/`. Phía trên mỗi hàm có một dòng chú thích ghi tên biểu đồ và câu truy vấn gốc. Để xem tất cả, tìm `Chart:` hoặc `Table:` trong toàn dự án.

Mở file truy vấn (ví dụ bằng MySQL Workbench) và tìm đoạn chữ ở cột cuối.

### Trang cảm xúc

| Biểu đồ | Loại | File trong `database/queries/` | Tìm đoạn |
|---|---|---|---|
| Khách nghĩ gì? | Vành khuyên (doughnut) | `sheet_6.sql` | `-- 6c.` |
| Được khen về điều gì | Vùng cực (polar area) | `sheet_6.sql` | `-- 9. AI tìm nguyên nhân` |
| Được yêu thích nhất | Cột ngang | `sheet_6.sql` | `-- 8a` |
| Tốt nhất và tệ nhất (10 món cao nhất) | Cột hai chiều | `sheet_6.sql` | `-- 8a` |
| Tốt nhất và tệ nhất (5 món thấp nhất) | Cột hai chiều | `sheet_5.sql` | `-- 5b. Worst 5` |
| Khen và chê theo sản phẩm | Cột chồng | `sheet_6.sql` | `-- 11. Bảng AI Product Insight` (câu cuối của mục này) |
| Sao và lời nói có khớp? | Phân tán (scatter) | `sheet_5.sql` | `-- 6a. Rating and sentiment` |
| Ba món dẫn đầu | Radar | `sheet_8.sql` | `-- 5b. The same idea` |
| Điểm gợi ý | Bong bóng | `sheet_8.sql` | `-- 5b. The same idea` |

### Trang chủ

| Mục | File trong `database/queries/` | Tìm đoạn |
|---|---|---|
| Sản phẩm bán chạy | `sheet_2.sql` | `-- 1. BEST SELLER` |
| Thường được mua cùng (bảng) | `sheet_2.sql` | `-- 3b.` |

Với "Thường được mua cùng", câu truy vấn trả về các sản phẩm và số lần được mua cùng. Cột độ tin cậy và lift do server tính nên không có trong kết quả truy vấn. Hãy đặt `@ma_sp` bằng mã của sản phẩm đang chọn trên trang.

Các biểu đồ còn lại ở trang chủ (doanh thu theo danh mục, doanh thu theo tháng, phân khúc khách hàng) không lấy từ file truy vấn.

## Cách đọc kết quả

- **Điểm cảm xúc dựa trên từ khoá**, không dùng mô hình AI. Từ khoá mạnh nhất trong bình luận quyết định điểm. Bình luận không có từ khoá là trung tính (Neutral).
- **Dữ liệu là dữ liệu mẫu được sinh ra.** `database/seed.sql` cho ra cùng một bộ dữ liệu ở mỗi lần chạy.
- **Điểm gợi ý** gồm: đánh giá 30%, cảm xúc 25%, lượt xem 15%, lượt thích 15%, lượt chia sẻ 15%. Mỗi thành phần được quy về thang 0 đến 1.
- **Biểu đồ radar** hiển thị giá trị đã quy về thang 0 đến 1. Trục lượt thích, chia sẻ và lượt xem được so với các sản phẩm khác trong top 10.
- Ở biểu đồ "Tốt nhất và tệ nhất", cột màu xanh khi điểm từ 0 trở lên. Một sản phẩm có thể thuộc 5 món thấp nhất mà điểm vẫn dương.

## Thư mục

| Đường dẫn | Nội dung |
|---|---|
| `client/` | trang web, giao diện và biểu đồ |
| `server/` | API (routes, controllers, repositories) và script cài đặt |
| `database/` | `schema.sql`, `seed.sql` và các file truy vấn |

Các câu `CREATE TABLE` trong `database/queries/` thuộc về bài tập. Trang web chỉ cần `schema.sql` và `seed.sql`.

## Phát triển

Chạy `npm run dev:server` ở một terminal và `npm run dev:client` ở terminal khác, rồi mở địa chỉ Vite in ra.
