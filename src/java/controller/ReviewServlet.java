package controller;

import dao.OrderDAO;
import dao.ReviewDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import model.Review;
import model.User;

@WebServlet(name = "ReviewServlet", urlPatterns = {"/ReviewServlet"})
public class ReviewServlet extends HttpServlet {

    // Xử lý gửi đánh giá sản phẩm của user
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // Chỉ user đã đăng nhập mới được gửi đánh giá
        User user = (User) request.getSession().getAttribute("user");
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/view/login.jsp");
            return;
        }

        int productId = -1;
        int rating    = 0;
        try { productId = Integer.parseInt(request.getParameter("productId")); } catch (Exception ignored) {}
        try { rating    = Integer.parseInt(request.getParameter("rating"));    } catch (Exception ignored) {}
        String comment = request.getParameter("comment");

        // Dữ liệu đầu vào không hợp lệ → về trang chủ
        if (productId == -1 || rating < 1 || rating > 5) {
            response.sendRedirect(request.getContextPath() + "/view/home.jsp");
            return;
        }

        String redirectBase = request.getContextPath()
                + "/view/product-detail.jsp?productId=" + productId;

        OrderDAO orderDao   = new OrderDAO();
        ReviewDAO reviewDao = new ReviewDAO();

        // Chỉ cho phép review nếu user đã mua và đã nhận hàng (Status = Completed)
        if (!orderDao.hasPurchasedProduct(user.getUserId(), productId)) {
            response.sendRedirect(redirectBase + "&reviewError=notPurchased");
            return;
        }

        // Mỗi user chỉ được đánh giá một sản phẩm một lần
        if (reviewDao.hasReviewed(user.getUserId(), productId)) {
            response.sendRedirect(redirectBase + "&reviewError=alreadyReviewed");
            return;
        }

        // Tạo review và lưu vào DB
        Review review = new Review();
        review.setProductId(productId);
        review.setUserId(user.getUserId());
        review.setRating(rating);
        review.setComment(comment != null ? comment.trim() : "");

        reviewDao.insertReview(review);

        response.sendRedirect(redirectBase + "&reviewed=1");
    }
}
