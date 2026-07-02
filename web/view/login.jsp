<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <title>Đăng nhập — KelvinoSport</title>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <link rel="stylesheet" href="<%= request.getContextPath() %>/assets/css/auth.css" />
</head>
<body>
<div class="auth-page">

    <!-- Left visual -->
    <div class="auth-visual">
        <div class="auth-visual-logo">
            <div class="logo-icon"></div>
            Kelvino<span>Sport</span>
        </div>
        <h2 class="auth-tagline">NÂNG TẦM<br><span>GIỚI HẠN</span><br>CỦA BẠN</h2>
        <p class="auth-tagline-sub">Trang bị thể thao cao cấp từ những thương hiệu hàng đầu thế giới.</p>
        <div class="auth-features">
            <div class="auth-feature"><div class="auth-feature-dot"></div>Miễn phí vận chuyển từ 990.000đ</div>
            <div class="auth-feature"><div class="auth-feature-dot"></div>Đổi trả dễ dàng trong 30 ngày</div>
            <div class="auth-feature"><div class="auth-feature-dot"></div>Sản phẩm chính hãng 100%</div>
            <div class="auth-feature"><div class="auth-feature-dot"></div>Hỗ trợ khách hàng 24/7</div>
        </div>
    </div>

    <!-- Right form panel -->
    <div class="auth-panel">
        <a href="<%= request.getContextPath() %>/landing.html" class="auth-panel-logo">
            Kelvino<span>Sport</span>
        </a>

        <div class="auth-form-box">
            <h2>Chào mừng trở lại</h2>
            <p class="auth-welcome">Đăng nhập để tiếp tục mua sắm</p>

            <% if (request.getAttribute("error") != null) { %>
            <div class="alert-error"><%= request.getAttribute("error") %></div>
            <% } %>
            <% if (request.getAttribute("message") != null) { %>
            <div class="alert-success"><%= request.getAttribute("message") %></div>
            <% } %>

            <form action="<%= request.getContextPath() %>/LoginServlet" method="post">
                <div class="field">
                    <label>Email</label>
                    <input type="email" name="email"
                           value="<%= request.getAttribute("email") != null ? request.getAttribute("email") : "" %>"
                           placeholder="email@example.com" required autocomplete="email" />
                </div>
                <div class="field">
                    <label>Mật khẩu</label>
                    <input type="password" name="password" placeholder="••••••••" required autocomplete="current-password" />
                </div>
                <button type="submit" class="auth-submit">ĐĂNG NHẬP</button>
            </form>

            <div class="auth-divider">hoặc</div>

            <div class="auth-link">
                Chưa có tài khoản? <a href="<%= request.getContextPath() %>/view/register.jsp">Đăng ký ngay</a>
            </div>
            <div class="auth-link" style="margin-top:10px;">
                <a href="<%= request.getContextPath() %>/landing.html" style="color:#555;font-weight:400;">← Về trang chủ</a>
            </div>
        </div>
    </div>

</div>
</body>
</html>
