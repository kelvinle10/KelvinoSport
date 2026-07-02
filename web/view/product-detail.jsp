<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.User,model.Product,model.Review,model.CartItem" %>
<%@ page import="dao.ProductDAO,dao.ReviewDAO,dao.CartDAO,dao.OrderDAO" %>
<%@ page import="java.util.List" %>
<%@ page import="java.text.DecimalFormat,java.text.SimpleDateFormat" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null) { response.sendRedirect("login.jsp"); return; }

    int productId = -1;
    try { productId = Integer.parseInt(request.getParameter("productId")); } catch (Exception ignored) {}

    ProductDAO productDao = new ProductDAO();
    Product product = productId != -1 ? productDao.getProductById(productId) : null;
    if (product == null) { response.sendRedirect("home.jsp"); return; }

    ReviewDAO reviewDao = new ReviewDAO();
    List<Review> reviews = reviewDao.getReviewsByProductId(productId);
    double avgRating     = reviewDao.getAverageRating(productId);
    int reviewCount      = reviewDao.getReviewCount(productId);
    int filledStars      = (int) Math.round(avgRating);

    // Phân phối số sao 1-5
    int[] starDist = new int[5];
    for (Review rv : reviews) {
        int s = rv.getRating();
        if (s >= 1 && s <= 5) starDist[s - 1]++;
    }

    // Giỏ hàng header
    CartDAO cartDao = new CartDAO();
    int cartId = cartDao.getOrCreateCartId(user.getUserId());
    List<CartItem> cartItems = cartDao.getCartItems(cartId);
    int cartCount = 0;
    double cartTotal = 0;
    for (CartItem ci : cartItems) {
        cartCount += ci.getQuantity();
        cartTotal += ci.getSubTotal();
    }

    DecimalFormat fmt = new DecimalFormat("#,###");
    SimpleDateFormat sdf = new SimpleDateFormat("dd/MM/yyyy");
    boolean reviewed = "1".equals(request.getParameter("reviewed"));

    // Kiểm tra điều kiện review
    OrderDAO orderDao = new OrderDAO();
    boolean hasPurchased   = orderDao.hasPurchasedProduct(user.getUserId(), productId);
    boolean alreadyReviewed = reviewDao.hasReviewed(user.getUserId(), productId);
    String reviewError     = request.getParameter("reviewError");
%>
<!DOCTYPE html>
<html lang="vi">
    <head>
        <title><%= product.getProductName() %> — KelvinoSport</title>
        <meta charset="UTF-8" />
        <meta name="viewport" content="width=device-width, initial-scale=1.0" />
        <link rel="stylesheet" href="<%= request.getContextPath() %>/assets/css/home.css" />
        <link rel="stylesheet" href="<%= request.getContextPath() %>/assets/css/product-detail.css" />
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
                <a href="home.jsp">Sản phẩm</a>
            </nav>
            <div class="header-icons">
                <span class="user-greeting">
                    Xin chào, <%= user.getFullName().split(" ")[user.getFullName().split(" ").length - 1] %>
                </span>
                <a href="<%= request.getContextPath() %>/view/cart.jsp" class="cart-icon">
                    <svg viewBox="0 0 24 24" width="22" height="22" fill="none" stroke="currentColor" stroke-width="2">
                    <circle cx="9" cy="21" r="1"/><circle cx="20" cy="21" r="1"/>
                    <path d="M1 1h4l2.7 13.4a2 2 0 002 1.6h9.7a2 2 0 002-1.6L23 6H6"/>
                    </svg>
                    <% if (cartCount > 0) { %><span class="badge"><%= cartCount %></span><% } %>
                </a>
                <a href="<%= request.getContextPath() %>/LogoutServlet" class="logout-link">Đăng xuất</a>
            </div>
        </header>

        <div class="detail-wrapper">

            <!-- Breadcrumb -->
            <nav class="breadcrumb">
                <a href="home.jsp">Trang chủ</a>
                <span>›</span>
                <a href="home.jsp?categoryId=<%= product.getCategoryId() %>"><%= product.getCategoryName() %></a>
                <span>›</span>
                <span class="current"><%= product.getProductName() %></span>
            </nav>

            <!-- Product detail -->
            <div class="detail-grid">

                <!-- Ảnh -->
                <div class="detail-img-box">
                    <% if (product.getImageUrl() != null && !product.getImageUrl().trim().isEmpty()) { %>
                    <img src="<%= request.getContextPath() %>/<%= product.getImageUrl() %>" alt="<%= product.getProductName() %>">
                    <% } else { %>
                    <div class="detail-img-placeholder">👟</div>
                    <% } %>
                </div>

                <!-- Thông tin -->
                <div>
                    <p class="detail-brand"><%= product.getBrandName() %></p>
                    <h1 class="detail-name"><%= product.getProductName() %></h1>

                    <div class="detail-rating-row">
                        <span class="detail-stars">
                            <% for (int i = 1; i <= 5; i++) { %><%= i <= filledStars ? "★" : "☆" %><% } %>
                        </span>
                        <span class="detail-avg">
                            <%= reviewCount > 0 ? String.format("%.1f", avgRating) : "—" %>
                        </span>
                        <span class="detail-rcount">(<%= reviewCount %> đánh giá)</span>
                    </div>

                    <div class="detail-price"><%= fmt.format(product.getPrice()) %>đ</div>

                    <% if (product.isFlashDrop()) { %>
                    <div class="flashdrop-panel" id="flashdropPanel"
                         data-drop-time="<%= product.getDropStartTime().getTime() %>"
                         data-product-id="<%= product.getProductId() %>">
                        <% if (!product.isDropLive()) { %>
                        <div class="flashdrop-label">🔥 FLASH DROP — Mở bán giới hạn sau:</div>
                        <div class="flashdrop-countdown" id="flashdropCountdown">--:--:--</div>
                        <% } else if (product.isDropSoldOut()) { %>
                        <div class="flashdrop-label sold-out">🔥 Đợt Flash Drop đã bán hết!</div>
                        <% } else { %>
                        <div class="flashdrop-label live">🔥 ĐANG MỞ BÁN — Còn <%= product.getDropQuantity() %> suất giới hạn!</div>
                        <% } %>
                    </div>
                    <% } %>

                    <% String dropError = request.getParameter("dropError");
                       if (dropError != null) { %>
                    <div class="alert-success" style="background:#1a0505;color:#f87171;border-color:#3a1313;">
                        <%= dropError %>
                    </div>
                    <% } %>

                    <div class="detail-meta">
                        <div class="detail-meta-item">
                            <span class="lbl">Danh mục</span>
                            <span class="val"><%= product.getCategoryName() %></span>
                        </div>
                        <div class="detail-meta-item">
                            <span class="lbl">Thương hiệu</span>
                            <span class="val"><%= product.getBrandName() %></span>
                        </div>
                        <div class="detail-meta-item">
                            <span class="lbl">Tồn kho</span>
                            <span class="val"><%= product.getStock() %></span>
                        </div>
                    </div>

                    <% if (product.getStock() > 0) { %>
                    <span class="stock-badge in-stock">● Còn hàng</span>
                    <% } else { %>
                    <span class="stock-badge out-stock">● Hết hàng</span>
                    <% } %>

                    <% if (product.getDescription() != null && !product.getDescription().trim().isEmpty()) { %>
                    <p class="detail-desc"><%= product.getDescription() %></p>
                    <% } %>

                    <div class="detail-actions">
                        <% if (product.isFlashDrop() && !product.isDropLive()) { %>
                        <button type="button" class="btn-add-cart" disabled>⏳ Chưa đến giờ mở bán</button>
                        <% } else if (product.isFlashDrop() && product.isDropLive() && !product.isDropSoldOut()) { %>
                        <a href="flashdrop-checkout.jsp?productId=<%= product.getProductId() %>"
                           class="btn-add-cart btn-flashdrop" style="flex:1;text-align:center;text-decoration:none;display:inline-block;">
                            🔥 Mua ngay — Flash Drop
                        </a>
                        <% } else if (product.isFlashDrop() && product.isDropSoldOut()) { %>
                        <button type="button" class="btn-add-cart" disabled>😢 Đã hết suất Flash Drop</button>
                        <% } else { %>
                        <form action="<%= request.getContextPath() %>/CartServlet" method="post" style="flex:1;">
                            <input type="hidden" name="productId" value="<%= product.getProductId() %>" />
                            <input type="hidden" name="quantity" value="1" />
                            <button type="submit" class="btn-add-cart"
                                    <%= product.getStock() == 0 ? "disabled" : "" %>>
                                🛒 Thêm vào giỏ hàng
                            </button>
                        </form>
                        <% } %>
                        <a href="home.jsp" class="btn-back-shop">← Mua thêm</a>
                    </div>
                </div>
            </div>

            <!-- Reviews -->
            <div class="reviews-section">
                <h2>Đánh giá sản phẩm</h2>

                <% if (reviewed) { %>
                <div class="alert-success">✓ Cảm ơn bạn đã đánh giá sản phẩm!</div>
                <% } %>
                <% if ("notPurchased".equals(reviewError)) { %>
                <div class="alert-error">Bạn cần mua và nhận hàng thành công mới có thể đánh giá sản phẩm này.</div>
                <% } else if ("alreadyReviewed".equals(reviewError)) { %>
                <div class="alert-error">Bạn đã đánh giá sản phẩm này rồi.</div>
                <% } %>

                <!-- Tổng quan rating -->
                <% if (reviewCount > 0) { %>
                <div class="reviews-overview">
                    <div class="avg-big">
                        <div class="num"><%= String.format("%.1f", avgRating) %></div>
                        <span class="stars">
                            <% for (int i = 1; i <= 5; i++) { %><%= i <= filledStars ? "★" : "☆" %><% } %>
                        </span>
                        <div class="cnt"><%= reviewCount %> đánh giá</div>
                    </div>
                    <div class="star-bars">
                        <% for (int s = 5; s >= 1; s--) {
                            int cnt = starDist[s - 1];
                            int pct = reviewCount > 0 ? (int)((cnt * 100.0) / reviewCount) : 0;
                        %>
                        <div class="star-bar-row">
                            <span class="star-bar-lbl"><%= s %>★</span>
                            <div class="star-bar-track">
                                <div class="star-bar-fill" style="width:<%= pct %>%"></div>
                            </div>
                            <span class="star-bar-cnt"><%= cnt %></span>
                        </div>
                        <% } %>
                    </div>
                </div>
                <% } %>

                <!-- Form viết review -->
                <% if (!hasPurchased) { %>
                <div class="write-review-box" style="text-align:center;padding:28px;">
                    <p style="color:#666;font-size:14px;margin:0 0 12px;">🔒 Chỉ khách hàng đã mua và nhận hàng mới có thể đánh giá.</p>
                    <a href="home.jsp" style="color:#e31e24;font-size:13px;font-weight:600;">Mua sản phẩm này →</a>
                </div>
                <% } else if (alreadyReviewed) { %>
                <div class="write-review-box" style="text-align:center;padding:28px;">
                    <p style="color:#4ade80;font-size:14px;margin:0;">✓ Bạn đã đánh giá sản phẩm này rồi.</p>
                </div>
                <% } else { %>
                <div class="write-review-box">
                    <h4>✍ Viết đánh giá của bạn</h4>
                    <form action="<%= request.getContextPath() %>/ReviewServlet" method="post">
                        <input type="hidden" name="productId" value="<%= product.getProductId() %>" />
                        <input type="hidden" name="rating" id="ratingInput" value="5" />
                        <div class="star-pick" id="starPick">
                            <span data-v="1">★</span>
                            <span data-v="2">★</span>
                            <span data-v="3">★</span>
                            <span data-v="4">★</span>
                            <span data-v="5" class="on">★</span>
                        </div>
                        <p class="rating-label" id="ratingLabel">Xuất sắc (5 sao)</p>
                        <textarea name="comment" class="review-textarea" rows="4"
                                  placeholder="Chia sẻ trải nghiệm của bạn về sản phẩm..."></textarea>
                        <button type="submit" class="btn-submit-review">Gửi đánh giá</button>
                    </form>
                </div>
                <% } %>

                <!-- Danh sách review -->
                <% if (reviews.isEmpty()) { %>
                <div class="no-reviews">Chưa có đánh giá nào. Hãy là người đầu tiên!</div>
                <% } else { %>
                <div class="review-list">
                    <% for (Review rv : reviews) {
                        String initials = (rv.getUserName() != null && !rv.getUserName().isEmpty())
                            ? rv.getUserName().substring(0, 1).toUpperCase() : "?";
                    %>
                    <div class="review-card">
                        <div class="review-header">
                            <div class="reviewer-info">
                                <div class="reviewer-avatar"><%= initials %></div>
                                <div>
                                    <div class="reviewer-name"><%= rv.getUserName() %></div>
                                    <div class="review-date">
                                        <%= rv.getCreatedDate() != null ? sdf.format(rv.getCreatedDate()) : "" %>
                                    </div>
                                </div>
                            </div>
                            <div class="review-stars">
                                <% for (int i = 1; i <= 5; i++) { %><%= i <= rv.getRating() ? "★" : "☆" %><% } %>
                            </div>
                        </div>
                        <% if (rv.getComment() != null && !rv.getComment().trim().isEmpty()) { %>
                        <p class="review-comment"><%= rv.getComment() %></p>
                        <% } %>

                        <%-- Nút Sửa/Xóa chỉ hiện với chủ review --%>
                        <% if (rv.getUserId() == user.getUserId()) { %>
                        <div style="display:flex;gap:8px;margin-top:10px;">
                            <form action="<%= request.getContextPath() %>/ReviewManageServlet" method="post">
                                <input type="hidden" name="action"    value="delete" />
                                <input type="hidden" name="reviewId"  value="<%= rv.getReviewId() %>" />
                                <input type="hidden" name="productId" value="<%= product.getProductId() %>" />
                                <button type="submit"
                                        style="background:none;border:1px solid #3a1414;color:#f87171;border-radius:6px;padding:4px 12px;font-size:12px;cursor:pointer;font-family:inherit;"
                                        onclick="return confirm('Xóa đánh giá này?')">Xóa</button>
                            </form>
                            <button type="button"
                                    onclick="document.getElementById('editForm_<%= rv.getReviewId() %>').style.display='block';this.style.display='none';"
                                    style="background:none;border:1px solid #2a2a2a;color:#aaa;border-radius:6px;padding:4px 12px;font-size:12px;cursor:pointer;">
                                Sửa
                            </button>
                        </div>
                        <form id="editForm_<%= rv.getReviewId() %>"
                              action="<%= request.getContextPath() %>/ReviewManageServlet" method="post"
                              style="display:none;margin-top:12px;">
                            <input type="hidden" name="action"    value="update" />
                            <input type="hidden" name="reviewId"  value="<%= rv.getReviewId() %>" />
                            <input type="hidden" name="productId" value="<%= product.getProductId() %>" />
                            <input type="hidden" name="rating" id="eRating_<%= rv.getReviewId() %>" value="<%= rv.getRating() %>" />
                            <div id="eStars_<%= rv.getReviewId() %>" style="display:flex;gap:4px;margin-bottom:8px;">
                                <% for (int s = 1; s <= 5; s++) { %>
                                <span style="font-size:24px;cursor:pointer;color:<%= s <= rv.getRating() ? "#f5a623" : "#2a2a2a" %>;"
                                      onclick="setER(<%= rv.getReviewId() %>,<%= s %>)">★</span>
                                <% } %>
                            </div>
                            <textarea name="comment" rows="3" class="review-textarea"><%= rv.getComment() != null ? rv.getComment() : "" %></textarea>
                            <div style="display:flex;gap:8px;margin-top:8px;">
                                <button type="submit" class="btn-submit-review">Lưu</button>
                                <button type="button"
                                        onclick="document.getElementById('editForm_<%= rv.getReviewId() %>').style.display='none';"
                                        style="background:#1e1e1e;border:1px solid #2a2a2a;color:#aaa;border-radius:8px;padding:8px 16px;font-size:13px;cursor:pointer;">
                                    Hủy
                                </button>
                            </div>
                        </form>
                        <% } %>
                    </div>
                    <% } %>
                </div>
                <% } %>
            </div>
        </div>

        <script>
            var stars = document.querySelectorAll('#starPick span');
            var labels = ['', 'Tệ', 'Không tốt', 'Bình thường', 'Tốt', 'Xuất sắc'];

            function setRating(v) {
                document.getElementById('ratingInput').value = v;
                document.getElementById('ratingLabel').textContent = labels[v] + ' (' + v + ' sao)';
                stars.forEach(function (s) {
                    s.classList.toggle('on', parseInt(s.dataset.v) <= v);
                });
            }

            stars.forEach(function (s) {
                s.addEventListener('click', function () {
                    setRating(parseInt(s.dataset.v));
                });
                s.addEventListener('mouseenter', function () {
                    var v = parseInt(s.dataset.v);
                    stars.forEach(function (x) {
                        x.classList.toggle('on', parseInt(x.dataset.v) <= v);
                    });
                });
            });

            document.getElementById('starPick').addEventListener('mouseleave', function () {
                setRating(parseInt(document.getElementById('ratingInput').value));
            });

            // Sửa rating trong form edit
            function setER(reviewId, val) {
                document.getElementById('eRating_' + reviewId).value = val;
                var stars = document.querySelectorAll('#eStars_' + reviewId + ' span');
                stars.forEach(function(s, i) {
                    s.style.color = i < val ? '#f5a623' : '#2a2a2a';
                });
            }
        </script>

        <% if (product.isFlashDrop() && !product.isDropLive()) { %>
        <script>
            // Đếm ngược tới giờ mở bán Flash Drop. Dùng timestamp lấy từ server
            // (data-drop-time, render sẵn khi load trang) để tránh trường hợp
            // khách chỉnh giờ máy local nhằm "qua mặt" đồng hồ đếm ngược.
            (function () {
                var panel = document.getElementById('flashdropPanel');
                var countdownEl = document.getElementById('flashdropCountdown');
                var dropTime = parseInt(panel.dataset.dropTime, 10);

                function tick() {
                    var now = Date.now();
                    var diff = dropTime - now;

                    if (diff <= 0) {
                        // Đến giờ — gọi lại server để xác nhận chắc chắn (không tin
                        // tưởng tuyệt đối vào đồng hồ phía client) rồi tải lại trang
                        // để hiện nút "Mua ngay".
                        clearInterval(timer);
                        countdownEl.textContent = 'Đang mở bán...';
                        window.location.reload();
                        return;
                    }

                    var h = Math.floor(diff / 3600000);
                    var m = Math.floor((diff % 3600000) / 60000);
                    var s = Math.floor((diff % 60000) / 1000);
                    countdownEl.textContent =
                            String(h).padStart(2, '0') + ':' +
                            String(m).padStart(2, '0') + ':' +
                            String(s).padStart(2, '0');
                }

                tick();
                var timer = setInterval(tick, 1000);
            })();
        </script>
        <% } %>

    </body>
</html>
