package controller;

import dao.CategoryDAO;
import java.net.URLEncoder;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import model.Category;
import model.User;

@WebServlet(name = "AdminCategoryServlet", urlPatterns = {"/AdminCategoryServlet"})
public class AdminCategoryServlet extends HttpServlet {

    // Xử lý thêm mới, cập nhật, hoặc ẩn/hiện danh mục sản phẩm
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // Chỉ admin mới được quản lý danh mục sản phẩm
        User user = (User) request.getSession().getAttribute("user");
        if (user == null || user.getRoleId() != 1) {
            response.sendRedirect(request.getContextPath() + "/view/login.jsp");
            return;
        }

        String action = request.getParameter("action");
        CategoryDAO dao = new CategoryDAO();

        // Phân nhánh: thêm mới, cập nhật, hoặc đổi trạng thái ẩn/hiện danh mục
        String msg = "";
        if ("insert".equals(action)) {
            Category c = new Category();
            c.setCategoryName(request.getParameter("categoryName"));
            c.setDescription(request.getParameter("description"));
            boolean ok = dao.insertCategory(c);
            msg = ok ? "success=" + URLEncoder.encode("Thêm danh mục thành công!", "UTF-8")
                     : "error="   + URLEncoder.encode("Thêm danh mục thất bại!", "UTF-8");

        } else if ("update".equals(action)) {
            Category c = new Category();
            c.setCategoryId(Integer.parseInt(request.getParameter("categoryId")));
            c.setCategoryName(request.getParameter("categoryName"));
            c.setDescription(request.getParameter("description"));
            boolean ok = dao.updateCategory(c);
            msg = ok ? "success=" + URLEncoder.encode("Cập nhật danh mục thành công!", "UTF-8")
                     : "error="   + URLEncoder.encode("Cập nhật thất bại!", "UTF-8");

        } else if ("toggleStatus".equals(action)) {
            // Đảo trạng thái ẩn/hiện danh mục (soft delete)
            int categoryId        = Integer.parseInt(request.getParameter("categoryId"));
            boolean currentStatus = Boolean.parseBoolean(request.getParameter("currentStatus"));
            boolean ok = dao.updateStatus(categoryId, !currentStatus);
            String statusMsg = !currentStatus ? "Đã hiện danh mục!" : "Đã ẩn danh mục!";
            msg = ok ? "success=" + URLEncoder.encode(statusMsg, "UTF-8")
                     : "error="   + URLEncoder.encode("Thao tác thất bại!", "UTF-8");
        }

        response.sendRedirect(request.getContextPath() + "/view/admin/categories.jsp?" + msg);
    }
}
