<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.User,model.Product,model.Brand,model.Category" %>
<%@ page import="dao.ProductDAO,dao.BrandDAO,dao.CategoryDAO" %>
<%@ page import="java.util.List,java.util.ArrayList" %>
<%@ page import="java.text.DecimalFormat,java.text.SimpleDateFormat" %>
<% User currentUser=(User) session.getAttribute("user"); if (currentUser==null ||
    currentUser.getRoleId() !=1) { response.sendRedirect(request.getContextPath()
    + "/view/login.jsp" ); return; } ProductDAO productDao=new ProductDAO(); BrandDAO brandDao=new
    BrandDAO(); CategoryDAO catDao=new CategoryDAO(); List<Product> allProducts =
    productDao.getAllProductsForAdmin();
    List<Brand> brands = brandDao.getActiveBrands();
        List<Category> categories = catDao.getActiveCategories();

            // Edit mode
            int editId = -1;
            try { editId = Integer.parseInt(request.getParameter("editId")); } catch (Exception
            ignored) {}
            Product editProduct = editId != -1 ? productDao.getProductById(editId) : null;
            SimpleDateFormat dtLocalFmt = new SimpleDateFormat("yyyy-MM-dd'T'HH:mm");

            // Pagination — dùng tên "pg" tránh conflict với implicit "page"
            final int PAGE_SIZE = 12;
            int total = allProducts.size();
            int totalPages = total == 0 ? 1 : (int) Math.ceil((double) total / PAGE_SIZE);
            int pg = 1;
            try { pg = Integer.parseInt(request.getParameter("pg")); } catch (Exception ignored) {}
            if (pg < 1) pg=1; if (pg> totalPages) pg = totalPages;

                int from = (pg - 1) * PAGE_SIZE;
                int to = Math.min(from + PAGE_SIZE, total);
                List<Product> pageProducts = total > 0 ? allProducts.subList(from, to) : new
                    ArrayList<>();

                        // Toast message
                        String successMsg = request.getParameter("success");
                        String errorMsg = request.getParameter("error");

                        DecimalFormat fmt = new DecimalFormat("#,###");
%>
<!DOCTYPE html>
<html lang="vi">

    <head>
        <meta charset="UTF-8" />
        <title>Admin — Quản lý sản phẩm</title>
        <link rel="stylesheet"
              href="<%= request.getContextPath() %>/assets/css/admin.css" />
        <link rel="stylesheet"
              href="<%= request.getContextPath() %>/assets/css/admincrud.css" />
        <style>
            .toast {
                position: fixed;
                top: 20px;
                right: 20px;
                padding: 12px 20px;
                border-radius: 8px;
                font-size: 13px;
                font-weight: 600;
                z-index: 9999;
                box-shadow: 0 8px 24px rgba(0, 0, 0, .5);
                animation: toastIn .3s ease, toastOut .4s ease 2.6s forwards;
            }

            .toast-success {
                background: #051a0e;
                border: 1px solid rgba(74, 222, 128, .3);
                color: #4ade80;
            }

            .toast-error {
                background: #1a0505;
                border: 1px solid rgba(227, 30, 36, .3);
                color: #f87171;
            }

            @keyframes toastIn {
                from {
                    transform: translateX(110%);
                    opacity: 0
                }

                to {
                    transform: translateX(0);
                    opacity: 1
                }
            }

            @keyframes toastOut {
                from {
                    opacity: 1
                }

                to {
                    opacity: 0;
                    pointer-events: none
                }
            }

            .pagination {
                display: flex;
                align-items: center;
                justify-content: center;
                gap: 6px;
                padding: 20px 0 4px;
            }

            .pg-btn {
                display: inline-flex;
                align-items: center;
                justify-content: center;
                width: 34px;
                height: 34px;
                background: #1a1a1a;
                border: 1px solid #2a2a2a;
                border-radius: 6px;
                color: #aaa;
                font-size: 13px;
                font-weight: 600;
                text-decoration: none;
                transition: background .15s, color .15s;
            }

            .pg-btn:hover {
                background: #2a2a2a;
                color: #fff;
            }

            .pg-btn.on {
                background: #e31e24;
                border-color: #e31e24;
                color: #fff;
                pointer-events: none;
            }

            .pg-btn.off {
                opacity: .3;
                pointer-events: none;
            }

            .pg-info {
                font-size: 12px;
                color: #555;
                margin: 0 8px;
            }
        </style>
    </head>

    <body>

        <% if (successMsg !=null && !successMsg.isEmpty()) { %>
        <div class="toast toast-success">✓ <%= successMsg %>
        </div>
        <% } else if (errorMsg !=null && !errorMsg.isEmpty()) { %>
        <div class="toast toast-error">✕ <%= errorMsg %>
        </div>
        <% } %>

        <div class="admin-topbar">
            <a href="dashboard.jsp"
               class="logo">Kelvino<span>Sport</span>
                <small>Admin</small></a>
            <div class="right">
                <%= currentUser.getFullName() %>
                <a
                    href="<%= request.getContextPath() %>/LogoutServlet">Đăng
                    xuất</a>
            </div>
        </div>

        <div class="admin-layout">
            <aside class="admin-sidebar">
                <a href="dashboard.jsp">Dashboard</a>
                <a href="products.jsp" class="active">Quản lý sản
                    phẩm</a>
                <a href="brands.jsp">Quản lý hãng</a>
                <a href="categories.jsp">Quản lý danh mục</a>
                <a href="orders.jsp">Quản lý đơn hàng</a>
                <a href="users.jsp">Quản lý người dùng</a>
            </aside>

            <main class="admin-content">
                <h2>Quản lý sản phẩm
                    <span
                        style="font-size:13px;color:#555;font-weight:400;text-transform:none;letter-spacing:0;">
                        (<%= total %> sản phẩm)
                    </span>
                </h2>

                <!-- Form thêm / sửa -->
                <div class="crud-form-box">
                    <h4>
                        <%= editProduct !=null ? "✏ Sửa sản phẩm"
                                                                                : "+ Thêm sản phẩm mới" %>
                    </h4>
                    <form
                        action="<%= request.getContextPath() %>/AdminProductServlet"
                        method="post" enctype="multipart/form-data">
                        <input type="hidden" name="action"
                               value="<%= editProduct != null ? "update" : "insert" %>" />
                        <% if (editProduct !=null) { %>
                        <input type="hidden" name="productId"
                               value="<%= editProduct.getProductId() %>" />
                        <% } %>
                        <div class="form-product-main">
                            <div class="form-fields-col">
                                <div class="form-row">
                                    <div class="form-group">
                                        <label>Tên sản phẩm
                                            *</label>
                                        <input type="text"
                                               name="productName"
                                               required
                                               placeholder="Tên sản phẩm"
                                               value="<%= editProduct != null ? editProduct.getProductName() : "" %>" />
                                    </div>
                                    <div class="form-group">
                                        <label>Giá (VNĐ) *</label>
                                        <input type="number"
                                               name="price" min="0"
                                               required placeholder="0"
                                               value="<%= editProduct != null ? (int)editProduct.getPrice() : "" %>" />
                                    </div>
                                </div>
                                <div class="form-row">
                                    <div class="form-group">
                                        <label>Hãng *</label>
                                        <select name="brandId"
                                                required>
                                            <option value="">-- Chọn
                                                hãng --</option>
                                                <% for (Brand b :
                                                                                                            brands) { %>
                                            <option
                                                value="<%= b.getBrandId() %>"
                                                <%=(editProduct
                                                !=null &&
                                                editProduct.getBrandId()==b.getBrandId())
                                                ? "selected"
                                                : "" %>>
                                                <%= b.getBrandName()
                                                %>
                                            </option>
                                            <% } %>
                                        </select>
                                    </div>
                                    <div class="form-group">
                                        <label>Danh mục *</label>
                                        <select name="categoryId"
                                                required>
                                            <option value="">-- Chọn
                                                danh mục --</option>
                                                <% for (Category cat :
                                                                                                            categories) { %>
                                            <option
                                                value="<%= cat.getCategoryId() %>"
                                                <%=(editProduct
                                                !=null &&
                                                editProduct.getCategoryId()==cat.getCategoryId())
                                                ? "selected"
                                                : "" %>>
                                                <%= cat.getCategoryName()
                                                %>
                                            </option>
                                            <% } %>
                                        </select>
                                    </div>
                                </div>
                                <div class="form-row">
                                    <div class="form-group">
                                        <label>Tồn kho *</label>
                                        <input type="number"
                                               name="stock" min="0"
                                               required
                                               value="<%= editProduct != null ? editProduct.getStock() : 0 %>" />
                                    </div>
                                </div>

                                <div class="flashdrop-box">
                                    <label class="flashdrop-toggle">
                                        <input type="checkbox" name="dropEnabled"
                                               id="dropEnabledChk"
                                               onchange="toggleDropFields(this.checked)"
                                               <%= (editProduct != null && editProduct.isFlashDrop()) ? "checked" : "" %> />
                                        <span>🔥 Bật Flash Drop — Limited Edition</span>
                                    </label>
                                    <div class="flashdrop-fields"
                                         id="dropFields"
                                         style="<%= (editProduct != null && editProduct.isFlashDrop()) ? "" : "display:none;" %>">
                                        <small style="color:#888;font-size:11px;display:block;margin-bottom:10px;">
                                            Sản phẩm Limited Edition mở bán đúng giờ — số suất riêng biệt, không liên quan đến tồn kho thường.
                                        </small>
                                        <div class="form-row">
                                            <div class="form-group">
                                                <label>Thời điểm mở bán</label>
                                                <input type="datetime-local"
                                                       name="dropStartTime"
                                                       value="<%= (editProduct != null && editProduct.getDropStartTime() != null) ? dtLocalFmt.format(editProduct.getDropStartTime()) : "" %>" />
                                                <small style="color:#666;font-size:11px;margin-top:3px;display:block;">Để trống = mở bán ngay khi lưu</small>
                                            </div>
                                            <div class="form-group">
                                                <label>Số suất Limited (riêng biệt)</label>
                                                <input type="number" min="1"
                                                       name="dropQuantity"
                                                       placeholder="VD: 10"
                                                       value="<%= (editProduct != null && editProduct.getDropQuantity() != null) ? editProduct.getDropQuantity() : "" %>" />
                                                <small style="color:#666;font-size:11px;margin-top:3px;display:block;">Chỉ N người đầu tiên mua được khi đến giờ</small>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </div>
                            <div class="form-image-col">
                                <label>Hình ảnh sản phẩm</label>
                                <div class="image-upload-box"
                                     id="imageUploadBox"
                                     onclick="document.getElementById('imageFileInput').click()">
                                    <img id="imgPreview"
                                         src="<%= (editProduct != null && editProduct.getImageUrl() != null) ? request.getContextPath() + "/" + editProduct.getImageUrl() : "" %>"
                                         alt="Xem trước"
                                         style="<%= (editProduct != null && editProduct.getImageUrl() != null) ? "" : "display:none;" %>" />
                                    <div class="image-upload-placeholder"
                                         id="imgPlaceholder"
                                         style="<%= (editProduct != null && editProduct.getImageUrl() != null) ? "display:none;" : "" %>">
                                        <svg width="22" height="22" viewBox="0 0 24 24" fill="none"
                                             stroke="#666" stroke-width="1.6">
                                        <path d="M12 16V4M12 4l-4 4M12 4l4 4" stroke-linecap="round" stroke-linejoin="round"/>
                                        <path d="M4 16v3a1 1 0 0 0 1 1h14a1 1 0 0 0 1-1v-3" stroke-linecap="round" stroke-linejoin="round"/>
                                        </svg>
                                        <span>Chọn ảnh sản phẩm</span>
                                        <small>JPG, PNG, WEBP — tối đa 5MB</small>
                                    </div>
                                    <div class="image-upload-overlay">Đổi ảnh</div>
                                </div>
                                <a href="javascript:void(0)" id="imgRemoveBtn"
                                   class="image-remove-link"
                                   onclick="event.stopPropagation(); removeProductImage()"
                                   style="<%= (editProduct != null && editProduct.getImageUrl() != null) ? "" : "display:none;" %>">Xóa ảnh</a>
                                <input type="file" id="imageFileInput"
                                       name="imageFile"
                                       accept="image/png,image/jpeg,image/jpg,image/webp"
                                       style="display:none;"
                                       onchange="previewProductImage(this)" />
                                <input type="hidden"
                                       name="oldImageUrl"
                                       id="oldImageUrl"
                                       value="<%= (editProduct != null && editProduct.getImageUrl() != null) ? editProduct.getImageUrl() : "" %>" />
                            </div>
                        </div>
                        <div class="form-group">
                            <label>Mô tả</label>
                            <textarea name="description"
                                      rows="3"
                                      placeholder="Mô tả sản phẩm..."><%= (editProduct != null && editProduct.getDescription() != null) ? editProduct.getDescription() : "" %></textarea>
                        </div>
                        <div class="form-actions">
                            <button type="submit"
                                    class="btn-primary">
                                <%= editProduct !=null
                                    ? "Cập nhật"
                                    : "Thêm mới" %>
                            </button>
                            <% if (editProduct !=null) { %>
                            <a href="products.jsp"
                               class="btn-secondary">Hủy</a>
                            <% } %>
                        </div>
                    </form>
                </div>

                <!-- Bảng danh sách -->
                <div class="admin-table-box">
                    <table>
                        <thead>
                            <tr>
                                <th>#</th>
                                <th>Ảnh</th>
                                <th>Tên sản phẩm</th>
                                <th>Hãng</th>
                                <th>Danh mục</th>
                                <th>Giá</th>
                                <th>Kho</th>
                                <th>Trạng thái</th>
                                <th>Hành động</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% if (pageProducts.isEmpty()) { %>
                            <tr>
                                <td colspan="9"
                                    style="text-align:center;color:#555;padding:32px;">
                                    Chưa có sản phẩm nào.
                                </td>
                            </tr>
                            <% } else { for (Product prod :
                                                                                        pageProducts) { %>
                            <tr>
                                <td>
                                    <%= prod.getProductId()
                                    %>
                                </td>
                                <td>
                                    <% if (prod.getImageUrl() != null && !prod.getImageUrl().isEmpty()) { %>
                                    <img src="<%= request.getContextPath() %>/<%= prod.getImageUrl() %>"
                                         alt="<%= prod.getProductName() %>"
                                         style="width:48px;height:48px;object-fit:cover;border-radius:6px;border:1px solid #2a2a2a;" />
                                    <% } else { %>
                                    <span style="color:#555;font-size:12px;">Không có</span>
                                    <% } %>
                                </td>
                                <td>
                                    <%= prod.getProductName()
                                    %>
                                    <% if (prod.isFlashDrop()) { %>
                                    <% if (prod.isDropLive() && !prod.isDropSoldOut()) { %>
                                    <span class="badge-drop live">🔥 Đang mở bán</span>
                                    <% } else if (prod.isDropSoldOut()) { %>
                                    <span class="badge-drop">🔥 Đã hết suất</span>
                                    <% } else { %>
                                    <span class="badge-drop">🔥 <%= dtLocalFmt.format(prod.getDropStartTime()).replace("T", " ") %></span>
                                    <% } %>
                                    <% } %>
                                </td>
                                <td>
                                    <%= prod.getBrandName()
                                    %>
                                </td>
                                <td>
                                    <%= prod.getCategoryName()
                                    %>
                                </td>
                                <td>
                                    <%= fmt.format(prod.getPrice())
                                    %>đ
                                </td>
                                <td>
                                    <%= prod.getStock() %>
                                </td>
                                <td>
                                    <span
                                        class="badge-status <%= prod.isStatus() ? "active" : "inactive" %>">
                                        <%= prod.isStatus()
                                            ? "Đang bán"
                                            : "Đã ẩn" %>
                                    </span>
                                </td>
                                <td class="action-col">
                                    <a href="products.jsp?editId=<%= prod.getProductId() %>&pg=<%= pg %>"
                                       class="btn-edit">Sửa</a>
                                    <form
                                        action="<%= request.getContextPath() %>/AdminProductServlet"
                                        method="post"
                                        style="display:inline;">
                                        <input type="hidden"
                                               name="action"
                                               value="toggleStatus" />
                                        <input type="hidden"
                                               name="productId"
                                               value="<%= prod.getProductId() %>" />
                                        <input type="hidden"
                                               name="currentStatus"
                                               value="<%= prod.isStatus() %>" />
                                        <button
                                            type="submit"
                                            class="<%= prod.isStatus() ? "btn-hide" : "btn-show" %>">
                                            <%= prod.isStatus()
                                                ? "Ẩn"
                                                : "Hiện" %>
                                        </button>
                                    </form>
                                </td>
                            </tr>
                            <% } } %>
                        </tbody>
                    </table>
                </div>

                <!-- Pagination -->
                <% if (totalPages> 1) { %>
                <div class="pagination">
                    <!-- Nút về trang đầu -->
                    <a href="products.jsp?pg=1"
                       class="pg-btn <%= pg <= 1 ? " off" : ""
                       %>" title="Trang đầu">«</a>
                    <!-- Nút trang trước -->
                    <a href="products.jsp?pg=<%= pg - 1 %>"
                       class="pg-btn <%= pg <= 1 ? " off" : ""
                       %>">‹</a>

                    <% for (int i=1; i <=totalPages; i++) { %>
                    <a href="products.jsp?pg=<%= i %>"
                       class="pg-btn <%= i == pg ? " on"
                                                                                    : "" %>"><%= i %></a>
                    <% } %>

                    <!-- Nút trang sau -->
                    <a href="products.jsp?pg=<%= pg + 1 %>"
                       class="pg-btn <%= pg >= totalPages ? "off" : "" %>">›</a>
                    <!-- Nút về trang cuối -->
                    <a href="products.jsp?pg=<%= totalPages %>"
                       class="pg-btn <%= pg >= totalPages ? "off" : "" %>" title="Trang
                       cuối">»</a>

                    <!-- Ô nhập số trang -->
                    <form method="get"
                          action="products.jsp"
                          style="display:flex;align-items:center;gap:6px;margin-left:8px;">
                        <span class="pg-info">Đến
                            trang</span>
                        <input type="number" name="pg"
                               min="1"
                               max="<%= totalPages %>"
                               value="<%= pg %>" style="width:52px;background:#1a1a1a;border:1px solid #2a2a2a;border-radius:6px;
                               color:#fff;padding:6px 8px;font-size:13px;text-align:center;outline:none;"
                               onkeydown="if (event.key === 'Enter') {
                                                                                                        this.form.submit();
                                                                                                    }" />
                        <button type="submit" style="background:#e31e24;border:none;color:#fff;padding:6px 12px;
                                border-radius:6px;font-size:12px;font-weight:700;cursor:pointer;">
                            Đi
                        </button>
                    </form>

                    <span class="pg-info"
                          style="margin-left:4px;">| Trang
                        <%= pg %>/<%= totalPages %> (<%=
                                                                                                    total %> SP)</span>
                </div>
                <% } %>

            </main>
        </div>

        <script>
            function toggleDropFields(checked) {
                document.getElementById('dropFields').style.display = checked ? 'block' : 'none';
            }

            function previewProductImage(input) {
                const img = document.getElementById('imgPreview');
                const placeholder = document.getElementById('imgPlaceholder');
                const removeBtn = document.getElementById('imgRemoveBtn');
                if (input.files && input.files[0]) {
                    const reader = new FileReader();
                    reader.onload = e => {
                        img.src = e.target.result;
                        img.style.display = 'block';
                        placeholder.style.display = 'none';
                        removeBtn.style.display = 'inline-block';
                    };
                    reader.readAsDataURL(input.files[0]);
                }
            }

            function removeProductImage() {
                const img = document.getElementById('imgPreview');
                const placeholder = document.getElementById('imgPlaceholder');
                const removeBtn = document.getElementById('imgRemoveBtn');
                const fileInput = document.getElementById('imageFileInput');
                const oldImageUrl = document.getElementById('oldImageUrl');

                img.src = '';
                img.style.display = 'none';
                placeholder.style.display = 'flex';
                removeBtn.style.display = 'none';
                fileInput.value = '';
                oldImageUrl.value = '';
            }
        </script>
    </body>

</html>