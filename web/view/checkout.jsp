<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.User,model.CartItem,dao.CartDAO,dao.OrderDAO,java.util.List,java.text.DecimalFormat" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null) { response.sendRedirect("login.jsp"); return; }

    CartDAO cartDao = new CartDAO();
    int cartId = cartDao.getOrCreateCartId(user.getUserId());
    List<CartItem> cartItems = cartDao.getCartItems(cartId);
    if (cartItems.isEmpty()) { response.sendRedirect("cart.jsp"); return; }

    double cartTotal = 0;
    for (CartItem ci : cartItems) { cartTotal += ci.getSubTotal(); }

    // ── Phí vận chuyển ──
    final double FREE_SHIP_THRESHOLD = 990000;
    final double SHIP_FEE = 30000;

    // ── Hạng thành viên → discount ──
    OrderDAO rankDao = new OrderDAO();
    double totalSpent = rankDao.getTotalSpentByUser(user.getUserId());
    double discountPct = 0;
    String rankLabel = "";
    if (totalSpent >= 5000000) {
        discountPct = 5;
        rankLabel = "💎 Kim Cương";
    }
    // Hạng Bạc+ được freeship
    boolean freeShipByRank = totalSpent >= 500000;

    double shippingFee = (cartTotal >= FREE_SHIP_THRESHOLD || freeShipByRank) ? 0 : SHIP_FEE;
    double discountAmt = cartTotal * discountPct / 100;
    double grandTotal  = cartTotal - discountAmt + shippingFee;

    DecimalFormat fmt = new DecimalFormat("#,###");
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <title>Thanh toán — KelvinoSport</title>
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
        <a href="home.jsp">← Quay lại mua sắm</a>
    </nav>
    <div class="header-icons">
        <span class="user-greeting">Xin chào, <%= user.getFullName().split(" ")[user.getFullName().split(" ").length - 1] %></span>
    </div>
</header>

<div class="checkout-wrapper">
    <h2 class="cart-title">Xác nhận đặt hàng</h2>

    <% if (request.getAttribute("error") != null) { %>
    <div class="checkout-error"><%= request.getAttribute("error") %></div>
    <% } %>

    <div class="checkout-grid">
        <form action="<%= request.getContextPath() %>/OrderServlet" method="post" class="checkout-form">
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

            <button type="submit" class="checkout-btn">ĐẶT HÀNG →</button>
        </form>

        <div class="order-summary-box">
            <h4>Đơn hàng của bạn (<%= cartItems.size() %> sản phẩm)</h4>
            <% for (CartItem ci : cartItems) { %>
            <div class="summary-item">
                <span><%= ci.getProductName() %> <span style="color:#555;">×<%= ci.getQuantity() %></span></span>
                <span><%= fmt.format(ci.getSubTotal()) %>đ</span>
            </div>
            <% } %>
            <div class="summary-item">
                <span style="color:#aaa;">Tạm tính</span>
                <span style="color:#aaa;"><%= fmt.format(cartTotal) %>đ</span>
            </div>
            <% if (discountPct > 0) { %>
            <div class="summary-item">
                <span style="color:#4ade80;">
                    Giảm giá <%= rankLabel %> (<%= (int)discountPct %>%)
                </span>
                <span style="color:#4ade80;">-<%= fmt.format(discountAmt) %>đ</span>
            </div>
            <% } %>
            <div class="summary-item">
                <span style="color:#aaa;">Phí vận chuyển
                    <% if (shippingFee == 0) { %>
                    <span style="font-size:11px;background:rgba(74,222,128,.12);color:#4ade80;padding:2px 6px;border-radius:4px;margin-left:4px;">
                        <%= freeShipByRank ? "Miễn phí (hạng " + rankLabel.split(" ")[1] + ")" : "Miễn phí" %>
                    </span>
                    <% } %>
                </span>
                <% if (shippingFee > 0) { %>
                <span style="color:#f0b429;"><%= fmt.format(shippingFee) %>đ</span>
                <% } else { %>
                <span style="color:#4ade80;">0đ</span>
                <% } %>
            </div>
            <% if (shippingFee > 0) { %>
            <div style="font-size:11px;color:#666;padding:4px 0 8px;border-bottom:1px solid #1a1a1a;">
                Mua thêm <strong style="color:#e31e24;"><%= fmt.format(FREE_SHIP_THRESHOLD - cartTotal) %>đ</strong> để được miễn phí vận chuyển
            </div>
            <% } %>
            <div class="summary-total">
                <span>Tổng thanh toán</span>
                <strong><%= fmt.format(grandTotal) %>đ</strong>
            </div>
        </div>
    </div>
</div>

</body>
</html>
