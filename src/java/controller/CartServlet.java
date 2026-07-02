package controller;

import dao.CartDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.List;
import model.CartItem;
import model.User;

@WebServlet(name = "CartServlet", urlPatterns = {"/CartServlet"})
public class CartServlet extends HttpServlet {

    // Xử lý GET: phân biệt AJAX (trả JSON badge) và request thường (chuyển hướng trang giỏ)
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // Nếu là AJAX (ví dụ reload badge giỏ hàng) → trả JSON rỗng, ngược lại chuyển về trang giỏ
        String ajax = request.getHeader("X-Requested-With");
        if ("XMLHttpRequest".equals(ajax)) {
            response.setContentType("application/json;charset=UTF-8");
            response.getWriter().write("{\"count\":0,\"total\":0}");
        } else {
            response.sendRedirect(request.getContextPath() + "/view/cart.jsp");
        }
    }

    // Xử lý POST: thêm, cập nhật, hoặc xóa sản phẩm trong giỏ hàng
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // Bắt buộc đăng nhập trước khi thao tác giỏ hàng
        User user = (User) request.getSession().getAttribute("user");
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/view/login.jsp");
            return;
        }

        String action = request.getParameter("action");
        CartDAO dao = new CartDAO();
        // Lấy hoặc tạo mới giỏ hàng cho user hiện tại
        int cartId = dao.getOrCreateCartId(user.getUserId());

        if ("update".equals(action)) {
            // Cập nhật số lượng; nếu số lượng <= 0 thì xóa hẳn item đó
            int cartItemId = Integer.parseInt(request.getParameter("cartItemId"));
            int quantity = Integer.parseInt(request.getParameter("quantity"));
            if (quantity <= 0) {
                dao.removeCartItem(cartItemId);
            } else {
                dao.updateQuantity(cartItemId, quantity);
            }

        } else if ("remove".equals(action)) {
            // Xóa một item khỏi giỏ
            int cartItemId = Integer.parseInt(request.getParameter("cartItemId"));
            dao.removeCartItem(cartItemId);

        } else {
            // Mặc định là thêm sản phẩm vào giỏ
            int productId = Integer.parseInt(request.getParameter("productId"));
            int quantity  = Integer.parseInt(request.getParameter("quantity"));
            dao.addToCart(cartId, productId, quantity);
        }

        // AJAX request → trả về JSON tổng số lượng và tổng tiền để cập nhật badge
        String ajax = request.getHeader("X-Requested-With");
        if ("XMLHttpRequest".equals(ajax)) {
            List<CartItem> items = dao.getCartItems(cartId);
            int totalQty = 0;
            double totalAmt = 0;
            for (CartItem ci : items) {
                totalQty += ci.getQuantity();
                totalAmt += ci.getSubTotal();
            }
            response.setContentType("application/json;charset=UTF-8");
            response.setHeader("Cache-Control", "no-cache");
            response.getWriter().write(
                    "{\"count\":" + totalQty + ",\"total\":" + (long) totalAmt + "}"
            );
            response.getWriter().flush();
        } else {
            response.sendRedirect(request.getContextPath() + "/view/cart.jsp");
        }
    }
}
