package controller;

import dao.UserDAO;
import util.HashUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import model.User;

@WebServlet(name = "RegisterServlet", urlPatterns = {"/RegisterServlet"})
public class RegisterServlet extends HttpServlet {

    // Xử lý đăng ký tài khoản mới khi user submit form
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String fullName        = request.getParameter("fullName");
        String email           = request.getParameter("email");
        String password        = request.getParameter("password");
        String confirmPassword = request.getParameter("confirmPassword");
        String phone           = request.getParameter("phone");
        String address         = request.getParameter("address");

        UserDAO dao = new UserDAO();

        // Kiểm tra hai mật khẩu phải khớp nhau
        if (password == null || !password.equals(confirmPassword)) {
            request.setAttribute("error", "Mật khẩu nhập lại không khớp!");
            request.getRequestDispatcher("/view/register.jsp").forward(request, response);
            return;
        }

        // Kiểm tra email chưa được đăng ký trước đó
        if (dao.checkEmailExists(email)) {
            request.setAttribute("error", "Email này đã được sử dụng!");
            request.getRequestDispatcher("/view/register.jsp").forward(request, response);
            return;
        }

        // Tạo đối tượng User và hash mật khẩu trước khi lưu vào DB
        User user = new User();
        user.setFullName(fullName);
        user.setEmail(email);
        user.setPassword(HashUtil.sha256(password));
        user.setPhone(phone);
        user.setAddress(address);

        boolean success = dao.registerUser(user);

        // Đăng ký thành công → chuyển về trang login, thất bại → quay lại form
        if (success) {
            request.setAttribute("message", "Đăng ký thành công! Vui lòng đăng nhập.");
            request.getRequestDispatcher("/view/login.jsp").forward(request, response);
        } else {
            request.setAttribute("error", "Đăng ký thất bại, vui lòng thử lại!");
            request.getRequestDispatcher("/view/register.jsp").forward(request, response);
        }
    }
}
