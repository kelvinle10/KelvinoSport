<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.User,model.CartItem,dao.CartDAO,java.util.List,java.text.DecimalFormat" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null) { response.sendRedirect("login.jsp"); return; }

    CartDAO cartDao = new CartDAO();
    int cartId = cartDao.getOrCreateCartId(user.getUserId());
    List<CartItem> cartItems = cartDao.getCartItems(cartId);
    int cartCount = 0; double cartTotal = 0;
    for (CartItem ci : cartItems) { cartCount += ci.getQuantity(); cartTotal += ci.getSubTotal(); }
    DecimalFormat fmt = new DecimalFormat("#,###");
%>
<!DOCTYPE html>
<html lang="vi">
    <head>
        <title>Giỏ hàng — KelvinoSport</title>
        <meta charset="UTF-8" />
        <meta name="viewport" content="width=device-width, initial-scale=1.0" />
        <link rel="stylesheet" href="<%= request.getContextPath() %>/assets/css/home.css" />
        <link rel="stylesheet" href="<%= request.getContextPath() %>/assets/css/cart.css" />
    </head>
    <body>

        <div class="promo-bar">Miễn phí vận chuyển cho đơn hàng từ 990.000đ</div>

        <header class="main-header">
            <a href="home.jsp" class="logo">
                <div class="logo-icon"></div>
                Kelvino<span>Sport</span>
            </a>
            <nav class="main-nav">
                <a href="home.jsp">Trang chủ</a>
                <a href="home.jsp">Sản phẩm</a>
            </nav>
            <div class="header-icons">
                <span class="user-greeting">Xin chào, <%= user.getFullName().split(" ")[user.getFullName().split(" ").length - 1] %></span>
                <a href="cart.jsp" class="cart-icon">
                    <svg viewBox="0 0 24 24" width="22" height="22" fill="none" stroke="currentColor" stroke-width="2"><circle cx="9" cy="21" r="1"/><circle cx="20" cy="21" r="1"/><path d="M1 1h4l2.7 13.4a2 2 0 002 1.6h9.7a2 2 0 002-1.6L23 6H6"/></svg>
                    <% if (cartCount > 0) { %><span class="badge"><%= cartCount %></span><% } %>
                </a>
                <a href="<%= request.getContextPath() %>/LogoutServlet" class="logout-link">Đăng xuất</a>
            </div>
        </header>

        <div class="cart-wrapper">
            <h2 class="cart-title">Giỏ hàng của bạn</h2>

            <% if (cartItems.isEmpty()) { %>
            <div class="cart-empty">
                <p>Giỏ hàng của bạn đang trống.</p>
                <a href="home.jsp" class="continue-btn">← Tiếp tục mua sắm</a>
            </div>
            <% } else { %>

            <div class="cart-table">
                <div class="cart-row cart-header-row">
                    <span class="col-product">Sản phẩm</span>
                    <span class="col-price">Đơn giá</span>
                    <span class="col-qty">Số lượng</span>
                    <span class="col-subtotal">Thành tiền</span>
                    <span class="col-action"></span>
                </div>

                <% for (CartItem ci : cartItems) { %>
                <div class="cart-row">
                    <div class="col-product">
                        <div class="cart-img">
                            <% if (ci.getImageUrl() != null && !ci.getImageUrl().trim().isEmpty()) { %>
                            <img src="<%= request.getContextPath() %>/<%= ci.getImageUrl() %>" alt="<%= ci.getProductName() %>">
                            <% } else { %><div class="no-image">SP</div><% } %>
                        </div>
                        <span class="cart-name"><%= ci.getProductName() %></span>
                    </div>

                    <span class="col-price"><%= fmt.format(ci.getPrice()) %>đ</span>

                    <span class="col-qty">
                        <form action="<%= request.getContextPath() %>/CartServlet" method="post" class="qty-form">
                            <input type="hidden" name="action" value="update" />
                            <input type="hidden" name="cartItemId" value="<%= ci.getCartItemId() %>" />
                            <input type="number" name="quantity" min="1" value="<%= ci.getQuantity() %>" />
                            <button type="submit">Cập nhật</button>
                        </form>
                    </span>

                    <span class="col-subtotal"><%= fmt.format(ci.getSubTotal()) %>đ</span>

                    <span class="col-action">
                        <form action="<%= request.getContextPath() %>/CartServlet" method="post">
                            <input type="hidden" name="action" value="remove" />
                            <input type="hidden" name="cartItemId" value="<%= ci.getCartItemId() %>" />
                            <button type="submit" class="remove-btn" title="Xóa">✕</button>
                        </form>
                    </span>
                </div>
                <% } %>
            </div>

            <div class="cart-summary">
                <div class="summary-row">
                    <span>Tổng cộng (<%= cartCount %> sản phẩm):</span>
                    <strong><%= fmt.format(cartTotal) %>đ</strong>
                </div>
                <div class="cart-actions">
                    <a href="home.jsp" class="continue-btn">← Mua thêm</a>
                    <a href="checkout.jsp" class="checkout-btn">Thanh toán →</a>
                </div>
            </div>

            <% } %>
        </div>

    </body>
</html>
