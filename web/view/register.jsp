<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <title>Đăng ký — KelvinoSport</title>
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
        <h2 class="auth-tagline">BẮT ĐẦU<br><span>HÀNH TRÌNH</span><br>CỦA BẠN</h2>
        <p class="auth-tagline-sub">Tham gia cộng đồng hơn 50.000 khách hàng đang tin dùng KelvinoSport.</p>
        <div class="auth-features">
            <div class="auth-feature"><div class="auth-feature-dot"></div>Ưu đãi 10% cho đơn hàng đầu tiên</div>
            <div class="auth-feature"><div class="auth-feature-dot"></div>Tích điểm đổi quà hấp dẫn</div>
            <div class="auth-feature"><div class="auth-feature-dot"></div>Thông báo sale sớm nhất</div>
            <div class="auth-feature"><div class="auth-feature-dot"></div>Hỗ trợ cá nhân hóa 24/7</div>
        </div>
    </div>

    <!-- Right form panel -->
    <div class="auth-panel">
        <a href="<%= request.getContextPath() %>/landing.html" class="auth-panel-logo">
            Kelvino<span>Sport</span>
        </a>

        <div class="auth-form-box">
            <h2>Tạo tài khoản</h2>
            <p class="auth-welcome">Điền thông tin bên dưới để đăng ký</p>

            <% if (request.getAttribute("error") != null) { %>
            <div class="alert-error"><%= request.getAttribute("error") %></div>
            <% } %>

            <form action="<%= request.getContextPath() %>/RegisterServlet" method="post">
                <div class="field">
                    <label>Họ và tên</label>
                    <input type="text" name="fullName" placeholder="Nguyễn Văn A" required autocomplete="name" />
                </div>
                <div class="field">
                    <label>Email</label>
                    <input type="email" name="email" placeholder="email@example.com" required autocomplete="email" />
                </div>
                <div class="fields-row">
                    <div class="field">
                        <label>Mật khẩu</label>
                        <input type="password" name="password" placeholder="••••••••" required />
                    </div>
                    <div class="field">
                        <label>Nhập lại mật khẩu</label>
                        <input type="password" name="confirmPassword" placeholder="••••••••" required />
                    </div>
                </div>
                <div class="fields-row">
                    <div class="field">
                        <label>Số điện thoại</label>
                        <input type="tel" name="phone" placeholder="0901 234 567" />
                    </div>
                    <div class="field">
                        <label>Địa chỉ</label>
                        <input type="text" name="address" placeholder="Địa chỉ giao hàng" />
                    </div>
                </div>
                <button type="submit" class="auth-submit">TẠO TÀI KHOẢN</button>
            </form>

            <div class="auth-divider">hoặc</div>

            <div class="auth-link">
                Đã có tài khoản? <a href="<%= request.getContextPath() %>/view/login.jsp">Đăng nhập</a>
            </div>
            <div class="auth-link" style="margin-top:10px;">
                <a href="<%= request.getContextPath() %>/landing.html" style="color:#555;font-weight:400;">← Về trang chủ</a>
            </div>
        </div>
    </div>

</div>
</body>
</html>
