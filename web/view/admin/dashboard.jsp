<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.User" %>
<%@ page import="model.Order" %>
<%@ page import="dao.OrderDAO" %>
<%@ page import="dao.ProductDAO" %>
<%@ page import="dao.UserDAO" %>
<%@ page import="java.util.List" %>
<%@ page import="java.text.DecimalFormat" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.util.Calendar" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null || user.getRoleId() != 1) {
        response.sendRedirect(request.getContextPath() + "/view/login.jsp");
        return;
    }

    int year = Calendar.getInstance().get(Calendar.YEAR);
    try { year = Integer.parseInt(request.getParameter("year")); } catch (Exception e) {}

    OrderDAO orderDao = new OrderDAO();
    ProductDAO productDao = new ProductDAO();
    UserDAO userDao = new UserDAO();

    double totalRevenue = orderDao.getTotalRevenue();
    int totalOrders = orderDao.getTotalOrderCount();
    int totalProducts = productDao.countActiveProducts();
    int totalCustomers = userDao.countCustomers();

    List<Object[]> monthlyRevenue = orderDao.getMonthlyRevenue(year);
    List<Order> recentOrders = orderDao.getAllOrders();

    // Tạo mảng 12 tháng, điền doanh thu tương ứng (tháng không có đơn = 0)
    double[] revenueByMonth = new double[12];
    double maxRevenue = 1;
    for (Object[] row : monthlyRevenue) {
        int month = (int) row[0];
        double rev = (double) row[1];
        revenueByMonth[month - 1] = rev;
        if (rev > maxRevenue) maxRevenue = rev;
    }

    DecimalFormat priceFormat = new DecimalFormat("#,###");
    SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/yyyy");
    String[] monthNames = {"T1","T2","T3","T4","T5","T6","T7","T8","T9","T10","T11","T12"};
%>
<!DOCTYPE html>
<html>
    <head>
        <title>KelvinoSport Admin - Dashboard</title>
        <link rel="stylesheet" href="<%= request.getContextPath() %>/assets/css/admin.css">
    </head>
    <body>

        <div class="admin-topbar">
            <a href="dashboard.jsp" class="logo">Kelvino<span>Sport</span> <small style="color:#aaa;font-size:12px;font-weight:400;">Admin</small></a>
            <div class="right">
                Xin chào, <%= user.getFullName() %>
                <a href="<%= request.getContextPath() %>/LogoutServlet">Đăng xuất</a>
            </div>
        </div>

        <div class="admin-layout">
            <aside class="admin-sidebar">
                <a href="dashboard.jsp" class="active">Dashboard</a>
                <a href="products.jsp">Quản lý sản phẩm</a>
                <a href="brands.jsp">Quản lý hãng</a>
                <a href="categories.jsp">Quản lý danh mục</a>
                <a href="orders.jsp">Quản lý đơn hàng</a>
                <a href="users.jsp">Quản lý người dùng</a>
            </aside>

            <main class="admin-content">
                <h2>Dashboard</h2>

                <!-- Stat cards -->
                <div class="stat-grid">
                    <div class="stat-card revenue">
                        <div class="stat-label">Tổng doanh thu</div>
                        <div class="stat-value"><%= priceFormat.format(totalRevenue) %>đ</div>
                    </div>
                    <div class="stat-card orders">
                        <div class="stat-label">Tổng đơn hàng</div>
                        <div class="stat-value"><%= totalOrders %></div>
                    </div>
                    <div class="stat-card products">
                        <div class="stat-label">Sản phẩm đang bán</div>
                        <div class="stat-value"><%= totalProducts %></div>
                    </div>
                    <div class="stat-card customers">
                        <div class="stat-label">Khách hàng</div>
                        <div class="stat-value"><%= totalCustomers %></div>
                    </div>
                </div>

                <!-- Biểu đồ doanh thu theo tháng -->
                <div class="chart-box">
                    <div style="display:flex;justify-content:space-between;align-items:center;">
                        <h3>Doanh thu theo tháng <%= year %></h3>
                        <form action="dashboard.jsp" method="get" style="display:flex;gap:8px;align-items:center;">
                            <select name="year" style="background:#1f1f1f;border:1px solid #2a2a2a;color:#fff;padding:6px 10px;border-radius:4px;font-size:13px;">
                                <% for (int y = Calendar.getInstance().get(Calendar.YEAR); y >= 2023; y--) { %>
                                <option value="<%= y %>" <%= y == year ? "selected" : "" %>><%= y %></option>
                                <% } %>
                            </select>
                            <button type="submit" style="background:#e31e24;border:none;color:#fff;padding:6px 12px;border-radius:4px;cursor:pointer;font-size:13px;">Xem</button>
                        </form>
                    </div>
                    <div class="bar-chart">
                        <% for (int i = 0; i < 12; i++) {
                            int heightPx = (int) (revenueByMonth[i] / maxRevenue * 160);
                            if (heightPx < 2) heightPx = 2;
                        %>
                        <div class="bar-col" title="<%= monthNames[i] %>: <%= priceFormat.format(revenueByMonth[i]) %>đ">
                            <div class="bar" style="height:<%= heightPx %>px;"></div>
                            <span class="bar-label"><%= monthNames[i] %></span>
                        </div>
                        <% } %>
                    </div>
                </div>

                <!-- 10 đơn hàng gần nhất -->
                <div class="table-section-header">
                    <h3>Đơn hàng gần đây</h3>
                    <a href="orders.jsp" class="section-link">Xem tất cả →</a>
                </div>
                <div class="admin-table-box">
                    <table>
                        <thead>
                            <tr>
                                <th>Mã đơn</th>
                                <th>Người đặt</th>
                                <th>Ngày đặt</th>
                                <th>Tổng tiền</th>
                                <th>Trạng thái</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% int count = 0;
                               for (Order o : recentOrders) {
                                   if (count++ >= 10) break; %>
                            <tr>
                                <td>#<%= o.getOrderId() %></td>
                                <td><%= o.getUserId() %></td>
                                <td><%= dateFormat.format(o.getOrderDate()) %></td>
                                <td><%= priceFormat.format(o.getTotalAmount()) %>đ</td>
                                <td><span class="status-badge status-<%= o.getStatus().toLowerCase() %>"><%= o.getStatus() %></span></td>
                            </tr>
                            <% } %>
                        </tbody>
                    </table>
                </div>
            </main>
        </div>
    </body>
</html>
