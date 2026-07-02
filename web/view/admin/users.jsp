<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.User, dao.UserDAO, java.util.List" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null || user.getRoleId() != 1) {
        response.sendRedirect(request.getContextPath() + "/view/login.jsp");
        return;
    }

    UserDAO dao = new UserDAO();
    List<User> customers = dao.getAllCustomers();
    SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/yyyy");
%>
<!DOCTYPE html>
<html>
    <head>
        <title>Admin - Quản lý người dùng</title>
        <link rel="stylesheet" href="<%= request.getContextPath() %>/assets/css/admin.css">
        <link rel="stylesheet" href="<%= request.getContextPath() %>/assets/css/admincrud.css">
    </head>
    <body>
        <div class="admin-topbar">
            <a href="dashboard.jsp" class="logo">Kelvino<span>Sport</span> <small>Admin</small></a>
            <div class="right">
                <%= user.getFullName() %>
                <a href="<%= request.getContextPath() %>/LogoutServlet">Đăng xuất</a>
            </div>
        </div>
        <div class="admin-layout">
            <aside class="admin-sidebar">
                <a href="dashboard.jsp">Dashboard</a>
                <a href="products.jsp">Quản lý sản phẩm</a>
                <a href="brands.jsp">Quản lý hãng</a>
                <a href="categories.jsp">Quản lý danh mục</a>
                <a href="orders.jsp">Quản lý đơn hàng</a>
                <a href="users.jsp" class="active">Quản lý người dùng</a>
            </aside>

            <main class="admin-content">
                <h2>Quản lý người dùng</h2>

                <div class="admin-table-box">
                    <table>
                        <thead>
                            <tr>
                                <th>#</th>
                                <th>Họ tên</th>
                                <th>Email</th>
                                <th>Điện thoại</th>
                                <th>Ngày đăng ký</th>
                                <th>Đăng nhập</th>
                                <th>Trạng thái</th>
                                <th>Hành động</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% for (User u : customers) { %>
                            <tr>
                                <td><%= u.getUserId() %></td>
                                <td><%= u.getFullName() %></td>
                                <td><%= u.getEmail() %></td>
                                <td><%= u.getPhone() != null ? u.getPhone() : "-" %></td>
                                <td><%= u.getCreatedDate() != null ? dateFormat.format(u.getCreatedDate()) : "-" %></td>
                                <td><%= u.getGoogleId() != null ? "Google" : "Email" %></td>
                                <td><span class="badge-status <%= u.isStatus() ? "active" : "inactive" %>"><%= u.isStatus() ? "Hoạt động" : "Đã khóa" %></span></td>
                                <td>
                                    <form action="<%= request.getContextPath() %>/AdminUserServlet" method="post" style="display:inline;">
                                        <input type="hidden" name="userId" value="<%= u.getUserId() %>">
                                        <input type="hidden" name="currentStatus" value="<%= u.isStatus() %>">
                                        <button type="submit" class="<%= u.isStatus() ? "btn-hide" : "btn-show" %>">
                                            <%= u.isStatus() ? "Khóa" : "Mở khóa" %>
                                        </button>
                                    </form>
                                </td>
                            </tr>
                            <% } %>
                        </tbody>
                    </table>
                </div>
            </main>
        </div>
    </body>
</html>
