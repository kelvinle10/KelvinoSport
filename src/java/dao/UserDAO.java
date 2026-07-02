package dao;

import java.sql.SQLException;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;
import model.MyDAO;
import model.User;

public class UserDAO extends MyDAO {

    // Map kết quả ResultSet sang đối tượng User
    private User extractUser() throws SQLException {
        User u = new User();
        u.setUserId(rs.getInt("UserId"));
        u.setFullName(rs.getString("FullName"));
        u.setEmail(rs.getString("Email"));
        u.setPassword(rs.getString("Password"));
        u.setPhone(rs.getString("Phone"));
        u.setAddress(rs.getString("Address"));
        u.setGoogleId(rs.getString("GoogleId"));
        u.setRoleId(rs.getInt("RoleId"));
        u.setStatus(rs.getBoolean("Status"));
        Timestamp ts = rs.getTimestamp("CreatedDate");
        if (ts != null) {
            u.setCreatedDate(new java.util.Date(ts.getTime()));
        }
        return u;
    }

    // Kiểm tra đăng nhập bằng email + mật khẩu đã hash; chỉ trả về user đang active
    public User checkLogin(String email, String password) {
        User u = null;
        try {
            xSql = "SELECT * FROM Users WHERE Email = ? AND Password = ? AND Status = 1";
            ps = con.prepareStatement(xSql);
            ps.setString(1, email);
            ps.setString(2, password);
            rs = ps.executeQuery();
            if (rs.next()) {
                u = extractUser();
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return u;
    }

    // Tìm user theo GoogleId, dùng cho luồng đăng nhập Google OAuth
    public User getUserByGoogleId(String googleId) {
        User u = null;
        try {
            xSql = "SELECT * FROM Users WHERE GoogleId = ? AND Status = 1";
            ps = con.prepareStatement(xSql);
            ps.setString(1, googleId);
            rs = ps.executeQuery();
            if (rs.next()) {
                u = extractUser();
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return u;
    }

    // Tìm user theo email (dùng để kiểm tra trùng và lấy thông tin)
    public User getUserByEmail(String email) {
        User u = null;
        try {
            xSql = "SELECT * FROM Users WHERE Email = ?";
            ps = con.prepareStatement(xSql);
            ps.setString(1, email);
            rs = ps.executeQuery();
            if (rs.next()) {
                u = extractUser();
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return u;
    }

    // Lấy thông tin user theo ID, dùng để refresh session sau khi cập nhật
    public User getUserById(int userId) {
        User u = null;
        try {
            xSql = "SELECT * FROM Users WHERE UserId = ?";
            ps = con.prepareStatement(xSql);
            ps.setInt(1, userId);
            rs = ps.executeQuery();
            if (rs.next()) {
                u = extractUser();
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return u;
    }

    // Lấy danh sách tất cả khách hàng (RoleId = 2) để admin quản lý
    public List<User> getAllCustomers() {
        List<User> list = new ArrayList<>();
        try {
            xSql = "SELECT * FROM Users WHERE RoleId = 2 ORDER BY CreatedDate DESC";
            ps = con.prepareStatement(xSql);
            rs = ps.executeQuery();
            while (rs.next()) {
                list.add(extractUser());
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    // Đếm tổng số khách hàng, dùng hiển thị thống kê trên Dashboard admin
    public int countCustomers() {
        int count = 0;
        try {
            xSql = "SELECT COUNT(*) AS Total FROM Users WHERE RoleId = 2";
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

    // Kiểm tra email đã tồn tại trong hệ thống chưa (dùng khi đăng ký)
    public boolean checkEmailExists(String email) {
        return getUserByEmail(email) != null;
    }

    // Đăng ký tài khoản thường, mặc định RoleId = 2 (Customer) và Status = 1 (active)
    public boolean registerUser(User user) {
        boolean result = false;
        try {
            xSql = "INSERT INTO Users (FullName, Email, Password, Phone, Address, RoleId, Status) "
                    + "VALUES (?, ?, ?, ?, ?, 2, 1)";
            ps = con.prepareStatement(xSql);
            ps.setString(1, user.getFullName());
            ps.setString(2, user.getEmail());
            ps.setString(3, user.getPassword());
            ps.setString(4, user.getPhone());
            ps.setString(5, user.getAddress());
            result = ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return result;
    }

    // Tạo tài khoản mới cho user đăng nhập Google lần đầu (không có password)
    public boolean registerGoogleUser(User user) {
        boolean result = false;
        try {
            xSql = "INSERT INTO Users (FullName, Email, GoogleId, RoleId, Status) "
                    + "VALUES (?, ?, ?, 2, 1)";
            ps = con.prepareStatement(xSql);
            ps.setString(1, user.getFullName());
            ps.setString(2, user.getEmail());
            ps.setString(3, user.getGoogleId());
            result = ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return result;
    }

    // Cập nhật mật khẩu mới (đã được hash) vào DB
    public boolean updatePassword(int userId, String newPassword) {
        boolean result = false;
        try {
            xSql = "UPDATE Users SET Password = ? WHERE UserId = ?";
            ps = con.prepareStatement(xSql);
            ps.setString(1, newPassword);
            ps.setInt(2, userId);
            result = ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return result;
    }

    // Cập nhật thông tin cá nhân (họ tên, điện thoại, địa chỉ)
    public boolean updateProfile(User user) {
        boolean result = false;
        try {
            xSql = "UPDATE Users SET FullName = ?, Phone = ?, Address = ? WHERE UserId = ?";
            ps = con.prepareStatement(xSql);
            ps.setString(1, user.getFullName());
            ps.setString(2, user.getPhone());
            ps.setString(3, user.getAddress());
            ps.setInt(4, user.getUserId());
            result = ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return result;
    }

    // Admin khóa hoặc mở khóa tài khoản user (không xóa thật)
    public boolean updateStatus(int userId, boolean status) {
        boolean result = false;
        try {
            xSql = "UPDATE Users SET Status = ? WHERE UserId = ?";
            ps = con.prepareStatement(xSql);
            ps.setBoolean(1, status);
            ps.setInt(2, userId);
            result = ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return result;
    }
}
