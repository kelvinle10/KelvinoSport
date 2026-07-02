package dao;

import java.sql.SQLException;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;
import model.MyDAO;
import model.Product;

// DAO xử lý toàn bộ thao tác CRUD với bảng Products trong database
public class ProductDAO extends MyDAO {

    // Map ResultSet sang đối tượng Product (yêu cầu query có JOIN BrandName, CategoryName)
    private Product extractProduct() throws SQLException {
        Product p = new Product();
        p.setProductId(rs.getInt("ProductId"));
        p.setProductName(rs.getString("ProductName"));
        p.setDescription(rs.getString("Description"));
        p.setPrice(rs.getDouble("Price"));
        p.setStock(rs.getInt("Stock"));
        p.setImageUrl(rs.getString("ImageUrl"));
        p.setBrandId(rs.getInt("BrandId"));
        p.setCategoryId(rs.getInt("CategoryId"));
        p.setStatus(rs.getBoolean("Status"));
        // Chuyển Timestamp SQL sang java.util.Date
        Timestamp ts = rs.getTimestamp("CreatedDate");
        if (ts != null) {
            p.setCreatedDate(new java.util.Date(ts.getTime()));
        }
        p.setBrandName(rs.getString("BrandName"));
        p.setCategoryName(rs.getString("CategoryName"));

        // Đọc thông tin Flash Drop nếu có
        Timestamp dropTs = rs.getTimestamp("DropStartTime");
        if (dropTs != null) {
            p.setDropStartTime(new java.util.Date(dropTs.getTime()));
        }
        int dropQty = rs.getInt("DropQuantity");
        // wasNull() kiểm tra giá trị NULL trong SQL, tránh nhầm 0 với null
        if (!rs.wasNull()) {
            p.setDropQuantity(dropQty);
        }
        return p;
    }

    // Câu SELECT JOIN chung, tái sử dụng trong nhiều query để tránh lặp code
    private static final String JOIN_SQL
            = "SELECT p.*, b.BrandName, c.CategoryName FROM Products p "
            + "JOIN Brands b ON p.BrandId = b.BrandId "
            + "JOIN Categories c ON p.CategoryId = c.CategoryId ";

    // Tìm kiếm sản phẩm cho trang người dùng; hỗ trợ lọc theo từ khóa, hãng, danh mục, khoảng giá
    // Sản phẩm Flash Drop còn suất bị ẩn khỏi danh sách thường (chỉ hiện ở banner riêng)
    public List<Product> searchProducts(String keyword, Integer brandId, Integer categoryId, Double minPrice, Double maxPrice) {
        List<Product> list = new ArrayList<>();
        // Xây dựng câu SQL động tùy theo các tham số được truyền vào
        StringBuilder sql = new StringBuilder(JOIN_SQL + "WHERE p.Status = 1"
                + " AND NOT (p.DropStartTime IS NOT NULL AND (p.DropQuantity IS NULL OR p.DropQuantity > 0))");
        List<Object> params = new ArrayList<>();

        // Thêm điều kiện lọc nếu tham số không rỗng
        if (keyword != null && !keyword.trim().isEmpty()) {
            sql.append(" AND p.ProductName LIKE ?");
            params.add("%" + keyword.trim() + "%");
        }
        if (brandId != null) {
            sql.append(" AND p.BrandId = ?");
            params.add(brandId);
        }
        if (categoryId != null) {
            sql.append(" AND p.CategoryId = ?");
            params.add(categoryId);
        }
        if (minPrice != null) {
            sql.append(" AND p.Price >= ?");
            params.add(minPrice);
        }
        if (maxPrice != null) {
            sql.append(" AND p.Price <= ?");
            params.add(maxPrice);
        }
        // Sắp xếp mới nhất lên đầu
        sql.append(" ORDER BY p.ProductId DESC");

        try {
            xSql = sql.toString();
            ps = con.prepareStatement(xSql);
            // Gán tham số theo đúng thứ tự đã thêm vào danh sách params
            for (int i = 0; i < params.size(); i++) {
                ps.setObject(i + 1, params.get(i));
            }
            rs = ps.executeQuery();
            while (rs.next()) {
                list.add(extractProduct());
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    // Overload không lọc giá, giữ tương thích với code cũ
    public List<Product> searchProducts(String keyword, Integer brandId, Integer categoryId) {
        return searchProducts(keyword, brandId, categoryId, null, null);
    }

    // Lấy tất cả sản phẩm (kể cả đang ẩn) để hiển thị trong trang quản lý admin
    public List<Product> getAllProductsForAdmin() {
        List<Product> list = new ArrayList<>();
        try {
            // Không lọc Status, lấy toàn bộ để admin xem và quản lý
            xSql = JOIN_SQL + "ORDER BY p.ProductId DESC";
            ps = con.prepareStatement(xSql);
            rs = ps.executeQuery();
            while (rs.next()) {
                list.add(extractProduct());
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    // Lấy thông tin chi tiết một sản phẩm theo ID, dùng cho trang detail và form edit
    public Product getProductById(int productId) {
        Product p = null;
        try {
            xSql = JOIN_SQL + "WHERE p.ProductId = ?";
            ps = con.prepareStatement(xSql);
            ps.setInt(1, productId);
            rs = ps.executeQuery();
            if (rs.next()) {
                p = extractProduct();
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return p;
    }

    // Đếm sản phẩm đang active, dùng hiển thị thống kê trên Dashboard admin
    public int countActiveProducts() {
        int count = 0;
        try {
            xSql = "SELECT COUNT(*) AS Total FROM Products WHERE Status = 1";
            ps = con.prepareStatement(xSql);
            rs = ps.executeQuery();
            if (rs.next()) {
                count = rs.getInt("Total");
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return count;
    }

    // Thêm sản phẩm mới, mặc định Status = 1 (active); hỗ trợ Flash Drop
    public boolean insertProduct(Product product) {
        boolean result = false;
        try {
            // Status hardcode = 1, sản phẩm mới luôn được kích hoạt ngay
            xSql = "INSERT INTO Products (ProductName, Description, Price, Stock, ImageUrl, BrandId, CategoryId, Status, DropStartTime, DropQuantity) "
                    + "VALUES (?, ?, ?, ?, ?, ?, ?, 1, ?, ?)";
            ps = con.prepareStatement(xSql);
            ps.setString(1, product.getProductName());
            ps.setString(2, product.getDescription());
            ps.setDouble(3, product.getPrice());
            ps.setInt(4, product.getStock());
            ps.setString(5, product.getImageUrl());
            ps.setInt(6, product.getBrandId());
            ps.setInt(7, product.getCategoryId());
            // Flash Drop: nếu null thì set NULL trong DB
            if (product.getDropStartTime() != null) {
                ps.setTimestamp(8, new Timestamp(product.getDropStartTime().getTime()));
            } else {
                ps.setNull(8, java.sql.Types.TIMESTAMP);
            }
            if (product.getDropQuantity() != null) {
                ps.setInt(9, product.getDropQuantity());
            } else {
                ps.setNull(9, java.sql.Types.INTEGER);
            }
            result = ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return result;
    }

    // Cập nhật thông tin sản phẩm (bao gồm cả thông tin Flash Drop)
    public boolean updateProduct(Product product) {
        boolean result = false;
        try {
            // Không cập nhật Status trong method này; dùng updateStatus() riêng để tránh nhầm lẫn
            xSql = "UPDATE Products SET ProductName = ?, Description = ?, Price = ?, Stock = ?, "
                    + "ImageUrl = ?, BrandId = ?, CategoryId = ?, DropStartTime = ?, DropQuantity = ? WHERE ProductId = ?";
            ps = con.prepareStatement(xSql);
            ps.setString(1, product.getProductName());
            ps.setString(2, product.getDescription());
            ps.setDouble(3, product.getPrice());
            ps.setInt(4, product.getStock());
            ps.setString(5, product.getImageUrl());
            ps.setInt(6, product.getBrandId());
            ps.setInt(7, product.getCategoryId());
            if (product.getDropStartTime() != null) {
                ps.setTimestamp(8, new Timestamp(product.getDropStartTime().getTime()));
            } else {
                ps.setNull(8, java.sql.Types.TIMESTAMP);
            }
            if (product.getDropQuantity() != null) {
                ps.setInt(9, product.getDropQuantity());
            } else {
                ps.setNull(9, java.sql.Types.INTEGER);
            }
            ps.setInt(10, product.getProductId());
            result = ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return result;
    }

    // Ẩn hoặc hiện sản phẩm, dùng thay cho xóa thật để giữ dữ liệu lịch sử đơn hàng
    public boolean updateStatus(int productId, boolean status) {
        boolean result = false;
        try {
            xSql = "UPDATE Products SET Status = ? WHERE ProductId = ?";
            ps = con.prepareStatement(xSql);
            ps.setBoolean(1, status);
            ps.setInt(2, productId);
            result = ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return result;
    }

    // Trừ tồn kho sau khi đặt hàng; điều kiện Stock >= quantity để tránh tồn kho âm
    public boolean decreaseStock(int productId, int quantity) {
        boolean result = false;
        try {
            // Điều kiện AND Stock >= ? đảm bảo không cho trừ nếu hàng không đủ
            xSql = "UPDATE Products SET Stock = Stock - ? WHERE ProductId = ? AND Stock >= ?";
            ps = con.prepareStatement(xSql);
            ps.setInt(1, quantity);
            ps.setInt(2, productId);
            ps.setInt(3, quantity);
            result = ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return result;
    }

    // Trừ 1 suất Flash Drop theo cơ chế nguyên tử: chỉ thành công khi đã tới giờ và còn suất
    // Dùng 1 câu UPDATE để SQL Server tự đảm bảo tính thread-safe, tránh race condition
    public boolean decreaseDropQuantity(int productId) {
        boolean result = false;
        try {
            // GETDATE() so sánh thời gian hiện tại với DropStartTime để chắc chắn đã mở bán
            xSql = "UPDATE Products SET DropQuantity = DropQuantity - 1 "
                    + "WHERE ProductId = ? AND DropQuantity > 0 "
                    + "AND DropStartTime IS NOT NULL AND DropStartTime <= GETDATE()";
            ps = con.prepareStatement(xSql);
            ps.setInt(1, productId);
            result = ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return result;
    }

    // Lấy danh sách sản phẩm Flash Drop đang mở bán hoặc sắp mở, dùng cho banner trang chủ
    public List<Product> getActiveFlashDrops() {
        List<Product> list = new ArrayList<>();
        try {
            // Lọc sản phẩm có DropStartTime và còn suất (DropQuantity > 0 hoặc null = không giới hạn)
            xSql = JOIN_SQL + "WHERE p.Status = 1 AND p.DropStartTime IS NOT NULL "
                    + "AND (p.DropQuantity IS NULL OR p.DropQuantity > 0) "
                    + "ORDER BY p.DropStartTime ASC";
            ps = con.prepareStatement(xSql);
            rs = ps.executeQuery();
            while (rs.next()) {
                list.add(extractProduct());
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    // Cập nhật lịch và số suất Flash Drop riêng lẻ, không ảnh hưởng các field khác
    public boolean setFlashDrop(int productId, java.util.Date dropStartTime, Integer dropQuantity) {
        boolean result = false;
        try {
            xSql = "UPDATE Products SET DropStartTime = ?, DropQuantity = ? WHERE ProductId = ?";
            ps = con.prepareStatement(xSql);
            // Truyền null để xóa Flash Drop khỏi sản phẩm
            if (dropStartTime != null) {
                ps.setTimestamp(1, new Timestamp(dropStartTime.getTime()));
            } else {
                ps.setNull(1, java.sql.Types.TIMESTAMP);
            }
            if (dropQuantity != null) {
                ps.setInt(2, dropQuantity);
            } else {
                ps.setNull(2, java.sql.Types.INTEGER);
            }
            ps.setInt(3, productId);
            result = ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return result;
    }
}
