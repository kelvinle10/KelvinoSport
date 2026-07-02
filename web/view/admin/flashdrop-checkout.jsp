<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.User,model.Product,dao.ProductDAO,java.text.DecimalFormat" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null) { response.sendRedirect("login.jsp"); return; }

    int productId = -1;
    try { productId = Integer.parseInt(request.getParameter("productId")); } catch (Exception ignored) {}

    ProductDAO productDao = new ProductDAO();
    Product product = productId != -1 ? productDao.getProductById(productId) : null;

    // Bảo vệ: chỉ cho vào trang xác nhận khi sản phẩm thực sự đang trong đợt
    // Flash Drop còn hiệu lực (đã mở bán, chưa hết suất). Nếu không, đá về lại
    // trang chi tiết — tránh trường hợp khách bookmark/gõ thẳng URL.
    if (product == null || !product.isFlashDrop() || !product.isDropLive() || product.isDropSoldOut()) {
        response.sendRedirect("product-detail.jsp?productId=" + productId);
        return;
    }

    DecimalFormat fmt = new DecimalFormat("#,###");
%>
<!DOCTYPE html>
<html lang="vi">
    <head>
        <title>Xác nhận Flash Drop — KelvinoSport</title>
        <meta charset="UTF-8" />
        <meta name="viewport" content="width=device-width, initial-scale=1.0" />
        <link rel="stylesheet" href="<%= request.getContextPath() %>/assets/css/home.css" />
        <link rel="stylesheet" href="<%= request.getContextPath() %>/assets/css/checkout.css" />
    </head>
    <body>

        <div class="promo-bar">Miễn phí vận chuyển cho đơn hàng từ 990.000đ</div>

        <header class="main-header">
            <a href="home.jsp" class="logo">
                <div class="logo-icon"></div>
                Kelvino<span>Sport</span>
            </a>
            <nav class="main-nav">
                <a href="product-detail.jsp?productId=<%= product.getProductId() %>">← Quay lại sản phẩm</a>
            </nav>
            <div class="header-icons">
                <span class="user-greeting">Xin chào, <%= user.getFullName().split(" ")[user.getFullName().split(" ").length - 1] %></span>
            </div>
        </header>

        <div class="checkout-wrapper">
            <h2 class="cart-title">🔥 Xác nhận đặt hàng — Flash Drop</h2>

            <% if (request.getParameter("error") != null) { %>
            <div class="checkout-error"><%= request.getParameter("error") %></div>
            <% } %>

            <div class="flashdrop-checkout-notice">
                ⚡ Đây là sản phẩm mở bán giới hạn — suất mua chỉ được giữ khi bạn bấm "Xác nhận đặt hàng" thành công bên dưới.
                Còn <strong><%= product.getDropQuantity() %></strong> suất tại thời điểm bạn xem trang này.
            </div>

            <div class="checkout-grid">
                <form action="<%= request.getContextPath() %>/FlashDropServlet" method="post" class="checkout-form">
                    <input type="hidden" name="productId" value="<%= product.getProductId() %>" />

                    <h4>Thông tin giao hàng</h4>
                    <label>Họ tên người nhận</label>
                    <input type="text" value="<%= user.getFullName() %>" disabled />

                    <label>Địa chỉ giao hàng <span style="color:#e31e24;">*</span></label>
                    <textarea name="shippingAddress" rows="3" required
                              placeholder="Nhập địa chỉ giao hàng chi tiết..."><%= user.getAddress() != null ? user.getAddress() : "" %></textarea>

                    <h4>Phương thức thanh toán</h4>
                    <div class="radio-group">
                        <label class="radio-line">
                            <input type="radio" name="paymentMethod" value="COD" checked />
                            💵 Thanh toán khi nhận hàng (COD)
                        </label>
                        <label class="radio-line">
                            <input type="radio" name="paymentMethod" value="MOMO" />
                            🏦 Chuyển khoản MOMO
                        </label>
                        <label class="radio-line">
                            <input type="radio" name="paymentMethod" value="VNPAY" />
                            💳 Thanh toán VNPAY
                        </label>
                    </div>

                    <button type="submit" class="checkout-btn flashdrop-confirm-btn">🔥 XÁC NHẬN ĐẶT HÀNG →</button>
                </form>

                <div class="order-summary-box">
                    <h4>Sản phẩm Flash Drop</h4>
                    <div class="summary-item">
                        <span><%= product.getProductName() %> <span style="color:#555;">×1</span></span>
                        <span><%= fmt.format(product.getPrice()) %>đ</span>
                    </div>
                    <div class="summary-item">
                        <span style="color:#aaa;">Phí vận chuyển</span>
                        <span style="color:#4ade80;">Miễn phí</span>
                    </div>
                    <div class="summary-total">
                        <span>Tổng thanh toán</span>
                        <strong><%= fmt.format(product.getPrice()) %>đ</strong>
                    </div>
                </div>
            </div>
        </div>

    </body>
</html>
