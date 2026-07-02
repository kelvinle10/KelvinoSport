<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.User" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null) { response.sendRedirect("login.jsp"); return; }
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <title>Đổi mật khẩu — KelvinoSport</title>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <link rel="stylesheet" href="<%= request.getContextPath() %>/assets/css/home.css" />
    <style>
        .pw-wrapper {
            max-width: 520px;
            margin: 0 auto;
            padding: 36px 32px;
        }
        .pw-card {
            background: #141414;
            border: 1px solid #1e1e1e;
            border-radius: 14px;
            padding: 32px;
        }
        .pw-card h3 {
            color: #fff;
            font-size: 16px;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 1px;
            margin: 0 0 24px;
            padding-bottom: 14px;
            border-bottom: 1px solid #1e1e1e;
        }
        .pw-field { margin-bottom: 18px; }
        .pw-field label {
            display: block;
            font-size: 11px;
            font-weight: 700;
            color: #777;
            text-transform: uppercase;
            letter-spacing: 0.5px;
            margin-bottom: 7px;
        }
        .pw-field input {
            width: 100%;
            background: #1a1a1a;
            border: 1px solid #2a2a2a;
            border-radius: 8px;
            color: #fff;
            padding: 12px 14px;
            font-size: 14px;
            font-family: inherit;
            outline: none;
            transition: border-color .2s;
            box-sizing: border-box;
        }
        .pw-field input:focus {
            border-color: #e31e24;
            box-shadow: 0 0 0 3px rgba(227,30,36,.12);
        }
        .pw-hint { font-size: 11px; color: #555; margin-top: 5px; }
        .pw-actions {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-top: 24px;
            gap: 12px;
            flex-wrap: wrap;
        }
        .btn-submit {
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
        .btn-submit:hover { background: #c2161b; }
        .btn-back {
            color: #888;
            font-size: 13px;
            text-decoration: none;
            border: 1px solid #2a2a2a;
            border-radius: 8px;
            padding: 11px 20px;
            transition: color .2s, border-color .2s;
        }
        .btn-back:hover { color: #fff; border-color: #555; }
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
        .strength-bar {
            height: 4px;
            border-radius: 2px;
            background: #1e1e1e;
            margin-top: 8px;
            overflow: hidden;
        }
        .strength-fill {
            height: 100%;
            border-radius: 2px;
            width: 0%;
            transition: width .3s, background .3s;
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
        <a href="profile.jsp">Thông tin cá nhân</a>
    </nav>
    <div class="header-icons">
        <span class="user-greeting">Xin chào, <%= user.getFullName().split(" ")[user.getFullName().split(" ").length - 1] %></span>
        <a href="<%= request.getContextPath() %>/LogoutServlet" class="logout-link">Đăng xuất</a>
    </div>
</header>

<div class="pw-wrapper">
    <h2 style="color:#fff;font-size:20px;font-weight:800;text-transform:uppercase;letter-spacing:0.5px;margin:0 0 24px;">
        Đổi mật khẩu
    </h2>

    <% if (request.getAttribute("success") != null) { %>
    <div class="alert-success">✓ <%= request.getAttribute("success") %></div>
    <% } %>
    <% if (request.getAttribute("error") != null) { %>
    <div class="alert-error">× <%= request.getAttribute("error") %></div>
    <% } %>

    <div class="pw-card">
        <h3>🔒 Cập nhật mật khẩu</h3>

        <form action="<%= request.getContextPath() %>/ChangePasswordServlet" method="post">
            <div class="pw-field">
                <label>Mật khẩu hiện tại <span style="color:#e31e24;">*</span></label>
                <input type="password" name="currentPassword" placeholder="••••••••" required autocomplete="current-password" />
            </div>

            <div class="pw-field">
                <label>Mật khẩu mới <span style="color:#e31e24;">*</span></label>
                <input type="password" name="newPassword" id="newPassword"
                       placeholder="Tối thiểu 6 ký tự" required autocomplete="new-password"
                       oninput="checkStrength(this.value)" />
                <div class="strength-bar"><div class="strength-fill" id="strengthFill"></div></div>
                <p class="pw-hint" id="strengthText"></p>
            </div>

            <div class="pw-field">
                <label>Nhập lại mật khẩu mới <span style="color:#e31e24;">*</span></label>
                <input type="password" name="confirmPassword" placeholder="••••••••" required autocomplete="new-password" />
            </div>

            <div class="pw-actions">
                <a href="profile.jsp" class="btn-back">← Quay lại hồ sơ</a>
                <button type="submit" class="btn-submit">Đổi mật khẩu</button>
            </div>
        </form>
    </div>
</div>

<script>
    function checkStrength(val) {
        var fill = document.getElementById('strengthFill');
        var text = document.getElementById('strengthText');
        var len = val.length;
        if (len === 0) { fill.style.width = '0%'; text.textContent = ''; return; }
        var score = 0;
        if (len >= 6)  score++;
        if (len >= 10) score++;
        if (/[A-Z]/.test(val)) score++;
        if (/[0-9]/.test(val)) score++;
        if (/[^A-Za-z0-9]/.test(val)) score++;
        var levels = [
            {w:'20%', c:'#f87171', t:'Rất yếu'},
            {w:'40%', c:'#f0b429', t:'Yếu'},
            {w:'60%', c:'#f0b429', t:'Trung bình'},
            {w:'80%', c:'#4ade80', t:'Mạnh'},
            {w:'100%',c:'#4ade80', t:'Rất mạnh'}
        ];
        var l = levels[Math.min(score - 1, 4)];
        fill.style.width = l.w;
        fill.style.background = l.c;
        text.textContent = 'Độ mạnh: ' + l.t;
        text.style.color = l.c;
    }
</script>

</body>
</html>
