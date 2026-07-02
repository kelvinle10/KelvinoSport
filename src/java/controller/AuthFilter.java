package controller;

import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.FilterConfig;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import model.User;

// Filter kiểm soát quyền truy cập cho toàn bộ ứng dụng
@WebFilter("/*")
public class AuthFilter implements Filter {

    @Override
    public void init(FilterConfig filterConfig) throws ServletException {
    }

    // Kiểm tra xác thực và phân quyền trước mỗi request
    @Override
    public void doFilter(ServletRequest req, ServletResponse res, FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest  request  = (HttpServletRequest) req;
        HttpServletResponse response = (HttpServletResponse) res;

        String uri         = request.getRequestURI();
        String contextPath = request.getContextPath();

        // Tài nguyên public không cần kiểm tra đăng nhập → cho qua luôn
        if (isPublicResource(uri, contextPath)) {
            chain.doFilter(request, response);
            return;
        }

        HttpSession session = request.getSession(false);
        User user = session != null ? (User) session.getAttribute("user") : null;

        // Chưa đăng nhập → chuyển về trang login
        if (user == null) {
            response.sendRedirect(contextPath + "/view/login.jsp");
            return;
        }

        // User thường cố truy cập trang admin → chặn, về trang chủ
        if (isAdminResource(uri, contextPath) && user.getRoleId() != 1) {
            response.sendRedirect(contextPath + "/view/home.jsp");
            return;
        }

        // Admin cố truy cập trang dành riêng cho customer → chuyển về dashboard
        if (isUserOnlyResource(uri, contextPath) && user.getRoleId() == 1) {
            response.sendRedirect(contextPath + "/view/admin/dashboard.jsp");
            return;
        }

        chain.doFilter(request, response);
    }

    // Tài nguyên public: không cần đăng nhập (trang landing, login, register, assets)
    private boolean isPublicResource(String uri, String ctx) {
        return uri.equals(ctx + "/")
                || uri.equals(ctx + "/index.html")
                || uri.equals(ctx + "/landing.html")
                || uri.endsWith("/view/login.jsp")
                || uri.endsWith("/view/register.jsp")
                || uri.endsWith("/LoginServlet")
                || uri.endsWith("/RegisterServlet")
                || uri.contains("/assets/");
    }

    // Tài nguyên chỉ Admin được phép truy cập
    private boolean isAdminResource(String uri, String ctx) {
        return uri.contains("/view/admin/")
                || uri.endsWith("/AdminBrandServlet")
                || uri.endsWith("/AdminCategoryServlet")
                || uri.endsWith("/AdminProductServlet")
                || uri.endsWith("/AdminOrderServlet")
                || uri.endsWith("/AdminUserServlet");
    }

    // Tài nguyên chỉ dành cho Customer (Admin không nên vào để tránh nhầm lẫn luồng)
    private boolean isUserOnlyResource(String uri, String ctx) {
        return uri.endsWith("/CartServlet")
                || uri.endsWith("/OrderServlet")
                || uri.endsWith("/ReviewServlet")
                || uri.endsWith("/ProfileServlet")
                || uri.endsWith("/ChangePasswordServlet")
                || uri.endsWith("/FlashDropServlet")
                || uri.endsWith("/view/cart.jsp")
                || uri.endsWith("/view/checkout.jsp")
                || uri.endsWith("/view/order-history.jsp")
                || uri.endsWith("/view/order-detail.jsp")
                || uri.endsWith("/view/order-success.jsp")
                || uri.endsWith("/view/ordersuccess.jsp")
                || uri.endsWith("/view/profile.jsp")
                || uri.endsWith("/view/change-password.jsp")
                || uri.endsWith("/view/product-detail.jsp")
                || uri.endsWith("/ReviewManageServlet")
                || uri.endsWith("/view/flashdrop-checkout.jsp");
    }

    @Override
    public void destroy() {
    }
}
