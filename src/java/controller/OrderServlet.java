package controller;

import dao.CartDAO;
import dao.OrderDAO;
import dao.ProductDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.List;
import model.CartItem;
import model.Order;
import model.OrderDetail;
import model.User;

@WebServlet(name = "OrderServlet", urlPatterns = {"/OrderServlet"})
public class OrderServlet extends HttpServlet {

    // Xử lý đặt hàng: validate, tính phí, tạo đơn và xóa giỏ
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // Chỉ user đã đăng nhập mới được đặt hàng
        User user = (User) request.getSession().getAttribute("user");
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/view/login.jsp");
            return;
        }

        String shippingAddress = request.getParameter("shippingAddress");
        String paymentMethod   = request.getParameter("paymentMethod");

        // Bắt buộc nhập địa chỉ giao hàng
        if (shippingAddress == null || shippingAddress.trim().isEmpty()) {
            request.setAttribute("error", "Vui lòng nhập địa chỉ giao hàng!");
            request.getRequestDispatcher("/view/checkout.jsp").forward(request, response);
            return;
        }

        // Lấy danh sách sản phẩm trong giỏ của user
        CartDAO cartDao = new CartDAO();
        int cartId = cartDao.getOrCreateCartId(user.getUserId());
        List<CartItem> cartItems = cartDao.getCartItems(cartId);

        // Giỏ hàng rỗng → về trang giỏ
        if (cartItems.isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/view/cart.jsp");
            return;
        }

        // Tính tổng tiền từ các item trong giỏ
        double totalAmount = 0;
        for (CartItem ci : cartItems) {
            totalAmount += ci.getSubTotal();
        }

        // Áp dụng ưu đãi hạng thành viên: freeship (Bạc+) và giảm giá 5% (Kim Cương)
        OrderDAO orderDao = new OrderDAO();
        double totalSpent = orderDao.getTotalSpentByUser(user.getUserId());
        boolean freeShipByRank = totalSpent >= 500000;   // Hạng Bạc trở lên được freeship
        double discountPct = totalSpent >= 5000000 ? 5 : 0; // Hạng Kim Cương giảm 5%

        double discountAmt = totalAmount * discountPct / 100;
        totalAmount -= discountAmt;

        // Cộng phí vận chuyển nếu không đủ điều kiện freeship
        final double FREE_SHIP_THRESHOLD = 990000;
        final double SHIP_FEE = 30000;
        if (!freeShipByRank && totalAmount < FREE_SHIP_THRESHOLD) {
            totalAmount += SHIP_FEE;
        }

        // Tạo đối tượng Order để lưu vào DB
        Order order = new Order();
        order.setUserId(user.getUserId());
        order.setTotalAmount(totalAmount);
        order.setStatus("Pending");
        order.setShippingAddress(shippingAddress);
        order.setPaymentMethod(paymentMethod != null ? paymentMethod : "COD");

        int orderId = orderDao.createOrder(order);

        if (orderId != -1) {
            ProductDAO productDao = new ProductDAO();
            // Lưu chi tiết đơn hàng và trừ tồn kho từng sản phẩm
            for (CartItem ci : cartItems) {
                OrderDetail detail = new OrderDetail();
                detail.setOrderId(orderId);
                detail.setProductId(ci.getProductId());
                detail.setQuantity(ci.getQuantity());
                detail.setUnitPrice(ci.getPrice());
                orderDao.insertOrderDetail(detail);
                productDao.decreaseStock(ci.getProductId(), ci.getQuantity());
            }
            // Xóa giỏ hàng sau khi đặt hàng thành công
            cartDao.clearCart(cartId);
            response.sendRedirect(request.getContextPath() + "/view/ordersuccess.jsp?orderId=" + orderId);
        } else {
            request.setAttribute("error", "Đặt hàng thất bại, vui lòng thử lại!");
            request.getRequestDispatcher("/view/checkout.jsp").forward(request, response);
        }
    }
}
