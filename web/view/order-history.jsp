<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.User" %>
<%@ page import="model.Order" %>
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

    OrderDAO orderDao = new OrderDAO();
    List<Order> orders = orderDao.getOrdersByUserId(user.getUserId());

    DecimalFormat priceFormat = new DecimalFormat("#,###");
    SimpleDateFormat dateFormat = new SimpleDateFormat("HH:mm dd/MM/yyyy");
%>
<!DOCTYPE html>
<html>
    <head>
        <title>KelvinoSport - Đơn hàng của tôi</title>
        <link rel="stylesheet" href="<%= request.getContextPath() %>/assets/css/home.css">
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
                <a href="order-history.jsp" class="active">Đơn hàng của tôi</a>
            </nav>
            <div class="header-icons">
                <span class="user-greeting">Xin chào, <%= user.getFullName() %></span>
                <a href="<%= request.getContextPath() %>/LogoutServlet" class="logout-link">Đăng xuất</a>
            </div>
        </header>

        <div class="orders-wrapper">
            <h2 class="cart-title">Đơn hàng của tôi</h2>

            <% if (orders.isEmpty()) { %>
            <div class="cart-empty">
                <p>Bạn chưa có đơn hàng nào.</p>
                <a href="home.jsp" class="continue-btn">Mua sắm ngay</a>
            </div>
            <% } else { %>
            <div class="orders-table">
                <div class="orders-row orders-header-row">
                    <span>Mã đơn</span>
                    <span>Ngày đặt</span>
                    <span>Tổng tiền</span>
                    <span>Trạng thái</span>
                    <span></span>
                </div>
                <% for (Order o : orders) { %>
                <div class="orders-row">
                    <span>#<%= o.getOrderId() %></span>
                    <span><%= dateFormat.format(o.getOrderDate()) %></span>
                    <span><%= priceFormat.format(o.getTotalAmount()) %>đ</span>
                    <span><span class="status-badge status-<%= o.getStatus().toLowerCase() %>"><%= o.getStatus() %></span></span>
                    <span><a href="order-detail.jsp?orderId=<%= o.getOrderId() %>" class="view-detail-link">Xem chi tiết</a></span>
                </div>
                <% } %>
            </div>
            <% } %>
        </div>
    </body>
</html>
