<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.User,model.Product,dao.ProductDAO,java.text.DecimalFormat" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null) { response.sendRedirect("login.jsp"); return; }

    int productId = -1;
    try { productId = Integer.parseInt(request.getParameter("productId")); } catch (Exception ignored) {}

    ProductDAO productDao = new ProductDAO();
    Product product = productId != -1 ? productDao.getProductById(productId) : null;

    if (product == null || !product.isFlashDrop()) {
        response.sendRedirect("home.jsp"); return;
    }

    // Bảo vệ: nếu chưa tới giờ hoặc hết suất thì không cho vào
    if (!product.isDropLive()) {
        response.sendRedirect("product-detail.jsp?productId=" + productId); return;
    }
    if (product.isDropSoldOut()) {
        response.sendRedirect("product-detail.jsp?productId=" + productId + "&dropError=H%E1%BA%BFt+su%E1%BA%A5t"); return;
    }

    String errorMsg = request.getParameter("error");
    DecimalFormat fmt = new DecimalFormat("#,###");
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <title>Mua Flash Drop — <%= product.getProductName() %></title>
    <meta charset="UTF-8"/>
    <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/assets/css/home.css"/>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/assets/css/checkout.css"/>
    <style>
        .flashdrop-checkout-wrapper { max-width: 680px; margin: 0 auto; padding: 36px 24px; }

        .flashdrop-product-card {
            display: flex;
            gap: 20px;
            background: #141414;
            border: 1px solid rgba(232,93,4,.3);
            border-radius: 14px;
            padding: 20px;
            margin-bottom: 24px;
            align-items: center;
        }
        .flashdrop-product-img {
            width: 100px; height: 100px;
            border-radius: 10px;
            overflow: hidden;
            background: #111;
            flex-shrink: 0;
        }
        .flashdrop-product-img img { width: 100%; height: 100%; object-fit: cover; }
        .flashdrop-product-info h3 { color: #fff; font-size: 16px; font-weight: 700; margin: 0 0 6px; }
        .flashdrop-product-info .price { color: #e31e24; font-size: 22px; font-weight: 800; margin: 0 0 6px; }
        .flashdrop-product-info .slots {
            display: inline-flex; align-items: center; gap: 6px;
            background: rgba(74,222,128,.1); border: 1px solid rgba(74,222,128,.2);
            color: #4ade80; font-size: 12px; font-weight: 700;
            padding: 4px 10px; border-radius: 20px;
        }

        .flashdrop-notice {
            background: linear-gradient(135deg, #1a0a00, #2a1000);
            border: 1px solid rgba(232,93,4,.3);
            border-radius: 10px;
            color: #f0b429;
            font-size: 13px;
            padding: 14px 18px;
            margin-bottom: 24px;
            line-height: 1.6;
        }
        .flashdrop-notice strong { color: #e85d04; }

        .flashdrop-confirm-btn {
            width: 100%;
            background: linear-gradient(135deg, #e85d04, #e31e24);
            color: #fff;
            border: none;
            border-radius: 10px;
            padding: 15px;
            font-size: 16px;
            font-weight: 800;
            cursor: pointer;
            margin-top: 20px;
            letter-spacing: 0.5px;
            transition: filter .2s, transform .15s;
            box-shadow: 0 6px 20px rgba(232,93,4,.35);
        }
        .flashdrop-confirm-btn:hover { filter: brightness(1.1); transform: translateY(-1px); }
    </style>
</head>
<body>

<div class="promo-bar">🔥 Flash Drop — Số lượng có hạn, nhanh tay kẻo lỡ!</div>

<header class="main-header">
    <a href="home.jsp" class="logo">
        <div class="logo-icon"></div>
        Kelvino<span>Sport</span>
    </a>
    <nav class="main-nav">
        <a href="product-detail.jsp?productId=<%= productId %>">← Quay lại sản phẩm</a>
    </nav>
    <div class="header-icons">
        <span class="user-greeting">Xin chào, <%= user.getFullName().split(" ")[user.getFullName().split(" ").length-1] %></span>
    </div>
</header>

<div class="flashdrop-checkout-wrapper">
    <h2 class="cart-title">🔥 Xác nhận Flash Drop</h2>

    <% if (errorMsg != null && !errorMsg.isEmpty()) { %>
    <div class="checkout-error"><%= errorMsg %></div>
    <% } %>

    <!-- Thông tin sản phẩm -->
    <div class="flashdrop-product-card">
        <div class="flashdrop-product-img">
            <% if (product.getImageUrl() != null && !product.getImageUrl().isEmpty()) { %>
            <img src="<%= request.getContextPath() %>/<%= product.getImageUrl() %>" alt="<%= product.getProductName() %>" />
            <% } %>
        </div>
        <div class="flashdrop-product-info">
            <h3><%= product.getProductName() %></h3>
            <p class="price"><%= fmt.format(product.getPrice()) %>đ</p>
            <span class="slots">
                🔥 Còn <%= product.getDropQuantity() %> suất giới hạn
            </span>
        </div>
    </div>

    <!-- Cảnh báo -->
    <div class="flashdrop-notice">
        ⚡ Đây là sản phẩm <strong>Flash Drop giới hạn số lượng</strong>.<br>
        Sau khi xác nhận, suất của bạn sẽ được giữ ngay lập tức.<br>
        Vui lòng điền địa chỉ và xác nhận nhanh để không mất suất.
    </div>

    <!-- Form đặt hàng -->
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

        <button type="submit" class="flashdrop-confirm-btn">
            🔥 XÁC NHẬN ĐẶT NGAY — <%= fmt.format(product.getPrice()) %>đ
        </button>
    </form>
</div>

</body>
</html>
