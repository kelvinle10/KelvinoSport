package controller;

import dao.OrderDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import model.User;

@WebServlet(name = "AdminOrderServlet", urlPatterns = {"/AdminOrderServlet"})
public class AdminOrderServlet extends HttpServlet {

    // Xử lý cập nhật trạng thái đơn hàng từ trang quản lý của admin
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // Chỉ admin mới được cập nhật trạng thái đơn hàng
        User user = (User) request.getSession().getAttribute("user");
        if (user == null || user.getRoleId() != 1) {
            response.sendRedirect(request.getContextPath() + "/view/login.jsp");
            return;
        }

        int orderId   = Integer.parseInt(request.getParameter("orderId"));
        String status = request.getParameter("status");

        // Cập nhật trạng thái đơn (Pending/Confirmed/Shipping/Completed/Cancelled)
        new OrderDAO().updateOrderStatus(orderId, status);

        response.sendRedirect(request.getContextPath() + "/view/admin/orders.jsp");
    }
}
