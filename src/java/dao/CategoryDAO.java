package dao;

import java.sql.SQLException;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import model.Category;
import model.MyDAO;

public class CategoryDAO extends MyDAO {

    // Map ResultSet sang đối tượng Category
    private Category extractCategory() throws SQLException {
        Category c = new Category();
        c.setCategoryId(rs.getInt("CategoryId"));
        c.setCategoryName(rs.getString("CategoryName"));
        c.setDescription(rs.getString("Description"));
        c.setStatus(rs.getBoolean("Status"));
        return c;
    }

    // Lấy tất cả danh mục (kể cả đang ẩn) để admin quản lý
    public List<Category> getAllCategories() {
        List<Category> list = new ArrayList<>();
        try {
            xSql = "SELECT * FROM Categories ORDER BY CategoryName";
            ps = con.prepareStatement(xSql);
            rs = ps.executeQuery();
            while (rs.next()) {
                list.add(extractCategory());
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    // Lấy danh mục đang active để hiển thị bộ lọc trên trang người dùng
    public List<Category> getActiveCategories() {
        List<Category> list = new ArrayList<>();
        try {
            xSql = "SELECT * FROM Categories WHERE Status = 1 ORDER BY CategoryName";
            ps = con.prepareStatement(xSql);
            rs = ps.executeQuery();
            while (rs.next()) {
                list.add(extractCategory());
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    // Lấy thông tin một danh mục theo ID
    public Category getCategoryById(int categoryId) {
        Category c = null;
        try {
            xSql = "SELECT * FROM Categories WHERE CategoryId = ?";
            ps = con.prepareStatement(xSql);
            ps.setInt(1, categoryId);
            rs = ps.executeQuery();
            if (rs.next()) {
                c = extractCategory();
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return c;
    }

    // Thêm danh mục mới, mặc định Status = 1 (active)
    public boolean insertCategory(Category category) {
        boolean result = false;
        try {
            xSql = "INSERT INTO Categories (CategoryName, Description, Status) VALUES (?, ?, 1)";
            ps = con.prepareStatement(xSql);
            ps.setString(1, category.getCategoryName());
            ps.setString(2, category.getDescription());
            result = ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return result;
    }

    // Cập nhật tên và mô tả danh mục
    public boolean updateCategory(Category category) {
        boolean result = false;
        try {
            xSql = "UPDATE Categories SET CategoryName = ?, Description = ? WHERE CategoryId = ?";
            ps = con.prepareStatement(xSql);
            ps.setString(1, category.getCategoryName());
            ps.setString(2, category.getDescription());
            ps.setInt(3, category.getCategoryId());
            result = ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return result;
    }

    // Đếm số sản phẩm active theo từng danh mục, dùng hiển thị số lượng trong sidebar bộ lọc
    public Map<Integer, Integer> getProductCountByCategory() {
        Map<Integer, Integer> map = new HashMap<>();
        try {
            xSql = "SELECT CategoryId, COUNT(*) AS Total FROM Products WHERE Status = 1 GROUP BY CategoryId";
            ps = con.prepareStatement(xSql);
            rs = ps.executeQuery();
            while (rs.next()) {
                map.put(rs.getInt("CategoryId"), rs.getInt("Total"));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return map;
    }

    // Ẩn/hiện danh mục (soft delete, không xóa thật để giữ liên kết với Products)
    public boolean updateStatus(int categoryId, boolean status) {
        boolean result = false;
        try {
            xSql = "UPDATE Categories SET Status = ? WHERE CategoryId = ?";
            ps = con.prepareStatement(xSql);
            ps.setBoolean(1, status);
            ps.setInt(2, categoryId);
            result = ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return result;
    }
}
