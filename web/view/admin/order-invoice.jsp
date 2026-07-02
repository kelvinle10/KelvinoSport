<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.User,model.Order,model.OrderDetail,dao.OrderDAO,dao.UserDAO" %>
<%@ page import="java.util.List,java.text.DecimalFormat,java.text.SimpleDateFormat" %>
<%
    User currentUser = (User) session.getAttribute("user");
    if (currentUser == null || currentUser.getRoleId() != 1) {
        response.sendRedirect(request.getContextPath() + "/view/login.jsp");
        return;
    }

    int orderId = -1;
    try { orderId = Integer.parseInt(request.getParameter("orderId")); } catch (Exception ignored) {}

    OrderDAO orderDao = new OrderDAO();
    Order order = orderId != -1 ? orderDao.getOrderById(orderId) : null;
    if (order == null) { response.sendRedirect("orders.jsp"); return; }

    UserDAO userDao = new UserDAO();
    User customer   = userDao.getUserById(order.getUserId());
    List<OrderDetail> details = orderDao.getOrderDetails(orderId);

    DecimalFormat fmt = new DecimalFormat("#,###");
    SimpleDateFormat df = new SimpleDateFormat("HH:mm  dd/MM/yyyy");
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8"/>
    <title>Hóa đơn #<%= order.getOrderId() %> — KelvinoSport Admin</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/assets/css/admin.css"/>
    <style>
        .invoice-wrapper {
            max-width: 820px;
            margin: 36px auto;
            padding: 0 24px 40px;
        }
        .invoice-topbar {
            display: flex;
            align-items: center;
            justify-content: space-between;
            margin-bottom: 32px;
            flex-wrap: wrap;
            gap: 12px;
        }
        .invoice-card {
            background: #141414;
            border: 1px solid #1e1e1e;
            border-radius: 14px;
            padding: 32px;
        }

        /* Header hóa đơn */
        .inv-header {
            display: flex;
            justify-content: space-between;
            align-items: flex-start;
            margin-bottom: 32px;
            flex-wrap: wrap;
            gap: 20px;
        }
        .inv-logo {
            font-family: 'Bebas Neue', sans-serif;
            font-size: 28px;
            letter-spacing: 2px;
            color: #fff;
        }
        .inv-logo span { color: #e31e24; }
        .inv-logo p { font-size: 12px; color: #555; margin: 4px 0 0; font-family: inherit; font-weight: 400; letter-spacing: 0; }

        .inv-meta { text-align: right; }
        .inv-meta .inv-num {
            font-size: 22px;
            font-weight: 800;
            color: #fff;
            margin-bottom: 6px;
        }
        .inv-meta .inv-date { font-size: 13px; color: #666; }
        .inv-meta .status-badge { margin-top: 8px; display: inline-block; }

        /* Info grid */
        .inv-info-grid {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 24px;
            margin-bottom: 28px;
            padding-bottom: 28px;
            border-bottom: 1px solid #1e1e1e;
        }
        .inv-info-box h5 {
            font-size: 11px;
            font-weight: 700;
            color: #555;
            letter-spacing: 1.5px;
            text-transform: uppercase;
            margin: 0 0 10px;
        }
        .inv-info-box p {
            font-size: 13px;
            color: #ccc;
            margin: 0 0 4px;
            line-height: 1.6;
        }
        .inv-info-box strong { color: #fff; }

        /* Items table */
        .inv-table {
            width: 100%;
            border-collapse: collapse;
            margin-bottom: 24px;
        }
        .inv-table thead tr {
            background: #111;
            border-bottom: 1px solid #1e1e1e;
        }
        .inv-table th {
            padding: 10px 14px;
            text-align: left;
            font-size: 11px;
            font-weight: 700;
            color: #555;
            text-transform: uppercase;
            letter-spacing: 0.8px;
        }
        .inv-table th:last-child,
        .inv-table td:last-child { text-align: right; }
        .inv-table td {
            padding: 12px 14px;
            font-size: 13px;
            color: #bbb;
            border-bottom: 1px solid #1a1a1a;
        }
        .inv-table td:first-child { color: #fff; font-weight: 600; }
        .inv-table tbody tr:hover td { background: #181818; }

        /* Total */
        .inv-total {
            display: flex;
            flex-direction: column;
            align-items: flex-end;
            gap: 8px;
            padding-top: 16px;
            border-top: 1px solid #1e1e1e;
        }
        .inv-total-row {
            display: flex;
            gap: 48px;
            align-items: center;
            font-size: 13px;
            color: #888;
        }
        .inv-total-row.grand {
            font-size: 18px;
            font-weight: 800;
            color: #fff;
            border-top: 1px solid #2a2a2a;
            padding-top: 10px;
            margin-top: 4px;
        }
        .inv-total-row.grand span:last-child { color: #e31e24; }

        /* Buttons */
        .btn-back {
            display: inline-flex; align-items: center; gap: 6px;
            background: #1a1a1a; border: 1px solid #2a2a2a; color: #ccc;
            padding: 9px 18px; border-radius: 8px; font-size: 13px;
            font-weight: 600; text-decoration: none; transition: background .2s;
        }
        .btn-back:hover { background: #2a2a2a; color: #fff; }
        .btn-print {
            display: inline-flex; align-items: center; gap: 6px;
            background: #e31e24; border: none; color: #fff;
            padding: 9px 18px; border-radius: 8px; font-size: 13px;
            font-weight: 700; cursor: pointer; transition: background .2s;
        }
        .btn-print:hover { background: #c2161b; }

        /* Watermark trạng thái */
        .inv-stamp {
            position: absolute;
            top: 32px; right: 32px;
            font-size: 40px;
            font-weight: 900;
            text-transform: uppercase;
            letter-spacing: 3px;
            opacity: .06;
            pointer-events: none;
            transform: rotate(-20deg);
        }

        @media print {
            .invoice-topbar, .admin-topbar { display: none !important; }
            body { background: #fff !important; color: #000 !important; }
            .invoice-card { border: 1px solid #ddd !important; background: #fff !important; color: #000 !important; }
        }
    </style>
</head>
<body>

<div class="admin-topbar">
    <a href="dashboard.jsp" class="logo">Kelvino<span>Sport</span> <small>Admin</small></a>
    <div class="right">
        <%= currentUser.getFullName() %>
        <a href="<%= request.getContextPath() %>/LogoutServlet">Đăng xuất</a>
    </div>
</div>

<div class="invoice-wrapper">
    <!-- Toolbar -->
    <div class="invoice-topbar">
        <a href="orders.jsp" class="btn-back">← Quay lại danh sách</a>
        <button class="btn-print" onclick="window.print()">🖨 In hóa đơn</button>
    </div>

    <!-- Hóa đơn -->
    <div class="invoice-card" style="position:relative;">
        <div class="inv-stamp"><%= order.getStatus() %></div>

        <!-- Header -->
        <div class="inv-header">
            <div class="inv-logo">
                Kelvino<span>Sport</span>
                <p>Cửa hàng thể thao chính hãng</p>
            </div>
            <div class="inv-meta">
                <div class="inv-num">HÓA ĐƠN #<%= order.getOrderId() %></div>
                <div class="inv-date">Ngày đặt: <%= df.format(order.getOrderDate()) %></div>
                <span class="status-badge status-<%= order.getStatus().toLowerCase() %>">
                    <%= order.getStatus() %>
                </span>
            </div>
        </div>

        <!-- Thông tin khách + giao hàng -->
        <div class="inv-info-grid">
            <div class="inv-info-box">
                <h5>Thông tin khách hàng</h5>
                <% if (customer != null) { %>
                <p><strong><%= customer.getFullName() %></strong></p>
                <p><%= customer.getEmail() %></p>
                <% if (customer.getPhone() != null && !customer.getPhone().isEmpty()) { %>
                <p><%= customer.getPhone() %></p>
                <% } %>
                <% } %>
                <p style="color:#555;font-size:11px;margin-top:6px;">ID: #<%= order.getUserId() %></p>
            </div>
            <div class="inv-info-box">
                <h5>Thông tin giao hàng</h5>
                <p><strong>Địa chỉ:</strong></p>
                <p><%= order.getShippingAddress() %></p>
                <p style="margin-top:8px;"><strong>Thanh toán:</strong>
                    <%= "COD".equals(order.getPaymentMethod()) ? "Thanh toán khi nhận hàng (COD)" :
                        "MOMO".equals(order.getPaymentMethod()) ? "Chuyển khoản MOMO" :
                        "VNPAY".equals(order.getPaymentMethod()) ? "Thanh toán VNPAY" :
                        order.getPaymentMethod() %>
                </p>
            </div>
        </div>

        <!-- Danh sách sản phẩm -->
        <table class="inv-table">
            <thead>
                <tr>
                    <th style="width:40%;">Sản phẩm</th>
                    <th>Đơn giá</th>
                    <th>Số lượng</th>
                    <th>Thành tiền</th>
                </tr>
            </thead>
            <tbody>
                <% double subtotal = 0;
                   for (OrderDetail d : details) {
                       double lineTotal = d.getUnitPrice() * d.getQuantity();
                       subtotal += lineTotal;
                %>
                <tr>
                    <td><%= d.getProductName() %></td>
                    <td><%= fmt.format(d.getUnitPrice()) %>đ</td>
                    <td style="text-align:center;"><%= d.getQuantity() %></td>
                    <td><%= fmt.format(lineTotal) %>đ</td>
                </tr>
                <% } %>
            </tbody>
        </table>

        <!-- Tổng -->
        <div class="inv-total">
            <%
                final double INV_THRESHOLD = 990000;
                final double INV_SHIP_FEE  = 30000;
                // Tính lại phí ship từ subtotal (tránh lỗi với đơn cũ)
                double calcShip = subtotal >= INV_THRESHOLD ? 0 : INV_SHIP_FEE;
                // Nếu totalAmount > subtotal thì đã có phí ship trong DB → dùng DB
                double actualShip = (order.getTotalAmount() - subtotal) > 1 
                                    ? (order.getTotalAmount() - subtotal) 
                                    : calcShip;
                double displayTotal = subtotal + actualShip;
            %>
            <div class="inv-total-row">
                <span>Tạm tính</span>
                <span><%= fmt.format(subtotal) %>đ</span>
            </div>
            <div class="inv-total-row">
                <span>Phí vận chuyển
                    <% if (subtotal >= INV_THRESHOLD) { %>
                    <span style="font-size:11px;background:rgba(74,222,128,.12);color:#4ade80;padding:2px 6px;border-radius:4px;margin-left:4px;">Miễn phí</span>
                    <% } %>
                </span>
                <% if (actualShip > 0) { %>
                <span style="color:#f0b429;"><%= fmt.format(actualShip) %>đ</span>
                <% } else { %>
                <span style="color:#4ade80;">0đ</span>
                <% } %>
            </div>
            <div class="inv-total-row grand">
                <span>Tổng cộng</span>
                <span><%= fmt.format(displayTotal) %>đ</span>
            </div>
        </div>
    </div>
</div>

</body>
</html>
