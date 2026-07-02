package controller;

import dao.UserDAO;
import util.HashUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import model.User;

@WebServlet(name = "LoginServlet", urlPatterns = {"/LoginServlet"})
public class LoginServlet extends HttpServlet {

    // Xử lý đăng nhập khi user submit form
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String email = request.getParameter("email");
        String password = request.getParameter("password");

        // Xác thực email + mật khẩu đã hash SHA-256
        UserDAO dao = new UserDAO();
        User user = dao.checkLogin(email, HashUtil.sha256(password));

        if (user != null) {
            // Lưu thông tin user vào session sau khi đăng nhập thành công
            HttpSession session = request.getSession();
            session.setAttribute("user", user);

            // Phân luồng: admin → dashboard, user thường → trang chủ
            if (user.getRoleId() == 1) {
                response.sendRedirect(request.getContextPath() + "/view/admin/dashboard.jsp");
            } else {
                response.sendRedirect(request.getContextPath() + "/view/home.jsp");
            }
        } else {
            // Đăng nhập thất bại: trả về trang login kèm thông báo lỗi
            request.setAttribute("error", "Email hoặc mật khẩu không đúng!");
            request.setAttribute("email", email);
            request.getRequestDispatcher("/view/login.jsp").forward(request, response);
        }
    }
}
