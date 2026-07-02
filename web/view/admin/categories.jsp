<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.User, model.Category, dao.CategoryDAO, java.util.List" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null || user.getRoleId() != 1) {
        response.sendRedirect(request.getContextPath() + "/view/login.jsp");
        return;
    }
    CategoryDAO dao = new CategoryDAO();
    List<Category> categories = dao.getAllCategories();

    int editId = -1;
    try { editId = Integer.parseInt(request.getParameter("editId")); } catch (Exception e) {}
    Category editCat = editId != -1 ? dao.getCategoryById(editId) : null;

    String successMsg = request.getParameter("success");
    String errorMsg   = request.getParameter("error");
%>
<!DOCTYPE html>
<html>
    <head>
        <title>Admin - Quản lý danh mục</title>
        <link rel="stylesheet" href="<%= request.getContextPath() %>/assets/css/admin.css">
        <link rel="stylesheet" href="<%= request.getContextPath() %>/assets/css/admincrud.css">
        <style>
            .toast { position:fixed;top:20px;right:20px;padding:12px 20px;border-radius:8px;font-size:13px;font-weight:600;z-index:999;box-shadow:0 8px 24px rgba(0,0,0,.4);animation:slideIn .3s ease,fadeOut .4s ease 2.6s forwards; }
            .toast-success { background:#051a0e;border:1px solid rgba(74,222,128,.3);color:#4ade80; }
            .toast-error   { background:#1a0505;border:1px solid rgba(227,30,36,.3);color:#f87171; }
            @keyframes slideIn { from{transform:translateX(120%);opacity:0}to{transform:translateX(0);opacity:1} }
            @keyframes fadeOut { from{opacity:1}to{opacity:0;pointer-events:none} }
        </style>
    </head>
    <body>
        <% if (successMsg != null && !successMsg.isEmpty()) { %>
        <div class="toast toast-success">✓ <%= successMsg %></div>
        <% } else if (errorMsg != null && !errorMsg.isEmpty()) { %>
        <div class="toast toast-error">✕ <%= errorMsg %></div>
        <% } %>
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
                <a href="categories.jsp" class="active">Quản lý danh mục</a>
                <a href="orders.jsp">Quản lý đơn hàng</a>
                <a href="users.jsp">Quản lý người dùng</a>
            </aside>

            <main class="admin-content">
                <h2>Quản lý danh mục</h2>

                <div class="crud-form-box">
                    <h4><%= editCat != null ? "Sửa danh mục" : "Thêm danh mục mới" %></h4>
                    <form action="<%= request.getContextPath() %>/AdminCategoryServlet" method="post">
                        <input type="hidden" name="action" value="<%= editCat != null ? "update" : "insert" %>">
                        <% if (editCat != null) { %>
                        <input type="hidden" name="categoryId" value="<%= editCat.getCategoryId() %>">
                        <% } %>
                        <div class="form-row">
                            <div class="form-group">
                                <label>Tên danh mục</label>
                                <input type="text" name="categoryName" required value="<%= editCat != null ? editCat.getCategoryName() : "" %>">
                            </div>
                            <div class="form-group">
                                <label>Mô tả</label>
                                <input type="text" name="description" value="<%= editCat != null && editCat.getDescription() != null ? editCat.getDescription() : "" %>">
                            </div>
                        </div>
                        <div class="form-actions">
                            <button type="submit" class="btn-primary"><%= editCat != null ? "Cập nhật" : "Thêm mới" %></button>
                            <% if (editCat != null) { %>
                            <a href="categories.jsp" class="btn-secondary">Hủy</a>
                            <% } %>
                        </div>
                    </form>
                </div>

                <div class="admin-table-box">
                    <table>
                        <thead>
                            <tr><th>#</th><th>Tên danh mục</th><th>Mô tả</th><th>Trạng thái</th><th>Hành động</th></tr>
                        </thead>
                        <tbody>
                            <% for (Category c : categories) { %>
                            <tr>
                                <td><%= c.getCategoryId() %></td>
                                <td><%= c.getCategoryName() %></td>
                                <td><%= c.getDescription() != null ? c.getDescription() : "-" %></td>
                                <td><span class="badge-status <%= c.isStatus() ? "active" : "inactive" %>"><%= c.isStatus() ? "Đang hiện" : "Đã ẩn" %></span></td>
                                <td class="action-col">
                                    <a href="categories.jsp?editId=<%= c.getCategoryId() %>" class="btn-edit">Sửa</a>
                                    <form action="<%= request.getContextPath() %>/AdminCategoryServlet" method="post" style="display:inline;">
                                        <input type="hidden" name="action" value="toggleStatus">
                                        <input type="hidden" name="categoryId" value="<%= c.getCategoryId() %>">
                                        <input type="hidden" name="currentStatus" value="<%= c.isStatus() %>">
                                        <button type="submit" class="<%= c.isStatus() ? "btn-hide" : "btn-show" %>">
                                            <%= c.isStatus() ? "Ẩn" : "Hiện" %>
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
