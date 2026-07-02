package dao;

import java.sql.SQLException;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import model.Brand;
import model.MyDAO;

public class BrandDAO extends MyDAO {

    // Map ResultSet sang đối tượng Brand
    private Brand extractBrand() throws SQLException {
        Brand b = new Brand();
        b.setBrandId(rs.getInt("BrandId"));
        b.setBrandName(rs.getString("BrandName"));
        b.setDescription(rs.getString("Description"));
        b.setLogoUrl(rs.getString("LogoUrl"));
        b.setStatus(rs.getBoolean("Status"));
        return b;
    }

    // Lấy tất cả hãng (kể cả đang ẩn) để admin quản lý
    public List<Brand> getAllBrands() {
        List<Brand> list = new ArrayList<>();
        try {
            xSql = "SELECT * FROM Brands ORDER BY BrandName";
            ps = con.prepareStatement(xSql);
            rs = ps.executeQuery();
            while (rs.next()) {
                list.add(extractBrand());
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    // Lấy hãng đang active để hiển thị bộ lọc trên trang người dùng
    public List<Brand> getActiveBrands() {
        List<Brand> list = new ArrayList<>();
        try {
            xSql = "SELECT * FROM Brands WHERE Status = 1 ORDER BY BrandName";
            ps = con.prepareStatement(xSql);
            rs = ps.executeQuery();
            while (rs.next()) {
                list.add(extractBrand());
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    // Lấy thông tin một hãng theo ID
    public Brand getBrandById(int brandId) {
        Brand b = null;
        try {
            xSql = "SELECT * FROM Brands WHERE BrandId = ?";
            ps = con.prepareStatement(xSql);
            ps.setInt(1, brandId);
            rs = ps.executeQuery();
            if (rs.next()) {
                b = extractBrand();
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return b;
    }

    // Thêm hãng mới, mặc định Status = 1 (active)
    public boolean insertBrand(Brand brand) {
        boolean result = false;
        try {
            xSql = "INSERT INTO Brands (BrandName, Description, LogoUrl, Status) VALUES (?, ?, ?, 1)";
            ps = con.prepareStatement(xSql);
            ps.setString(1, brand.getBrandName());
            ps.setString(2, brand.getDescription());
            ps.setString(3, brand.getLogoUrl());
            result = ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return result;
    }

    // Cập nhật thông tin hãng (tên, mô tả, logo)
    public boolean updateBrand(Brand brand) {
        boolean result = false;
        try {
            xSql = "UPDATE Brands SET BrandName = ?, Description = ?, LogoUrl = ? WHERE BrandId = ?";
            ps = con.prepareStatement(xSql);
            ps.setString(1, brand.getBrandName());
            ps.setString(2, brand.getDescription());
            ps.setString(3, brand.getLogoUrl());
            ps.setInt(4, brand.getBrandId());
            result = ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return result;
    }

    // Đếm số sản phẩm active theo từng hãng, dùng hiển thị số lượng trong sidebar bộ lọc
    public Map<Integer, Integer> getProductCountByBrand() {
        Map<Integer, Integer> map = new HashMap<>();
        try {
            xSql = "SELECT BrandId, COUNT(*) AS Total FROM Products WHERE Status = 1 GROUP BY BrandId";
            ps = con.prepareStatement(xSql);
            rs = ps.executeQuery();
            while (rs.next()) {
                map.put(rs.getInt("BrandId"), rs.getInt("Total"));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return map;
    }

    // Ẩn/hiện hãng (soft delete, không xóa thật để tránh vi phạm ràng buộc với Products)
    public boolean updateStatus(int brandId, boolean status) {
        boolean result = false;
        try {
            xSql = "UPDATE Brands SET Status = ? WHERE BrandId = ?";
            ps = con.prepareStatement(xSql);
            ps.setBoolean(1, status);
            ps.setInt(2, brandId);
            result = ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return result;
    }
}
