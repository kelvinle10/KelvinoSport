<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.User" %>
<%@ page import="model.Category" %>
<%@ page import="model.Brand" %>
<%@ page import="model.Product" %>
<%@ page import="model.CartItem" %>
<%@ page import="dao.CategoryDAO" %>
<%@ page import="dao.BrandDAO" %>
<%@ page import="dao.ProductDAO" %>
<%@ page import="dao.CartDAO" %>
<%@ page import="dao.ReviewDAO" %>
<%@ page import="dao.OrderDAO" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.Map" %>
<%@ page import="java.text.DecimalFormat" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    // ===== Đọc tham số lọc từ query string =====
    String keyword = request.getParameter("keyword");
    Integer categoryId = null, brandId = null;
    Double minPrice = null, maxPrice = null;
    try { categoryId = Integer.parseInt(request.getParameter("categoryId")); } catch (Exception e) {}
    try { brandId = Integer.parseInt(request.getParameter("brandId")); } catch (Exception e) {}
    try { minPrice = Double.parseDouble(request.getParameter("minPrice")); } catch (Exception e) {}
    try { maxPrice = Double.parseDouble(request.getParameter("maxPrice")); } catch (Exception e) {}

    boolean isFiltering = (keyword != null && !keyword.trim().isEmpty())
            || categoryId != null || brandId != null || minPrice != null || maxPrice != null;

    // ===== Lấy dữ liệu cho sidebar =====
    CategoryDAO categoryDao = new CategoryDAO();
    List<Category> categories = categoryDao.getActiveCategories();
    Map<Integer, Integer> categoryCounts = categoryDao.getProductCountByCategory();

    BrandDAO brandDao = new BrandDAO();
    List<Brand> brands = brandDao.getActiveBrands();
    Map<Integer, Integer> brandCounts = brandDao.getProductCountByBrand();

    // ===== Lấy sản phẩm theo filter hiện tại =====
    ProductDAO productDao = new ProductDAO();
    List<Product> allProducts = productDao.searchProducts(keyword, brandId, categoryId, minPrice, maxPrice);

    // ===== Flash Drop đang/sắp diễn ra, hiển thị banner ở trang chủ =====
    List<Product> flashDrops = productDao.getActiveFlashDrops();
    SimpleDateFormat dtLocalFmt2 = new SimpleDateFormat("yyyy-MM-dd'T'HH:mm");

    // ===== Pagination =====
    final int HOME_PAGE_SIZE = 12;
    int totalProds = allProducts.size();
    int totalProdPages = totalProds == 0 ? 1 : (int) Math.ceil((double) totalProds / HOME_PAGE_SIZE);
    int pg = 1;
    try { pg = Integer.parseInt(request.getParameter("pg")); } catch (Exception e) {}
    if (pg < 1) pg = 1;
    if (pg > totalProdPages) pg = totalProdPages;
    int pgFrom = (pg - 1) * HOME_PAGE_SIZE;
    int pgTo   = Math.min(pgFrom + HOME_PAGE_SIZE, totalProds);
    List<Product> products = totalProds > 0 ? allProducts.subList(pgFrom, pgTo) : allProducts;

    // ===== Lấy thông tin giỏ hàng để hiển thị trên header =====
    CartDAO cartDao = new CartDAO();
    int cartId = cartDao.getOrCreateCartId(user.getUserId());
    List<CartItem> cartItems = cartDao.getCartItems(cartId);
    int cartCount = 0;
    double cartTotal = 0;
    for (CartItem ci : cartItems) {
        cartCount += ci.getQuantity();
        cartTotal += ci.getSubTotal();
    }

    ReviewDAO reviewDao = new ReviewDAO();
    DecimalFormat priceFormat = new DecimalFormat("#,###");

    // ── Hạng thành viên ──
    OrderDAO rankDao = new OrderDAO();
    double totalSpent = rankDao.getTotalSpentByUser(user.getUserId());

    // Định nghĩa hạng
    String[] rankNames    = {"Đồng", "Bạc", "Vàng", "Kim Cương"};
    String[] rankEmojis   = {"🥉", "🥈", "🥇", "💎"};
    String[] rankColors   = {"#cd7f32", "#adb5bd", "#ffd700", "#38bdf8"};
    long[]   rankThresholds = {0, 500000, 2000000, 5000000};

    int rankIdx = 0;
    for (int i = rankThresholds.length - 1; i >= 0; i--) {
        if (totalSpent >= rankThresholds[i]) { rankIdx = i; break; }
    }

    String currentRank = rankEmojis[rankIdx] + " " + rankNames[rankIdx];
    String rankColor   = rankColors[rankIdx];
    boolean isMaxRank  = rankIdx == rankThresholds.length - 1;
    double nextThreshold = isMaxRank ? rankThresholds[rankIdx] : rankThresholds[rankIdx + 1];
    String nextRank    = isMaxRank ? "" : rankEmojis[rankIdx+1] + " " + rankNames[rankIdx+1];
    String nextColor   = isMaxRank ? rankColor : rankColors[rankIdx+1];
    double remaining   = isMaxRank ? 0 : nextThreshold - totalSpent;
    double barFrom     = rankThresholds[rankIdx];
    double barPct      = isMaxRank ? 100 : Math.min(100, (totalSpent - barFrom) / (nextThreshold - barFrom) * 100);

    // Tab active
    String tab = request.getParameter("tab");
    if (tab == null) tab = isFiltering ? "products" : "home";
%>
<!DOCTYPE html>
<html>
    <head>
        <title>Kelvino Sport - Trang chủ</title>
        <link rel="stylesheet" href="<%= request.getContextPath() %>/assets/css/home.css">
    </head>
    <body>

        <!-- Thanh thông báo trên cùng -->
        <div class="promo-bar">
            <svg viewBox="0 0 24 24" width="16" height="16" fill="currentColor"><path d="M3 4h11v9H3zM14 9h3l3 3v1h-6zM6 17a2 2 0 100-4 2 2 0 000 4zM17 17a2 2 0 100-4 2 2 0 000 4z" stroke="currentColor" stroke-width="1" fill="none"/></svg>
            Miễn phí vận chuyển cho đơn hàng từ 990.000đ
        </div>

        <!-- Header -->
        <header class="main-header">
            <a href="home.jsp" class="logo">
                <div class="logo-icon"></div>
                Kelvino<span>Sport</span>
            </a>

            <nav class="main-nav">
                <a href="home.jsp" class="<%= "home".equals(tab) ? "active" : "" %>">Trang chủ</a>
                <a href="home.jsp?tab=products#featured" class="<%= "products".equals(tab) ? "active" : "" %>">Sản phẩm</a>
                <div class="dropdown">
                    <a href="#">Danh mục ▾</a>
                    <div class="dropdown-menu">
                        <div class="dropdown-menu-inner">
                            <% for (Category c : categories) { %>
                            <a href="home.jsp?categoryId=<%= c.getCategoryId() %>"><%= c.getCategoryName() %></a>
                            <% } %>
                        </div>
                    </div>
                </div>
                <a href="#about-section" class="<%= "about".equals(tab) ? "active" : "" %>">Giới thiệu</a>
                <a href="order-history.jsp">Đơn hàng của tôi</a>
            </nav>

            <form class="search-box" action="home.jsp" method="get">
                <input type="text" name="keyword" placeholder="Tìm sản phẩm..." value="<%= keyword != null ? keyword : "" %>">
                <button type="submit" aria-label="Tìm kiếm">
                    <svg viewBox="0 0 24 24" width="18" height="18" fill="none" stroke="currentColor" stroke-width="2"><circle cx="11" cy="11" r="7"/><path d="M21 21l-4.3-4.3"/></svg>
                </button>
            </form>

            <div class="header-icons">
                <span class="user-greeting">Xin chào, <%= user.getFullName().split(" ")[user.getFullName().split(" ").length-1] %></span>
                <a href="<%= request.getContextPath() %>/view/cart.jsp" class="cart-icon">
                    <svg viewBox="0 0 24 24" width="22" height="22" fill="none" stroke="currentColor" stroke-width="2"><circle cx="9" cy="21" r="1"/><circle cx="20" cy="21" r="1"/><path d="M1 1h4l2.7 13.4a2 2 0 002 1.6h9.7a2 2 0 002-1.6L23 6H6"/></svg>
                    <% if (cartCount > 0) { %><span class="badge"><%= cartCount %></span><% } %>
                </a>
                <div class="dropdown">
                    <a href="profile.jsp" class="logout-link" style="display:flex;align-items:center;gap:5px;">
                        <svg viewBox="0 0 24 24" width="18" height="18" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="8" r="4"/><path d="M4 20c0-4 3.6-7 8-7s8 3 8 7"/></svg>
                        ▾
                    </a>
                    <div class="dropdown-menu user-dropdown-menu">
                        <div class="dropdown-menu-inner">
                            <a href="profile.jsp">Thông tin cá nhân</a>
                            <a href="change-password.jsp">Đổi mật khẩu</a>
                            <a href="order-history.jsp">Đơn hàng của tôi</a>
                            <a href="<%= request.getContextPath() %>/LogoutServlet" style="color:#f87171;">Đăng xuất</a>
                        </div>
                    </div>
                </div>
            </div>
        </header>

        <!-- ── Thanh hạng thành viên ── -->
        <div class="rank-bar-wrapper">
            <div class="rank-bar-inner">
                <!-- Badge hạng + tooltip quyền lợi khi hover -->
                <div class="rank-badge-box">
                    <span class="rank-icon"><%= rankEmojis[rankIdx] %></span>
                    <span class="rank-name" style="color:<%= rankColor %>"><%= rankNames[rankIdx] %></span>
                    <div class="rank-tooltip">
                        <span class="rank-tooltip-title">Quyền lợi hạng <%= rankNames[rankIdx] %></span>
                        <ul>
                            <% if (rankIdx == 0) { %>
                            <li>Tham gia Flash Drop</li>
                            <li>Đánh giá sản phẩm đã mua</li>
                            <% } else if (rankIdx == 1) { %>
                            <li>Freeship mọi đơn hàng</li>
                            <li>Tham gia Flash Drop</li>
                            <li>Đánh giá sản phẩm đã mua</li>
                            <% } else if (rankIdx == 2) { %>
                            <li>Freeship mọi đơn hàng</li>
                            <li>Ưu tiên xử lý đơn hàng</li>
                            <li>Truy cập Flash Drop sớm hơn</li>
                            <% } else { %>
                            <li>Freeship mọi đơn hàng</li>
                            <li>Giảm 5% tất cả sản phẩm</li>
                            <li>Ưu tiên xử lý đơn hàng</li>
                            <li>Flash Drop độc quyền</li>
                            <% } %>
                        </ul>
                    </div>
                </div>

                <!-- Benefit chips -->
                <div class="rank-benefit-chips">
                    <% if (rankIdx >= 1) { %><span class="rank-chip chip-free">Freeship</span><% } %>
                    <% if (rankIdx >= 2) { %><span class="rank-chip chip-gold">Ưu tiên</span><% } %>
                    <% if (rankIdx >= 3) { %><span class="rank-chip chip-blue">-5%</span><% } %>
                </div>

                <div class="rank-divider"></div>

                <span class="rank-spent-label">
                    Đã chi: <strong><%= priceFormat.format((long)totalSpent) %>đ</strong>
                </span>

                <!-- Progress -->
                <div class="rank-progress-wrap">
                    <% if (isMaxRank) { %>
                    <div class="rank-max-msg">🎉 Hạng cao nhất — Kim Cương</div>
                    <% } else { %>
                    <div class="rank-bar-track">
                        <div class="rank-bar-fill" style="width:<%= String.format("%.1f", barPct) %>%;background:<%= nextColor %>;"></div>
                    </div>
                    <div class="rank-bar-hint">
                        Còn <strong style="color:<%= nextColor %>"><%= priceFormat.format((long)remaining) %>đ</strong>
                        → <strong style="color:<%= nextColor %>"><%= rankEmojis[rankIdx+1] %> <%= rankNames[rankIdx+1] %></strong>
                    </div>
                    <% } %>
                </div>

                <% if (!isMaxRank) { %>
                <div class="rank-next-box">
                    <span><%= rankEmojis[rankIdx+1] %></span>
                    <strong style="color:<%= nextColor %>"><%= rankNames[rankIdx+1] %></strong>
                </div>
                <% } %>
            </div>
        </div>

        <div class="page-wrapper">

            <!-- Sidebar filter -->
            <aside class="sidebar">
                <div class="sidebar-title">
                    <span>FILTERS</span>
                </div>

                <div class="filter-group">
                    <h4>Danh mục</h4>
                    <ul class="filter-list">
                        <% for (Category c : categories) {
                            int count = categoryCounts.containsKey(c.getCategoryId()) ? categoryCounts.get(c.getCategoryId()) : 0;
                            boolean selected = categoryId != null && categoryId == c.getCategoryId();
                        %>
                        <li class="<%= selected ? "selected" : "" %>">
                            <a href="home.jsp?categoryId=<%= c.getCategoryId() %>">
                                <span><%= c.getCategoryName() %></span>
                                <span class="count"><%= count %></span>
                            </a>
                        </li>
                        <% } %>
                    </ul>
                </div>

                <div class="filter-group">
                    <h4>Khoảng giá</h4>
                    <form class="price-form" action="home.jsp" method="get">
                        <% if (categoryId != null) { %><input type="hidden" name="categoryId" value="<%= categoryId %>"><% } %>
                        <% if (brandId != null) { %><input type="hidden" name="brandId" value="<%= brandId %>"><% } %>
                        <div class="price-inputs">
                            <input type="number" name="minPrice" placeholder="Từ (đ)"
                                   value="<%= minPrice != null ? minPrice.intValue() : "" %>">
                            <input type="number" name="maxPrice" placeholder="Đến (đ)"
                                   value="<%= maxPrice != null ? maxPrice.intValue() : "" %>">
                        </div>
                        <button type="submit" class="apply-btn">ÁP DỤNG</button>
                    </form>
                </div>

                <div class="filter-group">
                    <h4>Thương hiệu</h4>
                    <ul class="filter-list">
                        <% for (Brand b : brands) {
                            int count = brandCounts.containsKey(b.getBrandId()) ? brandCounts.get(b.getBrandId()) : 0;
                            boolean selected = brandId != null && brandId == b.getBrandId();
                        %>
                        <li class="<%= selected ? "selected" : "" %>">
                            <a href="home.jsp?brandId=<%= b.getBrandId() %>">
                                <span><%= b.getBrandName() %></span>
                                <span class="count"><%= count %></span>
                            </a>
                        </li>
                        <% } %>
                    </ul>
                </div>

                <% if (isFiltering) { %>
                <a href="home.jsp" class="clear-filter">Xóa tất cả bộ lọc</a>
                <% } %>
            </aside>

            <!-- Main content -->
            <main class="main-content">

                <% if (!isFiltering) { %>
                <section class="hero">
                    <div class="hero-text">
                        <span class="hero-tag">BỘ SƯU TẬP MỚI</span>
                        <h1>NÂNG TẦM<br><span>GIỚI HẠN CỦA BẠN</span></h1>
                        <p>Trang bị thể thao hiệu suất cao, đồng hành cùng bạn vượt qua mọi giới hạn.</p>
                        <a href="#featured" class="shop-now-btn">MUA NGAY →</a>
                    </div>
                </section>

                <section class="trust-row">
                    <div class="trust-item">
                        <svg viewBox="0 0 24 24" width="26" height="26" fill="none" stroke="currentColor" stroke-width="1.6"><path d="M3 4h11v9H3zM14 9h3l3 3v1h-6zM6 17a2 2 0 100-4 2 2 0 000 4zM17 17a2 2 0 100-4 2 2 0 000 4z"/></svg>
                        <div><strong>Miễn phí vận chuyển</strong><span>Đơn hàng từ 990.000đ</span></div>
                    </div>
                    <div class="trust-item">
                        <svg viewBox="0 0 24 24" width="26" height="26" fill="none" stroke="currentColor" stroke-width="1.6"><path d="M21 12a9 9 0 11-3-6.7M21 4v5h-5"/></svg>
                        <div><strong>Đổi trả 7 ngày</strong><span>Đổi trả dễ dàng</span></div>
                    </div>
                    <div class="trust-item">
                        <svg viewBox="0 0 24 24" width="26" height="26" fill="none" stroke="currentColor" stroke-width="1.6"><rect x="3" y="11" width="18" height="10" rx="2"/><path d="M7 11V7a5 5 0 0110 0v4"/></svg>
                        <div><strong>Thanh toán an toàn</strong><span>Bảo mật 100%</span></div>
                    </div>
                    <div class="trust-item">
                        <svg viewBox="0 0 24 24" width="26" height="26" fill="none" stroke="currentColor" stroke-width="1.6"><path d="M3 18v-6a9 9 0 0118 0v6"/><path d="M21 19a2 2 0 01-2 2h-1v-6h3zM3 19a2 2 0 002 2h1v-6H3z"/></svg>
                        <div><strong>Hỗ trợ 24/7</strong><span>Luôn sẵn sàng giúp bạn</span></div>
                    </div>
                </section>
                <% } %>

                <% if (!flashDrops.isEmpty()) { %>
                <section class="flashdrop-section">
                    <div class="flashdrop-strip-header">
                        <div class="flashdrop-strip-badge">🔥 FLASH DROP</div>
                        <span class="flashdrop-strip-sub">Mở bán giới hạn — số lượng có hạn, nhanh tay kẻo lỡ!</span>
                    </div>
                    <div class="flashdrop-strip">
                        <% for (Product fd : flashDrops) { %>
                        <a href="product-detail.jsp?productId=<%= fd.getProductId() %>" class="flashdrop-item">
                            <div class="flashdrop-item-img">
                                <% if (fd.getImageUrl() != null && !fd.getImageUrl().trim().isEmpty()) { %>
                                <img src="<%= request.getContextPath() %>/<%= fd.getImageUrl() %>" alt="<%= fd.getProductName() %>" />
                                <% } else { %>
                                <div class="flashdrop-item-placeholder">👟</div>
                                <% } %>
                                <% if (fd.isDropLive()) { %>
                                <span class="flashdrop-item-tag live">ĐANG MỞ BÁN</span>
                                <% } else { %>
                                <span class="flashdrop-item-tag">SẮP MỞ BÁN</span>
                                <% } %>
                            </div>
                            <div class="flashdrop-item-info">
                                <p class="flashdrop-item-name"><%= fd.getProductName() %></p>
                                <p class="flashdrop-item-price"><%= priceFormat.format(fd.getPrice()) %>đ</p>
                                <% if (fd.isDropLive()) { %>
                                <p class="flashdrop-item-status live">🔥 Còn <%= fd.getDropQuantity() %> suất</p>
                                <% } else { %>
                                <p class="flashdrop-item-status countdown" data-drop-time="<%= fd.getDropStartTime().getTime() %>">--:--:--</p>
                                <% } %>
                            </div>
                        </a>
                        <% } %>
                    </div>
                </section>
                <% } %>

                <section class="product-section" id="featured">
                    <div class="section-header">
                        <h2><%= isFiltering ? "KẾT QUẢ LỌC" : "SẢN PHẨM NỔI BẬT" %></h2>
                        <% if (isFiltering) { %><a href="home.jsp" class="view-all">XEM TẤT CẢ →</a><% } %>
                    </div>

                    <% if (products.isEmpty()) { %>
                    <p class="empty-msg">Không tìm thấy sản phẩm phù hợp.</p>
                    <% } else { %>
                    <div class="product-grid">
                        <% for (Product p : products) {
                            double avg = reviewDao.getAverageRating(p.getProductId());
                            int reviewCount = reviewDao.getReviewCount(p.getProductId());
                            int filledStars = Math.round((float) avg);
                        %>
                        <div class="product-card">
                            <div class="product-image">
                                <% if (p.getImageUrl() != null && !p.getImageUrl().trim().isEmpty()) { %>
                                <img src="<%= request.getContextPath() %>/<%= p.getImageUrl() %>" alt="<%= p.getProductName() %>">
                                <% } else { %>
                                <div class="no-image"><%= p.getCategoryName() %></div>
                                <% } %>
                            </div>
                            <div class="product-info">
                                <span class="product-category"><%= p.getCategoryName().toUpperCase() %></span>
                                <h3 class="product-name">
                                    <a href="product-detail.jsp?productId=<%= p.getProductId() %>"
                                       style="color:inherit;text-decoration:none;">
                                        <%= p.getProductName() %>
                                    </a>
                                </h3>
                                <div class="product-price"><%= priceFormat.format(p.getPrice()) %>đ</div>
                                <div class="product-rating">
                                    <% for (int i = 1; i <= 5; i++) { %>
                                    <span class="star <%= i <= filledStars ? "filled" : "" %>">★</span>
                                    <% } %>
                                    <span class="review-count">(<%= reviewCount %>)</span>
                                </div>
                                <div class="product-actions">
                                    <button type="button" class="add-cart-btn"
                                            onclick="addToCart(<%= p.getProductId() %>, this)">
                                        Thêm vào giỏ
                                    </button>
                                    <a href="product-detail.jsp?productId=<%= p.getProductId() %>"
                                       class="detail-btn" title="Xem chi tiết">
                                        <svg viewBox="0 0 24 24" width="15" height="15" fill="none" stroke="currentColor" stroke-width="2.2"><path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"/><circle cx="12" cy="12" r="3"/></svg>
                                    </a>
                                </div>
                            </div>
                        </div>
                        <% } %>
                    </div>
                    <% } %>

                    <%-- Pagination --%>
                    <% if (totalProdPages > 1) {
                        // Build query string giữ nguyên filter
                        StringBuilder pgBase = new StringBuilder("home.jsp?");
                        if (keyword != null && !keyword.trim().isEmpty()) pgBase.append("keyword=").append(java.net.URLEncoder.encode(keyword,"UTF-8")).append("&");
                        if (categoryId != null) pgBase.append("categoryId=").append(categoryId).append("&");
                        if (brandId    != null) pgBase.append("brandId=").append(brandId).append("&");
                        if (minPrice   != null) pgBase.append("minPrice=").append(minPrice.intValue()).append("&");
                        if (maxPrice   != null) pgBase.append("maxPrice=").append(maxPrice.intValue()).append("&");
                        String pgUrl = pgBase.toString();
                    %>
                    <div style="display:flex;align-items:center;justify-content:center;gap:6px;padding:28px 0 8px;flex-wrap:wrap;">
                        <%-- Trang đầu --%>
                        <a href="<%= pgUrl %>pg=1"
                           style="display:inline-flex;align-items:center;justify-content:center;width:34px;height:34px;background:#1a1a1a;border:1px solid #2a2a2a;border-radius:6px;color:<%= pg<=1?"#333":"#aaa" %>;text-decoration:none;font-size:13px;<%= pg<=1?"pointer-events:none;":"" %>">«</a>
                        <%-- Trang trước --%>
                        <a href="<%= pgUrl %>pg=<%= pg-1 %>"
                           style="display:inline-flex;align-items:center;justify-content:center;width:34px;height:34px;background:#1a1a1a;border:1px solid #2a2a2a;border-radius:6px;color:<%= pg<=1?"#333":"#aaa" %>;text-decoration:none;font-size:13px;<%= pg<=1?"pointer-events:none;":"" %>">‹</a>

                        <%-- Số trang --%>
                        <% for (int pi = 1; pi <= totalProdPages; pi++) { %>
                        <a href="<%= pgUrl %>pg=<%= pi %>"
                           style="display:inline-flex;align-items:center;justify-content:center;width:34px;height:34px;border-radius:6px;text-decoration:none;font-size:13px;font-weight:600;
                           background:<%= pi==pg?"#e31e24":"#1a1a1a" %>;
                           border:1px solid <%= pi==pg?"#e31e24":"#2a2a2a" %>;
                           color:<%= pi==pg?"#fff":"#aaa" %>;
                           <%= pi==pg?"pointer-events:none;":"" %>">
                            <%= pi %>
                        </a>
                        <% } %>

                        <%-- Trang sau --%>
                        <a href="<%= pgUrl %>pg=<%= pg+1 %>"
                           style="display:inline-flex;align-items:center;justify-content:center;width:34px;height:34px;background:#1a1a1a;border:1px solid #2a2a2a;border-radius:6px;color:<%= pg>=totalProdPages?"#333":"#aaa" %>;text-decoration:none;font-size:13px;<%= pg>=totalProdPages?"pointer-events:none;":"" %>">›</a>
                        <%-- Trang cuối --%>
                        <a href="<%= pgUrl %>pg=<%= totalProdPages %>"
                           style="display:inline-flex;align-items:center;justify-content:center;width:34px;height:34px;background:#1a1a1a;border:1px solid #2a2a2a;border-radius:6px;color:<%= pg>=totalProdPages?"#333":"#aaa" %>;text-decoration:none;font-size:13px;<%= pg>=totalProdPages?"pointer-events:none;":"" %>">»</a>

                        <%-- Ô nhập số trang --%>
                        <form method="get" action="home.jsp" style="display:flex;align-items:center;gap:6px;margin-left:8px;">
                            <% if (keyword  != null && !keyword.trim().isEmpty()) { %><input type="hidden" name="keyword"    value="<%= keyword %>"><% } %>
                            <% if (categoryId != null) { %><input type="hidden" name="categoryId" value="<%= categoryId %>"><% } %>
                            <% if (brandId    != null) { %><input type="hidden" name="brandId"    value="<%= brandId %>"><% } %>
                            <% if (minPrice   != null) { %><input type="hidden" name="minPrice"   value="<%= minPrice.intValue() %>"><% } %>
                            <% if (maxPrice   != null) { %><input type="hidden" name="maxPrice"   value="<%= maxPrice.intValue() %>"><% } %>
                            <span style="font-size:12px;color:#555;">Đến trang</span>
                            <input type="number" name="pg" min="1" max="<%= totalProdPages %>" value="<%= pg %>"
                                   style="width:52px;background:#1a1a1a;border:1px solid #2a2a2a;border-radius:6px;color:#fff;padding:6px 8px;font-size:13px;text-align:center;outline:none;"
                                   onkeydown="if (event.key === 'Enter') {
                                               this.form.submit();
                                           }" />
                            <button type="submit"
                                    style="background:#e31e24;border:none;color:#fff;padding:7px 13px;border-radius:6px;font-size:12px;font-weight:700;cursor:pointer;font-family:inherit;">Đi</button>
                        </form>

                        <span style="font-size:12px;color:#555;margin-left:4px;">
                            Trang <%= pg %>/<%= totalProdPages %> &nbsp;·&nbsp; <%= totalProds %> sản phẩm
                        </span>
                    </div>
                    <% } %>
                </section>

                <!-- Giới thiệu -->
                <section id="about-section" style="margin-top:48px;padding:48px 0;border-top:1px solid #1e1e1e;">
                    <div style="max-width:700px;">
                        <span style="font-size:12px;font-weight:700;letter-spacing:2px;color:#e31e24;text-transform:uppercase;">Về chúng tôi</span>
                        <h2 style="color:#fff;font-size:28px;font-weight:800;text-transform:uppercase;margin:10px 0 16px;">KELVINO<span style="color:#e31e24;">SPORT</span></h2>
                        <p style="color:#888;font-size:15px;line-height:1.8;margin:0 0 16px;">
                            KelvinoSport là cửa hàng thiết bị thể thao chính hãng hàng đầu, chuyên cung cấp các sản phẩm từ những thương hiệu uy tín như Nike, Adidas, Puma, Under Armour và Mizuno.
                        </p>
                        <p style="color:#888;font-size:15px;line-height:1.8;margin:0 0 28px;">
                            Chúng tôi cam kết mang đến sản phẩm chất lượng cao, giá cả hợp lý cùng dịch vụ chăm sóc khách hàng tận tâm 24/7.
                        </p>
                        <div style="display:flex;gap:32px;flex-wrap:wrap;">
                            <div>
                                <div style="font-size:28px;font-weight:800;color:#fff;">500<span style="color:#e31e24;">+</span></div>
                                <div style="font-size:12px;color:#555;text-transform:uppercase;letter-spacing:0.5px;">Sản phẩm</div>
                            </div>
                            <div>
                                <div style="font-size:28px;font-weight:800;color:#fff;">50K<span style="color:#e31e24;">+</span></div>
                                <div style="font-size:12px;color:#555;text-transform:uppercase;letter-spacing:0.5px;">Khách hàng</div>
                            </div>
                            <div>
                                <div style="font-size:28px;font-weight:800;color:#fff;">5<span style="color:#e31e24;">★</span></div>
                                <div style="font-size:12px;color:#555;text-transform:uppercase;letter-spacing:0.5px;">Đánh giá</div>
                            </div>
                            <div>
                                <div style="font-size:28px;font-weight:800;color:#fff;">24/7</div>
                                <div style="font-size:12px;color:#555;text-transform:uppercase;letter-spacing:0.5px;">Hỗ trợ</div>
                            </div>
                        </div>
                    </div>
                </section>

            </main>
        </div>
        <script>
            // ── Add to Cart ──────────────────────────────────────
            var cartUrl = '<%= request.getContextPath() %>/CartServlet';

            function addToCart(productId, btn) {
                btn.disabled = true;
                btn.textContent = '...';

                var xhr = new XMLHttpRequest();
                xhr.open('POST', cartUrl, true);
                xhr.setRequestHeader('Content-Type', 'application/x-www-form-urlencoded');
                xhr.setRequestHeader('X-Requested-With', 'XMLHttpRequest');
                xhr.withCredentials = true;

                xhr.onreadystatechange = function() {
                    if (xhr.readyState !== 4) return;
                    btn.disabled = false;
                    btn.textContent = 'Thêm vào giỏ';

                    if (xhr.status === 200 && xhr.responseText.indexOf('{') === 0) {
                        try {
                            var json = JSON.parse(xhr.responseText);
                            // Cập nhật badge
                            var badge = document.querySelector('.cart-icon .badge');
                            if (json.count > 0) {
                                if (!badge) {
                                    badge = document.createElement('span');
                                    badge.className = 'badge';
                                    document.querySelector('.cart-icon').appendChild(badge);
                                }
                                badge.textContent = json.count;
                                badge.style.display = 'flex';
                            }
                            showCartToast();
                        } catch(e) {
                            window.location.href = cartUrl.replace('CartServlet', 'view/cart.jsp');
                        }
                    } else {
                        // Fallback nếu không nhận được JSON
                        window.location.href = '<%= request.getContextPath() %>/view/cart.jsp';
                    }
                };

                xhr.send('productId=' + productId + '&quantity=1');
            }

            // Toast element

            // Toast element
            var toastEl = document.createElement('div');
            toastEl.id = 'cart-toast';
            toastEl.style.cssText = [
                'position:fixed', 'bottom:28px', 'right:28px',
                'background:#141414', 'border:1px solid rgba(74,222,128,.3)',
                'color:#4ade80', 'padding:14px 20px', 'border-radius:10px',
                'font-size:14px', 'font-weight:600', 'z-index:9999',
                'display:flex', 'align-items:center', 'gap:12px',
                'box-shadow:0 8px 28px rgba(0,0,0,.5)',
                'transform:translateY(80px)', 'opacity:0',
                'transition:transform .3s,opacity .3s', 'pointer-events:none'
            ].join(';');
            toastEl.innerHTML = '✓ Đã thêm vào giỏ &nbsp;<a id="toast-cart-link" href="<%= request.getContextPath() %>/view/cart.jsp" style="color:#fff;background:#e31e24;padding:5px 12px;border-radius:6px;font-size:12px;text-decoration:none;">Xem giỏ hàng</a>';
            document.body.appendChild(toastEl);

            var toastTimer;
            function showCartToast() {
                clearTimeout(toastTimer);
                toastEl.style.transform = 'translateY(0)';
                toastEl.style.opacity = '1';
                toastEl.style.pointerEvents = 'auto';
                toastTimer = setTimeout(function () {
                    toastEl.style.transform = 'translateY(80px)';
                    toastEl.style.opacity = '0';
                    toastEl.style.pointerEvents = 'none';
                }, 3000);
            }

            // Format number VND
            function fmtVnd(n) {
                return n.toString().replace(/\B(?=(\d{3})+(?!\d))/g, ',');
            }

            // Khi click "Giới thiệu" → đánh dấu active tạm thời
            document.querySelectorAll('.main-nav a[href="#about-section"]').forEach(function (el) {
                el.addEventListener('click', function () {
                    document.querySelectorAll('.main-nav a').forEach(function (a) {
                        a.classList.remove('active');
                    });
                    el.classList.add('active');
                });
            });
            // Nếu URL có tab=products thì scroll xuống #featured
            if (window.location.search.indexOf('tab=products') !== -1) {
                var el = document.getElementById('featured');
                if (el)
                    setTimeout(function () {
                        el.scrollIntoView({behavior: 'smooth', block: 'start'});
                    }, 100);
            }

            // Fix user dropdown position
            var userDropdown = document.querySelector('.user-dropdown-menu');
            if (userDropdown) {
                var parent = userDropdown.parentElement;
                parent.addEventListener('mouseenter', function () {
                    var rect = parent.getBoundingClientRect();
                    var inner = userDropdown.querySelector('.dropdown-menu-inner');
                    var menuWidth = inner ? inner.offsetWidth : 200;
                    if (rect.left + menuWidth > window.innerWidth) {
                        userDropdown.style.left = 'auto';
                        userDropdown.style.right = '0';
                    } else {
                        userDropdown.style.left = '0';
                        userDropdown.style.right = 'auto';
                    }
                });
            }

            // Đếm ngược cho các thẻ Flash Drop "Sắp mở bán" ở trang chủ
            (function () {
                var els = document.querySelectorAll('.flashdrop-item-status.countdown');
                if (els.length === 0)
                    return;
                function tick() {
                    var now = Date.now();
                    els.forEach(function (el) {
                        var diff = parseInt(el.dataset.dropTime, 10) - now;
                        if (diff <= 0) {
                            window.location.reload();
                            return;
                        }
                        var h = Math.floor(diff / 3600000);
                        var m = Math.floor((diff % 3600000) / 60000);
                        var s = Math.floor((diff % 60000) / 1000);
                        el.textContent =
                                String(h).padStart(2, '0') + ':' +
                                String(m).padStart(2, '0') + ':' +
                                String(s).padStart(2, '0');
                    });
                }
                tick();
                setInterval(tick, 1000);
            })();
        </script>
    </body>
</html>