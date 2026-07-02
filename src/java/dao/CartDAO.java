package dao;

import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;
import model.CartItem;
import model.MyDAO;

public class CartDAO extends MyDAO {

    // Lấy CartId của user; nếu chưa có thì tạo mới và trả về CartId vừa tạo
    public int getOrCreateCartId(int userId) {
        int cartId = -1;
        try {
            xSql = "SELECT CartId FROM Carts WHERE UserId = ?";
            ps = con.prepareStatement(xSql);
            ps.setInt(1, userId);
            rs = ps.executeQuery();
            if (rs.next()) {
                cartId = rs.getInt("CartId");
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }

        // Chưa có cart → tạo mới
        if (cartId == -1) {
            try {
                xSql = "INSERT INTO Carts (UserId) VALUES (?)";
                ps = con.prepareStatement(xSql, Statement.RETURN_GENERATED_KEYS);
                ps.setInt(1, userId);
                ps.executeUpdate();
                rs = ps.getGeneratedKeys();
                if (rs.next()) {
                    cartId = rs.getInt(1);
                }
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
        return cartId;
    }

    // Lấy danh sách item trong giỏ kèm tên, giá, ảnh sản phẩm để hiển thị trang cart
    public List<CartItem> getCartItems(int cartId) {
        List<CartItem> list = new ArrayList<>();
        try {
            xSql = "SELECT ci.*, p.ProductName, p.Price, p.ImageUrl FROM CartItems ci "
                    + "JOIN Products p ON ci.ProductId = p.ProductId WHERE ci.CartId = ?";
            ps = con.prepareStatement(xSql);
            ps.setInt(1, cartId);
            rs = ps.executeQuery();
            while (rs.next()) {
                CartItem item = new CartItem();
                item.setCartItemId(rs.getInt("CartItemId"));
                item.setCartId(rs.getInt("CartId"));
                item.setProductId(rs.getInt("ProductId"));
                item.setQuantity(rs.getInt("Quantity"));
                item.setProductName(rs.getString("ProductName"));
                item.setPrice(rs.getDouble("Price"));
                item.setImageUrl(rs.getString("ImageUrl"));
                list.add(item);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    // Thêm sản phẩm vào giỏ; nếu sản phẩm đã có thì cộng thêm số lượng thay vì tạo dòng mới
    public boolean addToCart(int cartId, int productId, int quantity) {
        boolean result = false;
        int existingCartItemId = -1;
        int existingQuantity   = 0;

        // Kiểm tra sản phẩm đã tồn tại trong giỏ chưa
        try {
            xSql = "SELECT CartItemId, Quantity FROM CartItems WHERE CartId = ? AND ProductId = ?";
            ps = con.prepareStatement(xSql);
            ps.setInt(1, cartId);
            ps.setInt(2, productId);
            rs = ps.executeQuery();
            if (rs.next()) {
                existingCartItemId = rs.getInt("CartItemId");
                existingQuantity   = rs.getInt("Quantity");
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }

        try {
            if (existingCartItemId != -1) {
                // Đã có → cộng thêm số lượng truyền vào
                xSql = "UPDATE CartItems SET Quantity = ? WHERE CartItemId = ?";
                ps = con.prepareStatement(xSql);
                ps.setInt(1, existingQuantity + quantity);
                ps.setInt(2, existingCartItemId);
            } else {
                // Chưa có → thêm mới
                xSql = "INSERT INTO CartItems (CartId, ProductId, Quantity) VALUES (?, ?, ?)";
                ps = con.prepareStatement(xSql);
                ps.setInt(1, cartId);
                ps.setInt(2, productId);
                ps.setInt(3, quantity);
            }
            result = ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return result;
    }

    // Cập nhật số lượng của một item trong giỏ
    public boolean updateQuantity(int cartItemId, int quantity) {
        boolean result = false;
        try {
            xSql = "UPDATE CartItems SET Quantity = ? WHERE CartItemId = ?";
            ps = con.prepareStatement(xSql);
            ps.setInt(1, quantity);
            ps.setInt(2, cartItemId);
            result = ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return result;
    }

    // Xóa một sản phẩm khỏi giỏ hàng
    public boolean removeCartItem(int cartItemId) {
        boolean result = false;
        try {
            xSql = "DELETE FROM CartItems WHERE CartItemId = ?";
            ps = con.prepareStatement(xSql);
            ps.setInt(1, cartItemId);
            result = ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return result;
    }

    // Xóa toàn bộ item trong giỏ sau khi đặt hàng thành công
    public boolean clearCart(int cartId) {
        boolean result = false;
        try {
            xSql = "DELETE FROM CartItems WHERE CartId = ?";
            ps = con.prepareStatement(xSql);
            ps.setInt(1, cartId);
            result = ps.executeUpdate() >= 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return result;
    }
}
