package controller;

import dao.UserDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import model.User;

@WebServlet(name = "AdminUserServlet", urlPatterns = {"/AdminUserServlet"})
public class AdminUserServlet extends HttpServlet {

    // Xử lý khóa hoặc mở khóa tài khoản người dùng từ trang admin
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // Chỉ admin mới được khóa/mở khóa tài khoản người dùng
        User user = (User) request.getSession().getAttribute("user");
        if (user == null || user.getRoleId() != 1) {
            response.sendRedirect(request.getContextPath() + "/view/login.jsp");
            return;
        }

        int userId            = Integer.parseInt(request.getParameter("userId"));
        boolean currentStatus = Boolean.parseBoolean(request.getParameter("currentStatus"));

        // Đảo trạng thái: đang active → khóa, đang khóa → mở lại
        new UserDAO().updateStatus(userId, !currentStatus);

        response.sendRedirect(request.getContextPath() + "/view/admin/users.jsp");
    }
}
