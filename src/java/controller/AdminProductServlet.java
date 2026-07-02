package controller;

import dao.ProductDAO;
import java.io.File;
import java.io.IOException;
import java.io.InputStream;
import java.net.URLEncoder;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import java.text.ParseException;
import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.UUID;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.Part;
import model.Product;
import model.User;

// Servlet quản lý sản phẩm phía admin: thêm, sửa, ẩn/hiện sản phẩm
@WebServlet(name = "AdminProductServlet", urlPatterns = {"/AdminProductServlet"})
@MultipartConfig(
        maxFileSize    = 5  * 1024 * 1024,  // Giới hạn 5MB mỗi file ảnh
        maxRequestSize = 10 * 1024 * 1024,  // Giới hạn 10MB toàn request
        fileSizeThreshold = 1024 * 1024     // File > 1MB sẽ ghi thẳng ra disk thay vì giữ trong RAM
)
public class AdminProductServlet extends HttpServlet {

    // Đường dẫn thư mục lưu ảnh, nằm trong webapp để truy cập qua URL
    private static final String UPLOAD_SUBPATH = "assets/images/products";

    // Xử lý tất cả form submit từ trang quản lý sản phẩm (chỉ nhận POST)
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // Chỉ admin (roleId = 1) mới được thao tác quản lý sản phẩm
        User user = (User) request.getSession().getAttribute("user");
        if (user == null || user.getRoleId() != 1) {
            response.sendRedirect(request.getContextPath() + "/view/login.jsp");
            return;
        }

        String action = request.getParameter("action");
        ProductDAO dao = new ProductDAO();

        // Phân nhánh theo action: thêm mới, cập nhật, hoặc đổi trạng thái ẩn/hiện
        String msg = "";
        if ("insert".equals(action)) {
            // Đọc dữ liệu form và lưu sản phẩm mới vào DB
            Product p = extractProduct(request);
            boolean ok = dao.insertProduct(p);
            msg = ok ? "success=" + URLEncoder.encode("Thêm sản phẩm thành công!", "UTF-8")
                     : "error="   + URLEncoder.encode("Thêm sản phẩm thất bại!", "UTF-8");

        } else if ("update".equals(action)) {
            // Lấy thêm productId từ form ẩn để xác định bản ghi cần cập nhật
            Product p = extractProduct(request);
            p.setProductId(Integer.parseInt(request.getParameter("productId")));
            boolean ok = dao.updateProduct(p);
            msg = ok ? "success=" + URLEncoder.encode("Cập nhật sản phẩm thành công!", "UTF-8")
                     : "error="   + URLEncoder.encode("Cập nhật thất bại!", "UTF-8");

        } else if ("toggleStatus".equals(action)) {
            // Đảo trạng thái ẩn/hiện sản phẩm (soft delete - không xóa khỏi DB)
            int productId         = Integer.parseInt(request.getParameter("productId"));
            boolean currentStatus = Boolean.parseBoolean(request.getParameter("currentStatus"));
            // Truyền !currentStatus để đảo trạng thái hiện tại
            boolean ok = dao.updateStatus(productId, !currentStatus);
            String statusMsg = !currentStatus ? "Đã hiện sản phẩm!" : "Đã ẩn sản phẩm!";
            msg = ok ? "success=" + URLEncoder.encode(statusMsg, "UTF-8")
                     : "error="   + URLEncoder.encode("Thao tác thất bại!", "UTF-8");
        }

        // Redirect kèm thông báo kết quả qua query string
        response.sendRedirect(request.getContextPath() + "/view/admin/products.jsp?" + msg);
    }

    // Đọc toàn bộ thông tin sản phẩm từ form, kể cả Flash Drop và ảnh upload
    private Product extractProduct(HttpServletRequest request) throws IOException, ServletException {
        Product p = new Product();
        p.setProductName(request.getParameter("productName"));
        p.setDescription(request.getParameter("description"));
        p.setPrice(Double.parseDouble(request.getParameter("price")));
        p.setStock(Integer.parseInt(request.getParameter("stock")));
        p.setBrandId(Integer.parseInt(request.getParameter("brandId")));
        p.setCategoryId(Integer.parseInt(request.getParameter("categoryId")));

        // Ảnh: ưu tiên file mới upload, nếu không có thì giữ ảnh cũ (oldImageUrl từ input hidden)
        String oldImageUrl   = request.getParameter("oldImageUrl");
        String savedImageUrl = saveUploadedImage(request);
        p.setImageUrl(savedImageUrl != null ? savedImageUrl : oldImageUrl);

        // Cấu hình Flash Drop: chỉ xử lý khi admin tích checkbox "dropEnabled"
        String dropEnabled = request.getParameter("dropEnabled");
        if ("on".equals(dropEnabled)) {
            String dropTimeStr = request.getParameter("dropStartTime");
            if (dropTimeStr != null && !dropTimeStr.trim().isEmpty()) {
                try {
                    // Định dạng datetime-local của HTML trả về "yyyy-MM-dd'T'HH:mm"
                    java.text.SimpleDateFormat sdf = new java.text.SimpleDateFormat("yyyy-MM-dd'T'HH:mm");
                    p.setDropStartTime(sdf.parse(dropTimeStr));
                } catch (java.text.ParseException e) {
                    p.setDropStartTime(new java.util.Date()); // fallback: mở ngay lập tức nếu parse lỗi
                }
            } else {
                p.setDropStartTime(new java.util.Date()); // không set giờ → mở bán ngay
            }
            String dropQtyStr = request.getParameter("dropQuantity");
            if (dropQtyStr != null && !dropQtyStr.trim().isEmpty()) {
                try { p.setDropQuantity(Integer.parseInt(dropQtyStr)); }
                catch (NumberFormatException ignored) {}
            }
        }
        // Nếu không tick Flash Drop → dropStartTime và dropQuantity giữ null (xóa Flash Drop cũ)

        return p;
    }

    // Lưu file ảnh upload vào thư mục build và source, trả về đường dẫn tương đối hoặc null nếu không có ảnh mới
    private String saveUploadedImage(HttpServletRequest request) throws IOException, ServletException {
        Part filePart = request.getPart("imageFile");
        // Không có file được chọn → giữ nguyên ảnh cũ
        if (filePart == null || filePart.getSize() == 0) {
            return null;
        }

        String originalName = filePart.getSubmittedFileName();
        String ext = "";
        if (originalName != null && originalName.contains(".")) {
            ext = originalName.substring(originalName.lastIndexOf('.')).toLowerCase();
        }
        // Chỉ chấp nhận định dạng ảnh phổ biến để tránh upload file độc hại
        if (!ext.matches("\\.(jpg|jpeg|png|webp|gif)")) {
            return null;
        }

        // Đặt tên file ngẫu nhiên bằng UUID để tránh trùng lặp và ghi đè nhau
        String fileName = UUID.randomUUID().toString() + ext;

        // Lưu vào build/web để Tomcat có thể serve ảnh ngay lập tức
        String realUploadDir = getServletContext().getRealPath("/" + UPLOAD_SUBPATH);
        Path buildPath = Paths.get(realUploadDir);
        if (!Files.exists(buildPath)) Files.createDirectories(buildPath);

        // Đồng thời lưu vào thư mục source web/ để không mất ảnh khi rebuild project
        String sourcePath = getServletContext().getRealPath("/")
                .replace("\\build\\web\\", "\\web\\")
                .replace("/build/web/", "/web/");
        Path sourceUploadPath = Paths.get(sourcePath, UPLOAD_SUBPATH);
        if (!Files.exists(sourceUploadPath)) Files.createDirectories(sourceUploadPath);

        // Ghi file từ InputStream vào thư mục build
        try (InputStream input = filePart.getInputStream()) {
            Files.copy(input, buildPath.resolve(fileName), StandardCopyOption.REPLACE_EXISTING);
        }
        // Copy thêm vào source; bọc try-catch riêng để lỗi ở đây không ảnh hưởng luồng chính
        try {
            Files.copy(buildPath.resolve(fileName), sourceUploadPath.resolve(fileName),
                    StandardCopyOption.REPLACE_EXISTING);
        } catch (Exception ignored) {}

        // Trả về đường dẫn tương đối để lưu vào DB
        return UPLOAD_SUBPATH + "/" + fileName;
    }
}
