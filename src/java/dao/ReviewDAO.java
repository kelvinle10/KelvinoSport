package dao;

import java.sql.SQLException;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;
import model.MyDAO;
import model.Review;

public class ReviewDAO extends MyDAO {

    // Lấy danh sách đánh giá của sản phẩm kèm tên người dùng, sắp xếp mới nhất trước
    public List<Review> getReviewsByProductId(int productId) {
        List<Review> list = new ArrayList<>();
        try {
            xSql = "SELECT r.*, u.FullName FROM Reviews r "
                    + "JOIN Users u ON r.UserId = u.UserId "
                    + "WHERE r.ProductId = ? ORDER BY r.CreatedDate DESC";
            ps = con.prepareStatement(xSql);
            ps.setInt(1, productId);
            rs = ps.executeQuery();
            while (rs.next()) {
                Review r = new Review();
                r.setReviewId(rs.getInt("ReviewId"));
                r.setProductId(rs.getInt("ProductId"));
                r.setUserId(rs.getInt("UserId"));
                r.setRating(rs.getInt("Rating"));
                r.setComment(rs.getString("Comment"));
                Timestamp ts = rs.getTimestamp("CreatedDate");
                if (ts != null) {
                    r.setCreatedDate(new java.util.Date(ts.getTime()));
                }
                r.setUserName(rs.getString("FullName"));
                list.add(r);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    // Lưu đánh giá mới của user vào DB
    public boolean insertReview(Review review) {
        boolean result = false;
        try {
            xSql = "INSERT INTO Reviews (ProductId, UserId, Rating, Comment) VALUES (?, ?, ?, ?)";
            ps = con.prepareStatement(xSql);
            ps.setInt(1, review.getProductId());
            ps.setInt(2, review.getUserId());
            ps.setInt(3, review.getRating());
            ps.setString(4, review.getComment());
            result = ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return result;
    }

    // Đếm tổng số đánh giá của sản phẩm, dùng hiển thị số lượng review
    public int getReviewCount(int productId) {
        int count = 0;
        try {
            xSql = "SELECT COUNT(*) AS Total FROM Reviews WHERE ProductId = ?";
            ps = con.prepareStatement(xSql);
            ps.setInt(1, productId);
            rs = ps.executeQuery();
            if (rs.next()) {
                count = rs.getInt("Total");
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return count;
    }

    // Tính điểm đánh giá trung bình của sản phẩm (hiển thị sao trên trang chi tiết)
    public double getAverageRating(int productId) {
        double avg = 0;
        try {
            xSql = "SELECT AVG(CAST(Rating AS FLOAT)) AS AvgRating FROM Reviews WHERE ProductId = ?";
            ps = con.prepareStatement(xSql);
            ps.setInt(1, productId);
            rs = ps.executeQuery();
            if (rs.next()) {
                avg = rs.getDouble("AvgRating");
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return avg;
    }

    // Admin xóa review không phù hợp (không ràng buộc theo userId)
    public boolean deleteReview(int reviewId) {
        boolean result = false;
        try {
            xSql = "DELETE FROM Reviews WHERE ReviewId = ?";
            ps = con.prepareStatement(xSql);
            ps.setInt(1, reviewId);
            result = ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return result;
    }

    // Kiểm tra user đã đánh giá sản phẩm này chưa, tránh trùng lặp
    public boolean hasReviewed(int userId, int productId) {
        boolean result = false;
        try {
            xSql = "SELECT COUNT(*) AS Total FROM Reviews WHERE UserId = ? AND ProductId = ?";
            ps = con.prepareStatement(xSql);
            ps.setInt(1, userId);
            ps.setInt(2, productId);
            rs = ps.executeQuery();
            if (rs.next()) {
                result = rs.getInt("Total") > 0;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return result;
    }

    // User cập nhật đánh giá của chính mình (kiểm tra userId để tránh sửa review của người khác)
    public boolean updateReview(int reviewId, int userId, int rating, String comment) {
        boolean result = false;
        try {
            xSql = "UPDATE Reviews SET Rating = ?, Comment = ? WHERE ReviewId = ? AND UserId = ?";
            ps = con.prepareStatement(xSql);
            ps.setInt(1, rating);
            ps.setString(2, comment);
            ps.setInt(3, reviewId);
            ps.setInt(4, userId);
            result = ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return result;
    }

    // User xóa đánh giá của chính mình (kiểm tra userId để tránh xóa review của người khác)
    public boolean deleteReviewByUser(int reviewId, int userId) {
        boolean result = false;
        try {
            xSql = "DELETE FROM Reviews WHERE ReviewId = ? AND UserId = ?";
            ps = con.prepareStatement(xSql);
            ps.setInt(1, reviewId);
            ps.setInt(2, userId);
            result = ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return result;
    }
}
