<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.User" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null) { response.sendRedirect("login.jsp"); return; }
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <title>Thông tin cá nhân — KelvinoSport</title>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <link rel="stylesheet" href="<%= request.getContextPath() %>/assets/css/home.css" />
    <style>
        .profile-wrapper {
            max-width: 720px;
            margin: 0 auto;
            padding: 36px 32px;
        }
        .profile-card {
            background: #141414;
            border: 1px solid #1e1e1e;
            border-radius: 14px;
            overflow: hidden;
        }
        .profile-header {
            background: linear-gradient(135deg, #1a0404 0%, #2a0808 100%);
            padding: 32px 32px 24px;
            display: flex;
            align-items: center;
            gap: 20px;
            border-bottom: 1px solid #1e1e1e;
        }
        .profile-avatar {
            width: 64px;
            height: 64px;
            background: #e31e24;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 26px;
            font-weight: 800;
            color: #fff;
            flex-shrink: 0;
            text-transform: uppercase;
        }
        .profile-meta h3 { color: #fff; font-size: 18px; font-weight: 700; margin: 0 0 4px; }
        .profile-meta span { color: #666; font-size: 13px; }
        .profile-body { padding: 28px 32px; }
        .form-section-title {
            font-size: 11px;
            font-weight: 700;
            color: #555;
            text-transform: uppercase;
            letter-spacing: 1.5px;
            margin: 0 0 18px;
            padding-bottom: 10px;
            border-bottom: 1px solid #1e1e1e;
        }
        .profile-field { margin-bottom: 16px; }
        .profile-field label {
            display: block;
            font-size: 11px;
            font-weight: 700;
            color: #777;
            text-transform: uppercase;
            letter-spacing: 0.5px;
            margin-bottom: 7px;
        }
        .profile-field input {
            width: 100%;
            background: #1a1a1a;
            border: 1px solid #2a2a2a;
            border-radius: 8px;
            color: #fff;
            padding: 11px 14px;
            font-size: 14px;
            font-family: inherit;
            outline: none;
            transition: border-color .2s;
            box-sizing: border-box;
        }
        .profile-field input:focus { border-color: #e31e24; box-shadow: 0 0 0 3px rgba(227,30,36,.12); }
        .profile-field input:disabled { color: #555; cursor: not-allowed; background: #111; }
        .fields-row { display: grid; grid-template-columns: 1fr 1fr; gap: 16px; }
        .profile-actions {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-top: 24px;
            padding-top: 20px;
            border-top: 1px solid #1e1e1e;
            flex-wrap: wrap;
            gap: 12px;
        }
        .btn-save {
            background: #e31e24;
            color: #fff;
            border: none;
            border-radius: 8px;
            padding: 12px 28px;
            font-size: 14px;
            font-weight: 700;
            cursor: pointer;
            transition: background .2s;
        }
        .btn-save:hover { background: #c2161b; }
        .btn-change-pw {
            color: #888;
            font-size: 13px;
            text-decoration: none;
            border: 1px solid #2a2a2a;
            border-radius: 8px;
            padding: 11px 20px;
            transition: color .2s, border-color .2s;
        }
        .btn-change-pw:hover { color: #fff; border-color: #555; }
        .alert-success {
            background: rgba(74,222,128,.1);
            border: 1px solid rgba(74,222,128,.3);
            color: #4ade80;
            border-radius: 8px;
            padding: 11px 14px;
            font-size: 13px;
            margin-bottom: 20px;
        }
        .alert-error {
            background: rgba(227,30,36,.1);
            border: 1px solid rgba(227,30,36,.3);
            color: #ff7a7a;
            border-radius: 8px;
            padding: 11px 14px;
            font-size: 13px;
            margin-bottom: 20px;
        }
        @media (max-width: 640px) {
            .fields-row { grid-template-columns: 1fr; }
            .profile-wrapper { padding: 20px 16px; }
            .profile-body { padding: 20px; }
        }
    </style>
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
        <a href="order-history.jsp">Đơn hàng của tôi</a>
    </nav>
    <div class="header-icons">
        <span class="user-greeting">Xin chào, <%= user.getFullName().split(" ")[user.getFullName().split(" ").length - 1] %></span>
        <a href="<%= request.getContextPath() %>/LogoutServlet" class="logout-link">Đăng xuất</a>
    </div>
</header>

<div class="profile-wrapper">
    <h2 style="color:#fff;font-size:20px;font-weight:800;text-transform:uppercase;letter-spacing:0.5px;margin:0 0 24px;">
        Thông tin cá nhân
    </h2>

    <% if (request.getAttribute("success") != null) { %>
    <div class="alert-success">✓ <%= request.getAttribute("success") %></div>
    <% } %>
    <% if (request.getAttribute("error") != null) { %>
    <div class="alert-error">× <%= request.getAttribute("error") %></div>
    <% } %>

    <div class="profile-card">
        <div class="profile-header">
            <div class="profile-avatar">
                <%= user.getFullName().substring(0, 1) %>
            </div>
            <div class="profile-meta">
                <h3><%= user.getFullName() %></h3>
                <span><%= user.getEmail() %> &nbsp;·&nbsp; <%= user.getRoleId() == 1 ? "Admin" : "Khách hàng" %></span>
            </div>
        </div>

        <div class="profile-body">
            <p class="form-section-title">Chỉnh sửa thông tin</p>

            <form action="<%= request.getContextPath() %>/ProfileServlet" method="post">
                <div class="profile-field">
                    <label>Họ và tên <span style="color:#e31e24;">*</span></label>
                    <input type="text" name="fullName" value="<%= user.getFullName() %>" required />
                </div>

                <div class="profile-field">
                    <label>Email</label>
                    <input type="email" value="<%= user.getEmail() %>" disabled />
                </div>

                <div class="fields-row">
                    <div class="profile-field">
                        <label>Số điện thoại</label>
                        <input type="tel" name="phone"
                               value="<%= user.getPhone() != null ? user.getPhone() : "" %>"
                               placeholder="0901 234 567" />
                    </div>
                    <div class="profile-field">
                        <label>Địa chỉ giao hàng</label>
                        <input type="text" name="address"
                               value="<%= user.getAddress() != null ? user.getAddress() : "" %>"
                               placeholder="Số nhà, đường, quận/huyện, tỉnh/TP" />
                    </div>
                </div>

                <div class="profile-actions">
                    <a href="change-password.jsp" class="btn-change-pw">🔒 Đổi mật khẩu</a>
                    <button type="submit" class="btn-save">Lưu thay đổi</button>
                </div>
            </form>
        </div>
    </div>
</div>

</body>
</html>
