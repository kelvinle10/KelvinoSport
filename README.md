# 🏃 KelvinoSport — Sports E-commerce Web Application

Website thương mại điện tử bán đồ thể thao, xây dựng theo mô hình MVC với Java Servlet/JSP thuần (không framework).
Đồ án môn PRJ301 — FPT University.

## 🛠️ Công nghệ sử dụng
- **Backend**: Java Servlet, JSP (Jakarta EE / Tomcat 10+)
- **Database**: SQL Server, JDBC (PreparedStatement thuần)
- **Frontend**: HTML/CSS3 (CSS Grid, Flexbox), Vanilla JavaScript (không dùng Bootstrap/jQuery)
- **IDE**: Apache NetBeans

## ✨ Tính năng chính
- Đăng ký / đăng nhập, phân quyền Admin & Customer qua `AuthFilter`
- Giỏ hàng, đặt hàng với hạng thành viên (freeship, giảm giá theo tổng chi tiêu)
- **Flash Drop**: mua giới hạn số lượng, chống race condition bằng atomic UPDATE
- Đánh giá sản phẩm (chỉ user đã mua mới được review)
- Trang quản trị Admin: CRUD sản phẩm/danh mục/thương hiệu, quản lý đơn hàng, thống kê doanh thu

## 🚀 Cài đặt & chạy project

1. Clone repo:
   ```bash
   git clone https://github.com/kelvinle10/KelvinoSport.git
   ```
2. Import file `KelvinoRealDB.sql` vào SQL Server để tạo database.
3. Copy `src/conf/ConnectDB.properties.example` thành `src/conf/ConnectDB.properties`, điền đúng thông tin kết nối DB của bạn.
4. Mở project bằng NetBeans, deploy lên Apache Tomcat 10+ (yêu cầu `jakarta.servlet.*`).
5. Truy cập `http://localhost:8080/KelvinoSport`

## 📂 Cấu trúc thư mục
```
src/java/model      → POJO classes
src/java/dao         → Data Access Objects (JDBC)
src/java/controller  → Servlets (Controller)
web/view             → JSP views
```

## 👤 Tác giả
Kelvin Le — FPT University
