<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.User,model.Order,dao.OrderDAO,java.text.DecimalFormat,java.text.SimpleDateFormat" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null) { response.sendRedirect("login.jsp"); return; }

    int orderId = -1;
    try { orderId = Integer.parseInt(request.getParameter("orderId")); } catch (Exception e) {}

    OrderDAO orderDao = new OrderDAO();
    Order order = orderId != -1 ? orderDao.getOrderById(orderId) : null;

    if (order == null || order.getUserId() != user.getUserId()) {
        response.sendRedirect("home.jsp"); return;
    }

    DecimalFormat fmt = new DecimalFormat("#,###");
    SimpleDateFormat sdf = new SimpleDateFormat("HH:mm — dd/MM/yyyy");
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <title>Đặt hàng thành công — KelvinoSport</title>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <link rel="stylesheet" href="<%= request.getContextPath() %>/assets/css/home.css" />
    <link rel="stylesheet" href="<%= request.getContextPath() %>/assets/css/checkout.css" />
</head>
<body>

<div class="promo-bar">Cảm ơn bạn đã mua sắm tại KelvinoSport!</div>

<header class="main-header">
    <a href="home.jsp" class="logo">
        <div class="logo-icon"></div>
        Kelvino<span>Sport</span>
    </a>
</header>

<div class="success-wrapper">
    <div class="success-icon">✓</div>
    <h2>Đặt hàng thành công!</h2>
    <p>Cảm ơn bạn đã mua sắm tại KelvinoSport. Chúng tôi sẽ xử lý đơn hàng sớm nhất.</p>

    <div class="order-info-box">
        <div class="info-row"><span>Mã đơn hàng</span><strong>#<%= order.getOrderId() %></strong></div>
        <div class="info-row"><span>Thời gian đặt</span><strong><%= sdf.format(order.getOrderDate()) %></strong></div>
        <div class="info-row"><span>Tổng tiền</span><strong style="color:#e31e24;"><%= fmt.format(order.getTotalAmount()) %>đ</strong></div>
        <div class="info-row"><span>Thanh toán</span><strong><%=
            "COD".equals(order.getPaymentMethod()) ? "Thanh toán khi nhận hàng" :
            "MOMO".equals(order.getPaymentMethod()) ? "Chuyển khoản MOMO" :
            "VNPAY".equals(order.getPaymentMethod()) ? "Thanh toán VNPAY" :
            order.getPaymentMethod()
        %></strong></div>
        <div class="info-row"><span>Trạng thái</span><strong style="color:#4ade80;">Đang xử lý</strong></div>
        <div class="info-row"><span>Giao đến</span><strong><%= order.getShippingAddress() %></strong></div>
    </div>

    <a href="home.jsp" class="continue-btn">← Tiếp tục mua sắm</a>
</div>

</body>
</html>
