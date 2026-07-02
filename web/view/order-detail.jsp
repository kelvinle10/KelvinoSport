<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.User" %>
<%@ page import="model.Order" %>
<%@ page import="model.OrderDetail" %>
<%@ page import="dao.OrderDAO" %>
<%@ page import="java.util.List" %>
<%@ page import="java.text.DecimalFormat" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    int orderId = -1;
    try { orderId = Integer.parseInt(request.getParameter("orderId")); } catch (Exception e) {}

    OrderDAO orderDao = new OrderDAO();
    Order order = orderId != -1 ? orderDao.getOrderById(orderId) : null;

    // Bảo mật: chỉ cho xem nếu đơn hàng thuộc về chính user đang đăng nhập
    if (order == null || order.getUserId() != user.getUserId()) {
        response.sendRedirect("order-history.jsp");
        return;
    }

    List<OrderDetail> details = orderDao.getOrderDetails(orderId);

    DecimalFormat priceFormat = new DecimalFormat("#,###");
    SimpleDateFormat dateFormat = new SimpleDateFormat("HH:mm dd/MM/yyyy");
%>
<!DOCTYPE html>
<html>
    <head>
        <title>KelvinoSport - Chi tiết đơn hàng #<%= order.getOrderId() %></title>
        <link rel="stylesheet" href="<%= request.getContextPath() %>/assets/css/home.css">
        <link rel="stylesheet" href="<%= request.getContextPath() %>/assets/css/checkout.css">
        <link rel="stylesheet" href="<%= request.getContextPath() %>/assets/css/order.css">
    </head>
    <body>
        <header class="main-header">
            <a href="home.jsp" class="logo">
                <div class="logo-icon"></div>
                Kelvino<span>Sport</span>
            </a>
            <nav class="main-nav">
                <a href="home.jsp">Trang chủ</a>
                <a href="order-history.jsp">Đơn hàng của tôi</a>
            </nav>
        </header>

        <div class="orders-wrapper">
            <h2 class="cart-title">Chi tiết đơn hàng #<%= order.getOrderId() %></h2>

            <div class="order-info-box">
                <div class="info-row"><span>Ngày đặt</span><strong><%= dateFormat.format(order.getOrderDate()) %></strong></div>
                <div class="info-row"><span>Trạng thái</span><strong><span class="status-badge status-<%= order.getStatus().toLowerCase() %>"><%= order.getStatus() %></span></strong></div>
                <div class="info-row"><span>Phương thức thanh toán</span><strong><%= order.getPaymentMethod() %></strong></div>
                <div class="info-row"><span>Địa chỉ giao hàng</span><strong><%= order.getShippingAddress() %></strong></div>
            </div>

            <div class="orders-table">
                <div class="orders-row detail-header-row">
                    <span>Sản phẩm</span>
                    <span>Đơn giá</span>
                    <span>SL</span>
                    <span>Thành tiền</span>
                </div>
                <% for (OrderDetail d : details) { %>
                <div class="orders-row detail-row">
                    <span><%= d.getProductName() %></span>
                    <span><%= priceFormat.format(d.getUnitPrice()) %>đ</span>
                    <span><%= d.getQuantity() %></span>
                    <span><%= priceFormat.format(d.getSubTotal()) %>đ</span>
                </div>
                <% } %>
            </div>

            <div class="summary-total" style="margin-top:14px;">
                <span>Tổng cộng</span>
                <strong><%= priceFormat.format(order.getTotalAmount()) %>đ</strong>
            </div>

            <a href="order-history.jsp" class="continue-btn" style="margin-top:20px;display:inline-block;">← Quay lại danh sách đơn hàng</a>
        </div>
    </body>
</html>
