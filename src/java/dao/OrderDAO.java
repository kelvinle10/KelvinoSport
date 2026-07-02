package dao;

import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;
import model.MyDAO;
import model.Order;
import model.OrderDetail;

public class OrderDAO extends MyDAO {

    // Map ResultSet sang đối tượng Order
    private Order extractOrder() throws SQLException {
        Order o = new Order();
        o.setOrderId(rs.getInt("OrderId"));
        o.setUserId(rs.getInt("UserId"));
        Timestamp ts = rs.getTimestamp("OrderDate");
        if (ts != null) {
            o.setOrderDate(new java.util.Date(ts.getTime()));
        }
        o.setTotalAmount(rs.getDouble("TotalAmount"));
        o.setStatus(rs.getString("Status"));
        o.setShippingAddress(rs.getString("ShippingAddress"));
        o.setPaymentMethod(rs.getString("PaymentMethod"));
        return o;
    }

    // Tạo đơn hàng mới và trả về OrderId vừa được DB sinh ra (-1 nếu thất bại)
    public int createOrder(Order order) {
        int orderId = -1;
        try {
            xSql = "INSERT INTO Orders (UserId, TotalAmount, Status, ShippingAddress, PaymentMethod) "
                    + "VALUES (?, ?, ?, ?, ?)";
            ps = con.prepareStatement(xSql, Statement.RETURN_GENERATED_KEYS);
            ps.setInt(1, order.getUserId());
            ps.setDouble(2, order.getTotalAmount());
            ps.setString(3, order.getStatus());
            ps.setString(4, order.getShippingAddress());
            ps.setString(5, order.getPaymentMethod());
            int affected = ps.executeUpdate();
            if (affected > 0) {
                rs = ps.getGeneratedKeys();
                if (rs.next()) {
                    orderId = rs.getInt(1);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return orderId;
    }

    // Lưu chi tiết từng sản phẩm trong đơn hàng vào bảng OrderDetails
    public boolean insertOrderDetail(OrderDetail detail) {
        boolean result = false;
        try {
            xSql = "INSERT INTO OrderDetails (OrderId, ProductId, Quantity, UnitPrice) VALUES (?, ?, ?, ?)";
            ps = con.prepareStatement(xSql);
            ps.setInt(1, detail.getOrderId());
            ps.setInt(2, detail.getProductId());
            ps.setInt(3, detail.getQuantity());
            ps.setDouble(4, detail.getUnitPrice());
            result = ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return result;
    }

    // Lấy lịch sử đơn hàng của một user, sắp xếp mới nhất trước
    public List<Order> getOrdersByUserId(int userId) {
        List<Order> list = new ArrayList<>();
        try {
            xSql = "SELECT * FROM Orders WHERE UserId = ? ORDER BY OrderDate DESC";
            ps = con.prepareStatement(xSql);
            ps.setInt(1, userId);
            rs = ps.executeQuery();
            while (rs.next()) {
                list.add(extractOrder());
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    // Lấy tất cả đơn hàng để admin quản lý
    public List<Order> getAllOrders() {
        List<Order> list = new ArrayList<>();
        try {
            xSql = "SELECT * FROM Orders ORDER BY OrderDate DESC";
            ps = con.prepareStatement(xSql);
            rs = ps.executeQuery();
            while (rs.next()) {
                list.add(extractOrder());
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    // Lấy thông tin một đơn hàng theo ID
    public Order getOrderById(int orderId) {
        Order o = null;
        try {
            xSql = "SELECT * FROM Orders WHERE OrderId = ?";
            ps = con.prepareStatement(xSql);
            ps.setInt(1, orderId);
            rs = ps.executeQuery();
            if (rs.next()) {
                o = extractOrder();
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return o;
    }

    // Lấy chi tiết sản phẩm trong đơn, JOIN để lấy tên sản phẩm hiển thị
    public List<OrderDetail> getOrderDetails(int orderId) {
        List<OrderDetail> list = new ArrayList<>();
        try {
            xSql = "SELECT od.*, p.ProductName FROM OrderDetails od "
                    + "JOIN Products p ON od.ProductId = p.ProductId WHERE od.OrderId = ?";
            ps = con.prepareStatement(xSql);
            ps.setInt(1, orderId);
            rs = ps.executeQuery();
            while (rs.next()) {
                OrderDetail d = new OrderDetail();
                d.setOrderDetailId(rs.getInt("OrderDetailId"));
                d.setOrderId(rs.getInt("OrderId"));
                d.setProductId(rs.getInt("ProductId"));
                d.setQuantity(rs.getInt("Quantity"));
                d.setUnitPrice(rs.getDouble("UnitPrice"));
                d.setProductName(rs.getString("ProductName"));
                list.add(d);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    // Admin cập nhật trạng thái đơn: Pending → Confirmed → Shipping → Completed / Cancelled
    public boolean updateOrderStatus(int orderId, String status) {
        boolean result = false;
        try {
            xSql = "UPDATE Orders SET Status = ? WHERE OrderId = ?";
            ps = con.prepareStatement(xSql);
            ps.setString(1, status);
            ps.setInt(2, orderId);
            result = ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return result;
    }

    // Kiểm tra user đã mua và nhận hàng (Status = Completed) để cho phép viết review
    public boolean hasPurchasedProduct(int userId, int productId) {
        boolean result = false;
        try {
            xSql = "SELECT COUNT(*) AS Total FROM Orders o "
                 + "JOIN OrderDetails od ON o.OrderId = od.OrderId "
                 + "WHERE o.UserId = ? AND od.ProductId = ? AND o.Status = 'Completed'";
            ps = con.prepareStatement(xSql);
            ps.setInt(1, userId);
            ps.setInt(2, productId);
            rs = ps.executeQuery();
            if (rs.next()) {
                result = rs.getInt("Total") > 0;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return result;
    }

    // Lấy toàn bộ đơn hàng kèm thông tin khách hàng, dùng cho trang quản lý đơn của admin
    public List<Object[]> getAllOrdersWithUser() {
        List<Object[]> list = new ArrayList<>();
        try {
            xSql = "SELECT o.*, u.FullName, u.Email, u.Phone FROM Orders o "
                 + "JOIN Users u ON o.UserId = u.UserId "
                 + "ORDER BY o.OrderDate DESC";
            ps = con.prepareStatement(xSql);
            rs = ps.executeQuery();
            while (rs.next()) {
                Order o = extractOrder();
                String fullName = rs.getString("FullName");
                String email    = rs.getString("Email");
                String phone    = rs.getString("Phone");
                list.add(new Object[]{o, fullName, email, phone});
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    // Tổng tiền đã chi của user (chỉ đơn Completed), dùng để xác định hạng thành viên
    public double getTotalSpentByUser(int userId) {
        double total = 0;
        try {
            xSql = "SELECT COALESCE(SUM(TotalAmount), 0) AS Total FROM Orders "
                 + "WHERE UserId = ? AND Status = 'Completed'";
            ps = con.prepareStatement(xSql);
            ps.setInt(1, userId);
            rs = ps.executeQuery();
            if (rs.next()) total = rs.getDouble("Total");
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return total;
    }

    // Tổng doanh thu toàn hệ thống (không tính đơn Cancelled), dùng cho Dashboard admin
    public double getTotalRevenue() {
        double total = 0;
        try {
            xSql = "SELECT SUM(TotalAmount) AS Total FROM Orders WHERE Status != 'Cancelled'";
            ps = con.prepareStatement(xSql);
            rs = ps.executeQuery();
            if (rs.next()) {
                total = rs.getDouble("Total");
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return total;
    }

    // Đếm tổng số đơn hàng hợp lệ (không tính Cancelled), dùng cho Dashboard admin
    public int getTotalOrderCount() {
        int count = 0;
        try {
            xSql = "SELECT COUNT(*) AS Total FROM Orders WHERE Status != 'Cancelled'";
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

    // Doanh thu từng tháng trong năm, dùng để vẽ biểu đồ doanh thu trên Dashboard admin
    public List<Object[]> getMonthlyRevenue(int year) {
        List<Object[]> list = new ArrayList<>();
        try {
            xSql = "SELECT MONTH(OrderDate) AS Month, SUM(TotalAmount) AS Total FROM Orders "
                    + "WHERE YEAR(OrderDate) = ? AND Status != 'Cancelled' "
                    + "GROUP BY MONTH(OrderDate) ORDER BY MONTH(OrderDate)";
            ps = con.prepareStatement(xSql);
            ps.setInt(1, year);
            rs = ps.executeQuery();
            while (rs.next()) {
                list.add(new Object[]{rs.getInt("Month"), rs.getDouble("Total")});
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }
}
