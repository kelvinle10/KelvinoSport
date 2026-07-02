package controller;

import dao.OrderDAO;
import dao.ProductDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.net.URLEncoder;
import model.Order;
import model.OrderDetail;
import model.Product;
import model.User;

/**
 * Xử lý "Mua ngay" cho sản phẩm Flash Drop (mở bán giới hạn số lượng tại 1 thời
 * điểm cụ thể). Khác với CartServlet/OrderServlet thông thường (qua giỏ hàng),
 * servlet này mua thẳng 1 sản phẩm với số lượng = 1 và PHẢI đảm bảo an toàn khi
 * nhiều người cùng bấm mua trong cùng một thời điểm (race condition).
 *
 * Cách chống tranh mua (oversell): không đọc số lượng còn lại rồi mới trừ
 * (read-then-write — sẽ bị lỗi khi nhiều luồng đọc cùng giá trị trước khi ai
 * kịp ghi), mà dùng đúng MỘT câu UPDATE vừa kiểm tra điều kiện vừa trừ luôn
 * (xem ProductDAO.decreaseDropQuantity). SQL Server đảm bảo một câu UPDATE là
 * thao tác nguyên tử (atomic), nên dù 100 request cùng chạy song song, chỉ đúng
 * số lượng còn lại mới có thể thành công, không bao giờ vượt quá.
 */
@WebServlet(name = "FlashDropServlet", urlPatterns = {"/FlashDropServlet"})
public class FlashDropServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        User user = (User) request.getSession().getAttribute("user");
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/view/login.jsp");
            return;
        }

        int productId;
        try {
            productId = Integer.parseInt(request.getParameter("productId"));
        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/view/home.jsp");
            return;
        }

        String shippingAddress = request.getParameter("shippingAddress");
        String paymentMethod = request.getParameter("paymentMethod");

        // Validate địa chỉ giao hàng — bắt buộc phải nhập trước khi xác nhận
        if (shippingAddress == null || shippingAddress.trim().isEmpty()) {
            response.sendRedirect(request.getContextPath()
                    + "/view/flashdrop-checkout.jsp?productId=" + productId
                    + "&error=" + URLEncoder.encode("Vui lòng nhập địa chỉ giao hàng!", "UTF-8"));
            return;
        }

        ProductDAO productDao = new ProductDAO();
        Product product = productDao.getProductById(productId);
        if (product == null) {
            response.sendRedirect(request.getContextPath() + "/view/home.jsp");
            return;
        }

        // Bước 1 — "tranh suất" Flash Drop. Đây là bước quyết định: nếu request
        // này không phải người trừ thành công cuối cùng, executeUpdate() sẽ trả
        // về 0 dòng bị ảnh hưởng và ta dừng lại ngay, không tạo đơn hàng.
        boolean wonDrop = productDao.decreaseDropQuantity(productId);

        if (!wonDrop) {
            String err = URLEncoder.encode("Rất tiếc! Sản phẩm đã được mua hết trong đợt Flash Drop này.", "UTF-8");
            response.sendRedirect(request.getContextPath()
                    + "/view/product-detail.jsp?productId=" + productId + "&dropError=" + err);
            return;
        }        // Bước 2 — đã giành được suất, trừ tiếp vào tồn kho tổng (Stock) để
        // đồng bộ với phần hiển thị "Tồn kho" và luồng bán hàng thông thường.
        productDao.decreaseStock(productId, 1);

        // Bước 3 — tạo đơn hàng với đúng 1 sản phẩm, số lượng 1
        Order order = new Order();
        order.setUserId(user.getUserId());
        order.setTotalAmount(product.getPrice());
        order.setStatus("Pending");
        order.setShippingAddress(shippingAddress.trim());
        order.setPaymentMethod(paymentMethod != null ? paymentMethod : "COD");

        OrderDAO orderDao = new OrderDAO();
        int orderId = orderDao.createOrder(order);

        if (orderId != -1) {
            OrderDetail detail = new OrderDetail();
            detail.setOrderId(orderId);
            detail.setProductId(productId);
            detail.setQuantity(1);
            detail.setUnitPrice(product.getPrice());
            orderDao.insertOrderDetail(detail);

            response.sendRedirect(request.getContextPath() + "/view/ordersuccess.jsp?orderId=" + orderId + "&flashDrop=1");
        } else {
            // Trường hợp hiếm: đã trừ suất drop nhưng tạo đơn lỗi (vd. lỗi DB tạm thời).
            // Hoàn lại suất để không mất hàng oan cho khách kế tiếp.
            productDao.setFlashDrop(productId, product.getDropStartTime(),
                    product.getDropQuantity() != null ? product.getDropQuantity() + 1 : 1);
            productDao.decreaseStock(productId, -1); // hoàn kho (decreaseStock cộng âm = cộng lại)

            String err = URLEncoder.encode("Đặt hàng thất bại, vui lòng thử lại!", "UTF-8");
            response.sendRedirect(request.getContextPath()
                    + "/view/product-detail.jsp?productId=" + productId + "&dropError=" + err);
        }
    }
}
