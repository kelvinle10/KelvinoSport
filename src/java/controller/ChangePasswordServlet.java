package controller;

import dao.OrderDAO;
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

@WebServlet(name = "ChangePasswordServlet", urlPatterns = {"/ChangePasswordServlet"})
public class ChangePasswordServlet extends HttpServlet {

    // Xử lý đổi mật khẩu: xác minh mật khẩu cũ, validate mới, rồi lưu hash mới vào DB
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // Lấy user từ session, không tạo mới
        HttpSession session = request.getSession(false);
        User user = session != null ? (User) session.getAttribute("user") : null;

        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/view/login.jsp");
            return;
        }

        String currentPassword = request.getParameter("currentPassword");
        String newPassword     = request.getParameter("newPassword");
        String confirmPassword = request.getParameter("confirmPassword");

        // Kiểm tra không được bỏ trống bất kỳ trường nào
        if (currentPassword == null || currentPassword.isEmpty()
                || newPassword == null || newPassword.isEmpty()
                || confirmPassword == null || confirmPassword.isEmpty()) {
            request.setAttribute("error", "Vui lòng điền đầy đủ thông tin!");
            request.getRequestDispatcher("/view/change-password.jsp").forward(request, response);
            return;
        }

        // Xác minh mật khẩu hiện tại bằng cách hash rồi so sánh với DB
        UserDAO dao = new UserDAO();
        User check = dao.checkLogin(user.getEmail(), HashUtil.sha256(currentPassword));
        if (check == null) {
            request.setAttribute("error", "Mật khẩu hiện tại không đúng!");
            request.getRequestDispatcher("/view/change-password.jsp").forward(request, response);
            return;
        }

        // Mật khẩu mới và xác nhận phải trùng nhau
        if (!newPassword.equals(confirmPassword)) {
            request.setAttribute("error", "Mật khẩu mới nhập lại không khớp!");
            request.getRequestDispatcher("/view/change-password.jsp").forward(request, response);
            return;
        }

        // Mật khẩu mới phải đủ độ dài tối thiểu
        if (newPassword.length() < 6) {
            request.setAttribute("error", "Mật khẩu mới phải có ít nhất 6 ký tự!");
            request.getRequestDispatcher("/view/change-password.jsp").forward(request, response);
            return;
        }

        // Lưu mật khẩu mới đã được hash vào DB
        boolean ok = dao.updatePassword(user.getUserId(), HashUtil.sha256(newPassword));

        if (ok) {
            request.setAttribute("success", "Đổi mật khẩu thành công!");
        } else {
            request.setAttribute("error", "Đổi mật khẩu thất bại, vui lòng thử lại!");
        }

        request.getRequestDispatcher("/view/change-password.jsp").forward(request, response);
    }
}
