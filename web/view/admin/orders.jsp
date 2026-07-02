<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.User,model.Order,dao.OrderDAO,java.util.List" %>
<%@ page import="java.text.DecimalFormat,java.text.SimpleDateFormat" %>
<%
    User currentUser = (User) session.getAttribute("user");
    if (currentUser == null || currentUser.getRoleId() != 1) {
        response.sendRedirect(request.getContextPath() + "/view/login.jsp");
        return;
    }

    OrderDAO dao = new OrderDAO();
    List<Object[]> orders = dao.getAllOrdersWithUser();

    DecimalFormat fmt  = new DecimalFormat("#,###");
    SimpleDateFormat df = new SimpleDateFormat("HH:mm  dd/MM/yyyy");
    String[] statusList = {"Pending","Confirmed","Shipping","Completed","Cancelled"};

    String successMsg = request.getParameter("success");
    String errorMsg   = request.getParameter("error");
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8"/>
    <title>Admin — Quản lý đơn hàng</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/assets/css/admin.css"/>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/assets/css/admincrud.css"/>
    <style>
        .toast{position:fixed;top:20px;right:20px;padding:12px 20px;border-radius:8px;font-size:13px;font-weight:600;z-index:9999;box-shadow:0 8px 24px rgba(0,0,0,.5);animation:toastIn .3s ease,toastOut .4s ease 2.6s forwards;}
        .toast-success{background:#051a0e;border:1px solid rgba(74,222,128,.3);color:#4ade80;}
        .toast-error{background:#1a0505;border:1px solid rgba(227,30,36,.3);color:#f87171;}
        @keyframes toastIn{from{transform:translateX(110%);opacity:0}to{transform:translateX(0);opacity:1}}
        @keyframes toastOut{from{opacity:1}to{opacity:0;pointer-events:none}}

        .order-customer { display:flex; flex-direction:column; gap:2px; }
        .order-customer .name  { font-weight:600; color:#fff; font-size:13px; }
        .order-customer .email { font-size:11px; color:#666; }
        .order-customer .phone { font-size:11px; color:#555; }
        .btn-invoice {
            color: #38bdf8; font-size: 12px; font-weight: 600;
            text-decoration: none; white-space: nowrap;
        }
        .btn-invoice:hover { text-decoration: underline; }

        /* Search bar */
        .orders-toolbar {
            display: flex;
            align-items: center;
            justify-content: space-between;
            margin-bottom: 18px;
            gap: 12px;
            flex-wrap: wrap;
        }
        .search-input {
            background: #1a1a1a;
            border: 1px solid #2a2a2a;
            border-radius: 8px;
            color: #fff;
            padding: 8px 14px;
            font-size: 13px;
            outline: none;
            width: 260px;
            transition: border-color .2s;
        }
        .search-input:focus { border-color: #e31e24; }
        .filter-select {
            background: #1a1a1a;
            border: 1px solid #2a2a2a;
            border-radius: 8px;
            color: #fff;
            padding: 8px 12px;
            font-size: 13px;
            outline: none;
            cursor: pointer;
        }
        .order-count { font-size: 13px; color: #555; }

        /* Fix table không bị tràn */
        .admin-table-box { overflow-x: auto; }
        .admin-table-box table { min-width: 900px; table-layout: fixed; }
        .admin-table-box table th:nth-child(1) { width: 70px; }
        .admin-table-box table th:nth-child(2) { width: 180px; }
        .admin-table-box table th:nth-child(3) { width: 130px; }
        .admin-table-box table th:nth-child(4) { width: 110px; }
        .admin-table-box table th:nth-child(5) { width: 70px; }
        .admin-table-box table th:nth-child(6) { width: 140px; }
        .admin-table-box table th:nth-child(7) { width: 100px; }
        .admin-table-box table th:nth-child(8) { width: 190px; }

        .inline-form { display:flex; gap:5px; align-items:center; flex-wrap:nowrap; }
        .status-select { max-width: 110px; }
        .btn-update { white-space: nowrap; flex-shrink: 0; }
    </style>
</head>
<body>

<% if (successMsg != null && !successMsg.isEmpty()) { %>
<div class="toast toast-success">✓ <%= successMsg %></div>
<% } else if (errorMsg != null && !errorMsg.isEmpty()) { %>
<div class="toast toast-error">✕ <%= errorMsg %></div>
<% } %>

<div class="admin-topbar">
    <a href="dashboard.jsp" class="logo">Kelvino<span>Sport</span> <small>Admin</small></a>
    <div class="right">
        <%= currentUser.getFullName() %>
        <a href="<%= request.getContextPath() %>/LogoutServlet">Đăng xuất</a>
    </div>
</div>

<div class="admin-layout">
    <aside class="admin-sidebar">
        <a href="dashboard.jsp">Dashboard</a>
        <a href="products.jsp">Quản lý sản phẩm</a>
        <a href="brands.jsp">Quản lý hãng</a>
        <a href="categories.jsp">Quản lý danh mục</a>
        <a href="orders.jsp" class="active">Quản lý đơn hàng</a>
        <a href="users.jsp">Quản lý người dùng</a>
    </aside>

    <main class="admin-content">
        <h2>Quản lý đơn hàng
            <span style="font-size:13px;color:#555;font-weight:400;text-transform:none;letter-spacing:0;">
                (<%= orders.size() %> đơn)
            </span>
        </h2>

        <!-- Toolbar: tìm kiếm + lọc trạng thái -->
        <div class="orders-toolbar">
            <input type="text" id="searchInput" class="search-input"
                   placeholder="Tìm tên khách, email, mã đơn..."
                   oninput="filterOrders()" />
            <select id="statusFilter" class="filter-select" onchange="filterOrders()">
                <option value="">Tất cả trạng thái</option>
                <% for (String s : statusList) { %>
                <option value="<%= s %>"><%= s %></option>
                <% } %>
            </select>
            <span class="order-count" id="orderCount"><%= orders.size() %> kết quả</span>
        </div>

        <div class="admin-table-box">
            <table id="ordersTable">
                <thead>
                    <tr>
                        <th>Mã đơn</th>
                        <th>Khách hàng</th>
                        <th>Ngày đặt</th>
                        <th>Tổng tiền</th>
                        <th>Thanh toán</th>
                        <th>Địa chỉ</th>
                        <th>Trạng thái</th>
                        <th>Hành động</th>
                    </tr>
                </thead>
                <tbody>
                    <% for (Object[] row : orders) {
                        Order o        = (Order) row[0];
                        String name    = (String) row[1];
                        String email   = (String) row[2];
                        String phone   = (String) row[3];
                    %>
                    <tr data-name="<%= name.toLowerCase() %>"
                        data-email="<%= email.toLowerCase() %>"
                        data-orderid="<%= o.getOrderId() %>"
                        data-status="<%= o.getStatus() %>">
                        <td><strong style="color:#fff;">#<%= o.getOrderId() %></strong></td>
                        <td>
                            <div class="order-customer">
                                <span class="name"><%= name %></span>
                                <span class="email"><%= email %></span>
                                <% if (phone != null && !phone.isEmpty()) { %>
                                <span class="phone"><%= phone %></span>
                                <% } %>
                            </div>
                        </td>
                        <td style="white-space:nowrap;color:#aaa;font-size:12px;">
                            <%= df.format(o.getOrderDate()) %>
                        </td>
                        <td style="color:#e31e24;font-weight:700;">
                            <%= fmt.format(o.getTotalAmount()) %>đ
                        </td>
                        <td>
                            <span style="font-size:12px;color:#aaa;">
                                <%= "COD".equals(o.getPaymentMethod()) ? "COD" :
                                    "MOMO".equals(o.getPaymentMethod()) ? "MOMO" :
                                    "VNPAY".equals(o.getPaymentMethod()) ? "VNPAY" :
                                    o.getPaymentMethod() %>
                            </span>
                        </td>
                        <td style="font-size:12px;color:#777;max-width:160px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;"
                            title="<%= o.getShippingAddress() %>">
                            <%= o.getShippingAddress() %>
                        </td>
                        <td>
                            <span class="status-badge status-<%= o.getStatus().toLowerCase() %>">
                                <%= o.getStatus() %>
                            </span>
                        </td>
                        <td>
                            <div class="action-col" style="flex-direction:column;gap:6px;align-items:flex-start;">
                                <!-- Xem hóa đơn -->
                                <a href="order-invoice.jsp?orderId=<%= o.getOrderId() %>"
                                   class="btn-invoice">📄 Hóa đơn</a>
                                <!-- Cập nhật trạng thái -->
                                <form action="<%= request.getContextPath() %>/AdminOrderServlet"
                                      method="post" class="inline-form">
                                    <input type="hidden" name="orderId" value="<%= o.getOrderId() %>"/>
                                    <select name="status" class="status-select">
                                        <% for (String s : statusList) { %>
                                        <option value="<%= s %>" <%= o.getStatus().equals(s)?"selected":"" %>>
                                            <%= s %>
                                        </option>
                                        <% } %>
                                    </select>
                                    <button type="submit" class="btn-update">Lưu</button>
                                </form>
                            </div>
                        </td>
                    </tr>
                    <% } %>
                </tbody>
            </table>
        </div>
    </main>
</div>

<script>
function filterOrders() {
    var q      = document.getElementById('searchInput').value.toLowerCase();
    var status = document.getElementById('statusFilter').value;
    var rows   = document.querySelectorAll('#ordersTable tbody tr');
    var count  = 0;
    rows.forEach(function(row) {
        var matchQ = !q
            || row.dataset.name.includes(q)
            || row.dataset.email.includes(q)
            || ('#' + row.dataset.orderid).includes(q);
        var matchS = !status || row.dataset.status === status;
        var show   = matchQ && matchS;
        row.style.display = show ? '' : 'none';
        if (show) count++;
    });
    document.getElementById('orderCount').textContent = count + ' kết quả';
}
</script>

</body>
</html>
