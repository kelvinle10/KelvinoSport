package controller;

import dao.ReviewDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import model.User;

@WebServlet(name = "ReviewManageServlet", urlPatterns = {"/ReviewManageServlet"})
public class ReviewManageServlet extends HttpServlet {

    // Xử lý sửa hoặc xóa đánh giá do chính user thực hiện
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // Chỉ user đã đăng nhập mới được sửa/xóa đánh giá của mình
        User user = (User) request.getSession().getAttribute("user");
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/view/login.jsp");
            return;
        }

        int reviewId  = -1;
        int productId = -1;
        try { reviewId  = Integer.parseInt(request.getParameter("reviewId"));  } catch (Exception ignored) {}
        try { productId = Integer.parseInt(request.getParameter("productId")); } catch (Exception ignored) {}

        // Thiếu tham số → về trang chủ
        if (reviewId == -1 || productId == -1) {
            response.sendRedirect(request.getContextPath() + "/view/home.jsp");
            return;
        }

        String action  = request.getParameter("action");
        ReviewDAO dao  = new ReviewDAO();
        String redirect = request.getContextPath() + "/view/product-detail.jsp?productId=" + productId;

        if ("delete".equals(action)) {
            // Xóa review: chỉ xóa được review của chính user, sau đó user có thể review lại
            dao.deleteReviewByUser(reviewId, user.getUserId());
            response.sendRedirect(redirect);

        } else if ("update".equals(action)) {
            // Cập nhật rating và comment, đảm bảo rating nằm trong khoảng [1, 5]
            int rating = 5;
            try { rating = Integer.parseInt(request.getParameter("rating")); } catch (Exception ignored) {}
            String comment = request.getParameter("comment");
            if (rating < 1) rating = 1;
            if (rating > 5) rating = 5;
            dao.updateReview(reviewId, user.getUserId(), rating, comment);
            response.sendRedirect(redirect + "&reviewed=1");

        } else {
            response.sendRedirect(redirect);
        }
    }
}
