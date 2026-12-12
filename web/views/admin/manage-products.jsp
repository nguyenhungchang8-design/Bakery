<%@ page contentType="text/html" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%-- Dữ liệu lấy từ AdminProductServlet (/admin/products). Mở trực tiếp file JSP thì chuyển sang servlet. --%>
<c:if test="${empty requestScope.productsLoaded}">
    <c:redirect url="/admin/products" />
</c:if>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Quản lý Sản phẩm &amp; Danh mục - Admin</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/bootstrap/bootstrap.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/common/base.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/admin/admin.css">
</head>
<body>
    <c:set var="ctx" value="${pageContext.request.contextPath}" />
    <c:set var="defaultImg" value="${ctx}/picture/products/classic-vanilla-cake.png" />
    <div class="container-fluid">
        <div class="row">
            <jsp:include page="/views/layout/admin-sidebar.jsp">
                <jsp:param name="activeMenu" value="products" />
            </jsp:include>

            <main class="col-lg-10 p-4 p-lg-5">
                <h2 class="fw-bold mb-1">Quản Lý Sản Phẩm &amp; Danh Mục</h2>
                <p class="font-mono small text-muted mb-4">Quản lý danh mục bánh (`categories`) và sản phẩm kèm tùy chọn (`products`)</p>

                <c:if test="${not empty requestScope.flashSuccess}">
                    <div class="alert alert-success rounded-0 font-mono small py-2" role="alert"><c:out value="${requestScope.flashSuccess}" /></div>
                </c:if>
                <c:if test="${not empty requestScope.flashError}">
                    <div class="alert alert-danger rounded-0 font-mono small py-2" role="alert"><c:out value="${requestScope.flashError}" /></div>
                </c:if>

                <!-- Tabs chuyển đổi Sản phẩm / Danh mục -->
                <div class="d-flex gap-2 mb-4">
                    <button type="button" class="tab-btn ${activeTab eq 'products' ? 'active' : ''}" id="tabBtnProducts" onclick="switchPanel('products')">
                        Sản phẩm (${products.size()})
                    </button>
                    <button type="button" class="tab-btn ${activeTab eq 'categories' ? 'active' : ''}" id="tabBtnCategories" onclick="switchPanel('categories')">
                        Danh mục (${categories.size()})
                    </button>
                </div>

                <!-- PANEL 1: SẢN PHẨM -->
                <div id="panelProducts" class="${activeTab eq 'products' ? '' : 'd-none'}">
                    <form action="${ctx}/admin/products" method="post" enctype="multipart/form-data"
                          class="border p-3 mb-4 font-mono small" style="background: #f0ede6; border-color: #dcd6ca !important;">
                        <input type="hidden" name="action" value="create">
                        <div class="row g-2 align-items-center">
                            <div class="col-md-3">
                                <input type="text" name="name" maxlength="200" class="form-control form-control-sm form-control-mono" placeholder="Tên sản phẩm..." required>
                            </div>
                            <div class="col-md-2">
                                <select name="categoryId" class="form-select form-select-sm form-control-mono" required>
                                    <c:forEach var="c" items="${categories}">
                                        <option value="${c.id}"><c:out value="${c.name}" /></option>
                                    </c:forEach>
                                </select>
                            </div>
                            <div class="col-md-2">
                                <input type="number" name="price" min="0" step="1000" class="form-control form-control-sm form-control-mono" placeholder="Giá (VNĐ)" required>
                            </div>
                            <div class="col-md-1">
                                <input type="number" name="stock" min="0" class="form-control form-control-sm form-control-mono" placeholder="Kho" value="20">
                            </div>
                            <div class="col-md-3">
                                <input type="text" name="options" maxlength="200" class="form-control form-control-sm form-control-mono" placeholder="Tùy chọn (cách nhau dấu phẩy)">
                            </div>
                            <div class="col-md-1">
                                <button type="submit" class="btn-dark-rect w-100">+ Thêm</button>
                            </div>
                            <div class="col-md-5">
                                <input type="file" name="image" accept="image/png,image/jpeg,image/gif,image/webp" class="form-control form-control-sm form-control-mono" title="Chọn ảnh bánh từ máy (tối đa 5MB)">
                            </div>
                            <div class="col-md-7">
                                <input type="text" name="description" class="form-control form-control-sm form-control-mono" placeholder="Mô tả sản phẩm (không bắt buộc)">
                            </div>
                        </div>
                    </form>

                    <div class="d-flex flex-wrap gap-2 mb-3">
                        <input type="text" id="prodSearch" class="form-control form-control-sm form-control-mono" style="max-width: 240px;" placeholder="Tìm sản phẩm...">
                        <select id="prodCatFilter" class="form-select form-select-sm form-control-mono" style="max-width: 210px;">
                            <option value="all">Tất cả danh mục</option>
                            <c:forEach var="c" items="${categories}">
                                <option value="${c.id}"><c:out value="${c.name}" /></option>
                            </c:forEach>
                        </select>
                        <select id="prodStockFilter" class="form-select form-select-sm form-control-mono" style="max-width: 190px;">
                            <option value="all">Tất cả tồn kho</option>
                            <option value="low">Sắp hết (1 - 14)</option>
                            <option value="out">Hết hàng (0)</option>
                        </select>
                    </div>

                    <div class="table-responsive border" style="border-color: #dcd6ca !important; background: #f0ede6;">
                        <table class="table table-hover align-middle mb-0 font-mono small">
                            <thead style="border-bottom: 1px solid #1a1917;">
                                <tr>
                                    <th>ID</th>
                                    <th>Ảnh</th>
                                    <th>Tên bánh</th>
                                    <th>Danh mục</th>
                                    <th>Tùy chọn (options)</th>
                                    <th>Giá</th>
                                    <th>Kho</th>
                                    <th>Trạng thái</th>
                                    <th class="text-end">Thao tác</th>
                                </tr>
                            </thead>
                            <tbody id="prodBody">
                                <c:forEach var="p" items="${products}">
                                    <tr class="prod-row"
                                        data-name="<c:out value='${p.name}' />"
                                        data-cat="${p.categoryId}"
                                        data-stock="${p.stock}">
                                        <td>#${p.id}</td>
                                        <td><img class="prod-thumb" src="${ctx}${empty p.imageUrl ? '/picture/products/classic-vanilla-cake.png' : p.imageUrl}" alt="<c:out value='${p.name}' />" onerror="this.onerror=null;this.src='${ctx}/picture/products/classic-vanilla-cake.png';"></td>
                                        <td class="fw-bold"><c:out value="${p.name}" /></td>
                                        <td><c:out value="${p.categoryName}" /></td>
                                        <td class="text-muted"><c:out value="${empty p.options ? '-' : p.options}" /></td>
                                        <td><fmt:formatNumber value="${p.price}" type="number" maxFractionDigits="0" />₫</td>
                                        <td>
                                            <c:choose>
                                                <c:when test="${p.stock <= 0}"><span class="stock-pill stock-out">0</span></c:when>
                                                <c:when test="${p.stock <= 14}"><span class="stock-pill stock-low">${p.stock}</span></c:when>
                                                <c:otherwise><span class="stock-pill stock-ok">${p.stock}</span></c:otherwise>
                                            </c:choose>
                                        </td>
                                        <td>
                                            <c:choose>
                                                <c:when test="${p.active}"><span class="badge bg-success rounded-0 status-badge">Đang bán</span></c:when>
                                                <c:otherwise><span class="badge bg-secondary rounded-0 status-badge">Đã ẩn</span></c:otherwise>
                                            </c:choose>
                                        </td>
                                        <td class="text-end" style="white-space:nowrap;">
                                            <button type="button" class="btn-outline-rect me-1 js-restock"
                                                    data-id="${p.id}" data-name="<c:out value='${p.name}' />" data-stock="${p.stock}">+ Kho</button>
                                            <button type="button" class="btn-outline-rect me-1 js-edit-prod"
                                                    data-id="${p.id}"
                                                    data-name="<c:out value='${p.name}' />"
                                                    data-cat="${p.categoryId}"
                                                    data-price="${p.price.toBigInteger()}"
                                                    data-stock="${p.stock}"
                                                    data-options="<c:out value='${p.options}' />"
                                                    data-desc="<c:out value='${p.description}' />">Sửa</button>
                                            <form action="${ctx}/admin/products" method="post" class="d-inline">
                                                <input type="hidden" name="action" value="toggle">
                                                <input type="hidden" name="id" value="${p.id}">
                                                <button type="submit" class="btn-outline-rect">${p.active ? 'Ẩn' : 'Hiện'}</button>
                                            </form>
                                        </td>
                                    </tr>
                                </c:forEach>
                            </tbody>
                        </table>
                        <div id="prodEmpty" class="d-none text-center text-muted py-4 font-mono small">Không có sản phẩm phù hợp.</div>
                    </div>

                    <div class="d-flex justify-content-between align-items-center mt-4 font-mono small">
                        <span id="prodPageInfo" class="text-muted"></span>
                        <div id="prodPagination" class="d-flex gap-1"></div>
                    </div>
                </div>

                <!-- PANEL 2: DANH MỤC -->
                <div id="panelCategories" class="${activeTab eq 'categories' ? '' : 'd-none'}">
                    <form action="${ctx}/admin/categories" method="post" class="border p-3 mb-4 font-mono small" style="background: #f0ede6; border-color: #dcd6ca !important;">
                        <input type="hidden" name="action" value="create">
                        <div class="row g-2">
                            <div class="col-md-10">
                                <input type="text" name="name" maxlength="100" class="form-control form-control-sm form-control-mono" placeholder="Tên danh mục mới (VD: Bánh Mùa Thu)..." required>
                            </div>
                            <div class="col-md-2">
                                <button type="submit" class="btn-dark-rect w-100">+ Thêm danh mục</button>
                            </div>
                        </div>
                    </form>

                    <div class="mb-3" style="max-width: 280px;">
                        <input type="text" id="catSearch" class="form-control form-control-sm form-control-mono" placeholder="Tìm danh mục...">
                    </div>

                    <div class="table-responsive border" style="border-color: #dcd6ca !important; background: #f0ede6;">
                        <table class="table table-hover align-middle mb-0 font-mono small">
                            <thead style="border-bottom: 1px solid #1a1917;">
                                <tr>
                                    <th>ID</th>
                                    <th>Tên danh mục</th>
                                    <th>Slug</th>
                                    <th>Số sản phẩm</th>
                                    <th class="text-end">Thao tác</th>
                                </tr>
                            </thead>
                            <tbody id="catBody">
                                <c:forEach var="c" items="${categories}">
                                    <tr class="cat-row" data-search="<c:out value='${c.name} ${c.slug}' />">
                                        <td>#${c.id}</td>
                                        <td class="fw-bold"><c:out value="${c.name}" /></td>
                                        <td class="text-muted"><c:out value="${c.slug}" /></td>
                                        <td>${c.productCount}</td>
                                        <td class="text-end">
                                            <button type="button" class="btn-outline-rect me-1 js-edit-cat"
                                                    data-id="${c.id}"
                                                    data-name="<c:out value='${c.name}' />">Sửa</button>
                                            <button type="button" class="btn-danger-rect js-delete-cat"
                                                    data-id="${c.id}"
                                                    data-name="<c:out value='${c.name}' />"
                                                    data-count="${c.productCount}">Xóa</button>
                                        </td>
                                    </tr>
                                </c:forEach>
                            </tbody>
                        </table>
                        <div id="catEmpty" class="d-none text-center text-muted py-4 font-mono small">Không có danh mục phù hợp.</div>
                    </div>

                    <div class="d-flex justify-content-between align-items-center mt-4 font-mono small">
                        <span id="catPageInfo" class="text-muted"></span>
                        <div id="catPagination" class="d-flex gap-1"></div>
                    </div>
                </div>
            </main>
        </div>
    </div>

    <!-- Modal nhập thêm kho -->
    <div class="modal fade" id="restockModal" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content rounded-0 border" style="background: #f4efe6; border-color: #cfc6b8 !important;">
                <div class="modal-header border-bottom" style="border-color: #cfc6b8 !important;">
                    <h5 class="modal-title fw-bold font-mono">Nhập thêm bánh vào kho</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <form action="${ctx}/admin/products" method="post">
                    <input type="hidden" name="action" value="restock">
                    <div class="modal-body font-mono small">
                        <input type="hidden" name="id" id="restockProdId">
                        <div class="mb-2">Sản phẩm: <strong id="restockProdName"></strong></div>
                        <div class="mb-3 text-muted">Tồn kho hiện tại: <strong id="restockCurrentStock" class="text-dark">0</strong></div>
                        <label class="form-label mb-1 fw-bold">Số lượng nhập thêm</label>
                        <input type="number" name="quantity" id="restockQtyInput" class="form-control form-control-sm form-control-mono mb-2" min="1" value="10" required>
                        <div class="d-flex gap-1">
                            <button type="button" class="btn-outline-rect" onclick="document.getElementById('restockQtyInput').value=5">+5</button>
                            <button type="button" class="btn-outline-rect" onclick="document.getElementById('restockQtyInput').value=10">+10</button>
                            <button type="button" class="btn-outline-rect" onclick="document.getElementById('restockQtyInput').value=20">+20</button>
                            <button type="button" class="btn-outline-rect" onclick="document.getElementById('restockQtyInput').value=50">+50</button>
                        </div>
                    </div>
                    <div class="modal-footer justify-content-center gap-2 border-top" style="border-color: #cfc6b8 !important;">
                        <button type="button" class="btn-outline-rect" data-bs-dismiss="modal">Hủy</button>
                        <button type="submit" class="btn-dark-rect">Cập nhật kho</button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <!-- Modal xác nhận xóa danh mục -->
    <div class="modal fade" id="confirmDeleteCatModal" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content rounded-0 border" style="background: #f4efe6; border-color: #cfc6b8 !important;">
                <div class="modal-header border-bottom" style="border-color: #cfc6b8 !important;">
                    <h5 class="modal-title fw-bold font-mono">Xác nhận xóa danh mục</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <form action="${ctx}/admin/categories" method="post">
                    <input type="hidden" name="action" value="delete">
                    <input type="hidden" name="id" id="deleteCatId">
                    <div class="modal-body font-mono small text-center py-4">
                        Bạn chắc chắn muốn xóa danh mục <strong id="deleteCatName"></strong>?
                    </div>
                    <div class="modal-footer justify-content-center gap-2 border-top" style="border-color: #cfc6b8 !important;">
                        <button type="button" class="btn-outline-rect" data-bs-dismiss="modal">Hủy</button>
                        <button type="submit" class="btn-danger-rect">Xác nhận xóa</button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <!-- Modal thông báo -->
    <div class="modal fade" id="noticeModal" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content rounded-0 border" style="background: #f4efe6; border-color: #cfc6b8 !important;">
                <div class="modal-header border-bottom" style="border-color: #cfc6b8 !important;">
                    <h5 class="modal-title fw-bold font-mono">Thông báo</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <div class="modal-body font-mono small text-center py-4" id="noticeModalBody"></div>
                <div class="modal-footer justify-content-center border-top" style="border-color: #cfc6b8 !important;">
                    <button type="button" class="btn-dark-rect" data-bs-dismiss="modal">Đóng</button>
                </div>
            </div>
        </div>
    </div>

    <!-- Modal sửa sản phẩm -->
    <div class="modal fade" id="editProdModal" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content rounded-0 border" style="background: #f4efe6; border-color: #cfc6b8 !important;">
                <div class="modal-header border-bottom" style="border-color: #cfc6b8 !important;">
                    <h5 class="modal-title fw-bold font-mono">Sửa sản phẩm</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <form action="${ctx}/admin/products" method="post" enctype="multipart/form-data">
                    <input type="hidden" name="action" value="update">
                    <div class="modal-body font-mono small">
                        <input type="hidden" name="id" id="editProdId">
                        <div class="mb-2">
                            <label class="form-label mb-1">Tên bánh</label>
                            <input type="text" name="name" id="editProdName" maxlength="200" class="form-control form-control-sm form-control-mono" required>
                        </div>
                        <div class="mb-2">
                            <label class="form-label mb-1">Danh mục</label>
                            <select name="categoryId" id="editProdCat" class="form-select form-select-sm form-control-mono">
                                <c:forEach var="c" items="${categories}">
                                    <option value="${c.id}"><c:out value="${c.name}" /></option>
                                </c:forEach>
                            </select>
                        </div>
                        <div class="row g-2 mb-2">
                            <div class="col-6">
                                <label class="form-label mb-1">Giá (VNĐ)</label>
                                <input type="number" name="price" id="editProdPrice" min="0" class="form-control form-control-sm form-control-mono" required>
                            </div>
                            <div class="col-6">
                                <label class="form-label mb-1">Tồn kho</label>
                                <input type="number" name="stock" id="editProdStock" min="0" class="form-control form-control-sm form-control-mono" required>
                            </div>
                        </div>
                        <div class="mb-2">
                            <label class="form-label mb-1">Tùy chọn (options)</label>
                            <input type="text" name="options" id="editProdOpts" maxlength="200" class="form-control form-control-sm form-control-mono">
                        </div>
                        <div class="mb-2">
                            <label class="form-label mb-1">Mô tả</label>
                            <input type="text" name="description" id="editProdDesc" class="form-control form-control-sm form-control-mono">
                        </div>
                        <div class="mb-2">
                            <label class="form-label mb-1">Đổi ảnh (bỏ trống để giữ ảnh cũ)</label>
                            <input type="file" name="image" accept="image/png,image/jpeg,image/gif,image/webp" class="form-control form-control-sm form-control-mono">
                        </div>
                    </div>
                    <div class="modal-footer border-top" style="border-color: #cfc6b8 !important;">
                        <button type="button" class="btn-outline-rect" data-bs-dismiss="modal">Hủy</button>
                        <button type="submit" class="btn-dark-rect">Lưu thay đổi</button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <!-- Modal sửa danh mục -->
    <div class="modal fade" id="editCatModal" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content rounded-0 border" style="background: #f4efe6; border-color: #cfc6b8 !important;">
                <div class="modal-header border-bottom" style="border-color: #cfc6b8 !important;">
                    <h5 class="modal-title fw-bold font-mono">Sửa danh mục</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <form action="${ctx}/admin/categories" method="post">
                    <input type="hidden" name="action" value="update">
                    <div class="modal-body font-mono small">
                        <input type="hidden" name="id" id="editCatId">
                        <div class="mb-2">
                            <label class="form-label mb-1">Tên danh mục</label>
                            <input type="text" name="name" id="editCatName" maxlength="100" class="form-control form-control-sm form-control-mono" required>
                        </div>
                    </div>
                    <div class="modal-footer border-top" style="border-color: #cfc6b8 !important;">
                        <button type="button" class="btn-outline-rect" data-bs-dismiss="modal">Hủy</button>
                        <button type="submit" class="btn-dark-rect">Lưu thay đổi</button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <script src="${ctx}/assets/bootstrap/bootstrap.bundle.min.js"></script>
    <script src="${ctx}/assets/js/common/utils.js"></script>
    <script src="${ctx}/assets/js/admin/admin-common.js"></script>
    <script>
        function $(id) { return document.getElementById(id); }

        function switchPanel(panel) {
            var isProd = panel === 'products';
            $('panelProducts').classList.toggle('d-none', !isProd);
            $('panelCategories').classList.toggle('d-none', isProd);
            $('tabBtnProducts').classList.toggle('active', isProd);
            $('tabBtnCategories').classList.toggle('active', !isProd);
        }

        function showNotice(msg) {
            $('noticeModalBody').textContent = msg;
            new bootstrap.Modal($('noticeModal')).show();
        }

        function openModal(id) {
            bootstrap.Modal.getOrCreateInstance($(id)).show();
        }

        // ---- Lọc + phân trang (dữ liệu đã render sẵn từ server, lọc phía trình duyệt) ----
        var prodPager = BakeryAdmin.initTablePagination({
            rowSelector: '.prod-row', pageSize: 10, noun: 'sản phẩm',
            emptyMsgId: 'prodEmpty', infoId: 'prodPageInfo', controlsId: 'prodPagination',
            filterFn: function (row) {
                var q = $('prodSearch').value.trim().toLowerCase();
                var cat = $('prodCatFilter').value;
                var stockF = $('prodStockFilter').value;
                var stock = Number(row.getAttribute('data-stock'));
                return row.getAttribute('data-name').toLowerCase().indexOf(q) !== -1 &&
                       (cat === 'all' || row.getAttribute('data-cat') === cat) &&
                       (stockF === 'all' || (stockF === 'low' && stock > 0 && stock <= 14) || (stockF === 'out' && stock <= 0));
            }
        });
        ['prodSearch'].forEach(function (id) { $(id).addEventListener('input', prodPager.resetAndRender); });
        ['prodCatFilter', 'prodStockFilter'].forEach(function (id) { $(id).addEventListener('change', prodPager.resetAndRender); });
        prodPager.render();

        var catPager = BakeryAdmin.initTablePagination({
            rowSelector: '.cat-row', pageSize: 10, noun: 'danh mục',
            emptyMsgId: 'catEmpty', infoId: 'catPageInfo', controlsId: 'catPagination',
            filterFn: function (row) {
                return row.getAttribute('data-search').toLowerCase().indexOf($('catSearch').value.trim().toLowerCase()) !== -1;
            }
        });
        $('catSearch').addEventListener('input', catPager.resetAndRender);
        catPager.render();

        // ---- Nút trên từng dòng (đọc data-* của nút bấm) ----
        document.querySelectorAll('.js-restock').forEach(function (btn) {
            btn.addEventListener('click', function () {
                $('restockProdId').value = btn.dataset.id;
                $('restockProdName').textContent = btn.dataset.name;
                $('restockCurrentStock').textContent = btn.dataset.stock;
                $('restockQtyInput').value = '10';
                openModal('restockModal');
            });
        });

        document.querySelectorAll('.js-edit-prod').forEach(function (btn) {
            btn.addEventListener('click', function () {
                $('editProdId').value = btn.dataset.id;
                $('editProdName').value = btn.dataset.name;
                $('editProdCat').value = btn.dataset.cat;
                $('editProdPrice').value = btn.dataset.price;
                $('editProdStock').value = btn.dataset.stock;
                $('editProdOpts').value = btn.dataset.options;
                $('editProdDesc').value = btn.dataset.desc;
                openModal('editProdModal');
            });
        });

        document.querySelectorAll('.js-edit-cat').forEach(function (btn) {
            btn.addEventListener('click', function () {
                $('editCatId').value = btn.dataset.id;
                $('editCatName').value = btn.dataset.name;
                openModal('editCatModal');
            });
        });

        document.querySelectorAll('.js-delete-cat').forEach(function (btn) {
            btn.addEventListener('click', function () {
                if (Number(btn.dataset.count) > 0) {
                    showNotice('Không thể xóa danh mục đang có ' + btn.dataset.count + ' sản phẩm.');
                    return;
                }
                $('deleteCatId').value = btn.dataset.id;
                $('deleteCatName').textContent = '"' + btn.dataset.name + '"';
                openModal('confirmDeleteCatModal');
            });
        });
    </script>
</body>
</html>
