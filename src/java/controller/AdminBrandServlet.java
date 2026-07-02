package controller;

import dao.BrandDAO;
import java.net.URLEncoder;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import model.Brand;
import model.User;

@WebServlet(name = "AdminBrandServlet", urlPatterns = {"/AdminBrandServlet"})
public class AdminBrandServlet extends HttpServlet {

    // Xử lý thêm mới, cập nhật, hoặc ẩn/hiện hãng sản phẩm
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // Chỉ admin mới được quản lý hãng sản phẩm
        User user = (User) request.getSession().getAttribute("user");
        if (user == null || user.getRoleId() != 1) {
            response.sendRedirect(request.getContextPath() + "/view/login.jsp");
            return;
        }

        String action = request.getParameter("action");
        BrandDAO dao  = new BrandDAO();

        // Phân nhánh: thêm mới, cập nhật, hoặc đổi trạng thái ẩn/hiện hãng
        String msg = "";
        if ("insert".equals(action)) {
            Brand b = new Brand();
            b.setBrandName(request.getParameter("brandName"));
            b.setDescription(request.getParameter("description"));
            b.setLogoUrl(request.getParameter("logoUrl"));
            boolean ok = dao.insertBrand(b);
            msg = ok ? "success=" + URLEncoder.encode("Thêm hãng thành công!", "UTF-8")
                     : "error="   + URLEncoder.encode("Thêm hãng thất bại!", "UTF-8");

        } else if ("update".equals(action)) {
            Brand b = new Brand();
            b.setBrandId(Integer.parseInt(request.getParameter("brandId")));
            b.setBrandName(request.getParameter("brandName"));
            b.setDescription(request.getParameter("description"));
            b.setLogoUrl(request.getParameter("logoUrl"));
            boolean ok = dao.updateBrand(b);
            msg = ok ? "success=" + URLEncoder.encode("Cập nhật hãng thành công!", "UTF-8")
                     : "error="   + URLEncoder.encode("Cập nhật thất bại!", "UTF-8");

        } else if ("toggleStatus".equals(action)) {
            // Đảo trạng thái ẩn/hiện hãng (soft delete, không xóa thật)
            int brandId = Integer.parseInt(request.getParameter("brandId"));
            boolean currentStatus = Boolean.parseBoolean(request.getParameter("currentStatus"));
            boolean ok = dao.updateStatus(brandId, !currentStatus);
            String statusMsg = !currentStatus ? "Đã hiện hãng!" : "Đã ẩn hãng!";
            msg = ok ? "success=" + URLEncoder.encode(statusMsg, "UTF-8")
                     : "error="   + URLEncoder.encode("Thao tác thất bại!", "UTF-8");
        }

        response.sendRedirect(request.getContextPath() + "/view/admin/brands.jsp?" + msg);
    }
}
