<%@ page contentType="text/html" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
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
    <div class="container-fluid">
        <div class="row">
            <jsp:include page="/views/layout/admin-sidebar.jsp">
                <jsp:param name="activeMenu" value="products" />
            </jsp:include>

            <main class="col-lg-10 p-4 p-lg-5">
                <h2 class="fw-bold mb-1">Quản Lý Sản Phẩm &amp; Danh Mục</h2>
                <p class="font-mono small text-muted mb-4">Quản lý danh mục bánh (`categories`) và sản phẩm kèm tùy chọn (`products`)</p>

                <!-- Tabs chuyển đổi Sản phẩm / Danh mục -->
                <div class="d-flex gap-2 mb-4">
                    <button type="button" class="tab-btn active" id="tabBtnProducts" onclick="switchPanel('products')">
                        Sản phẩm (<span id="prodTabCount">0</span>)
                    </button>
                    <button type="button" class="tab-btn" id="tabBtnCategories" onclick="switchPanel('categories')">
                        Danh mục (<span id="catTabCount">0</span>)
                    </button>
                </div>

                <!-- PANEL 1: SẢN PHẨM -->
                <div id="panelProducts">
                    <form onsubmit="addAdminProd(event)" class="border p-3 mb-4 font-mono small" style="background: #f0ede6; border-color: #dcd6ca !important;">
                        <div class="row g-2 align-items-center">
                            <div class="col-md-3">
                                <input type="text" id="pName" class="form-control form-control-sm form-control-mono" placeholder="Tên sản phẩm..." required>
                            </div>
                            <div class="col-md-2">
                                <select id="pCat" class="form-select form-select-sm form-control-mono"></select>
                            </div>
                            <div class="col-md-2">
                                <input type="number" id="pPrice" class="form-control form-control-sm form-control-mono" placeholder="Giá (VNĐ)" required>
                            </div>
                            <div class="col-md-1">
                                <input type="number" id="pStock" class="form-control form-control-sm form-control-mono" placeholder="Kho" value="20">
                            </div>
                            <div class="col-md-3">
                                <input type="text" id="pOpts" class="form-control form-control-sm form-control-mono" placeholder="Tùy chọn (cách nhau dấu phẩy)">
                            </div>
                            <div class="col-md-1">
                                <button type="submit" class="btn-dark-rect w-100">+ Thêm</button>
                            </div>
                            <div class="col-md-5">
                                <input type="file" id="pImgFile" accept="image/*" class="form-control form-control-sm form-control-mono" title="Chọn ảnh bánh từ máy">
                            </div>
                        </div>
                    </form>

                    <div class="d-flex flex-wrap gap-2 mb-3">
                        <input type="text" id="prodSearch" class="form-control form-control-sm form-control-mono" style="max-width: 240px;" placeholder="Tìm sản phẩm..." oninput="prodPage=1; renderProds();">
                        <select id="prodCatFilter" class="form-select form-select-sm form-control-mono" style="max-width: 210px;" onchange="prodPage=1; renderProds();">
                            <option value="all">Tất cả danh mục</option>
                        </select>
                        <select id="prodStockFilter" class="form-select form-select-sm form-control-mono" style="max-width: 190px;" onchange="prodPage=1; renderProds();">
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
                            <tbody id="prodBody"></tbody>
                        </table>
                    </div>

                    <div class="d-flex justify-content-between align-items-center mt-4 font-mono small">
                        <span id="prodPageInfo" class="text-muted"></span>
                        <div id="prodPagination" class="d-flex gap-1"></div>
                    </div>
                </div>

                <!-- PANEL 2: DANH MỤC -->
                <div id="panelCategories" class="d-none">
                    <form onsubmit="addAdminCat(event)" class="border p-3 mb-4 font-mono small" style="background: #f0ede6; border-color: #dcd6ca !important;">
                        <div class="row g-2">
                            <div class="col-md-4">
                                <input type="text" id="cName" class="form-control form-control-sm form-control-mono" placeholder="Tên danh mục mới (VD: Bánh Mùa Thu)..." required>
                            </div>
                            <div class="col-md-6">
                                <input type="text" id="cDesc" class="form-control form-control-sm form-control-mono" placeholder="Mô tả ngắn cho danh mục...">
                            </div>
                            <div class="col-md-2">
                                <button type="submit" class="btn-dark-rect w-100">+ Thêm danh mục</button>
                            </div>
                        </div>
                    </form>

                    <div class="mb-3" style="max-width: 280px;">
                        <input type="text" id="catSearch" class="form-control form-control-sm form-control-mono" placeholder="Tìm danh mục..." oninput="catPage=1; renderCats();">
                    </div>

                    <div class="table-responsive border" style="border-color: #dcd6ca !important; background: #f0ede6;">
                        <table class="table table-hover align-middle mb-0 font-mono small">
                            <thead style="border-bottom: 1px solid #1a1917;">
                                <tr>
                                    <th>ID</th>
                                    <th>Tên danh mục</th>
                                    <th>Mô tả</th>
                                    <th>Số sản phẩm</th>
                                    <th class="text-end">Thao tác</th>
                                </tr>
                            </thead>
                            <tbody id="catBody"></tbody>
                        </table>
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
                <form onsubmit="submitRestock(event)">
                    <div class="modal-body font-mono small">
                        <input type="hidden" id="restockProdId">
                        <div class="mb-2">Sản phẩm: <strong id="restockProdName"></strong></div>
                        <div class="mb-3 text-muted">Tồn kho hiện tại: <strong id="restockCurrentStock" class="text-dark">0</strong></div>
                        <label class="form-label mb-1 fw-bold">Số lượng nhập thêm</label>
                        <input type="number" id="restockQtyInput" class="form-control form-control-sm form-control-mono mb-2" min="1" value="10" required>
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
                <div class="modal-body font-mono small text-center py-4">
                    <input type="hidden" id="deleteCatId">
                    Bạn chắc chắn muốn xóa danh mục <strong id="deleteCatName"></strong>?
                </div>
                <div class="modal-footer justify-content-center gap-2 border-top" style="border-color: #cfc6b8 !important;">
                    <button type="button" class="btn-outline-rect" data-bs-dismiss="modal">Hủy</button>
                    <button type="button" class="btn-danger-rect" onclick="confirmDeleteCat()">Xác nhận xóa</button>
                </div>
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
                <form onsubmit="saveEditProd(event)">
                    <div class="modal-body font-mono small">
                        <input type="hidden" id="editProdId">
                        <div class="mb-2">
                            <label class="form-label mb-1">Tên bánh</label>
                            <input type="text" id="editProdName" class="form-control form-control-sm form-control-mono" required>
                        </div>
                        <div class="mb-2">
                            <label class="form-label mb-1">Danh mục</label>
                            <select id="editProdCat" class="form-select form-select-sm form-control-mono"></select>
                        </div>
                        <div class="row g-2 mb-2">
                            <div class="col-6">
                                <label class="form-label mb-1">Giá (VNĐ)</label>
                                <input type="number" id="editProdPrice" class="form-control form-control-sm form-control-mono" required>
                            </div>
                            <div class="col-6">
                                <label class="form-label mb-1">Tồn kho</label>
                                <input type="number" id="editProdStock" class="form-control form-control-sm form-control-mono" required>
                            </div>
                        </div>
                        <div class="mb-2">
                            <label class="form-label mb-1">Tùy chọn (options)</label>
                            <input type="text" id="editProdOpts" class="form-control form-control-sm form-control-mono">
                        </div>
                        <div class="mb-2">
                            <label class="form-label mb-1">Đường dẫn ảnh</label>
                            <input type="text" id="editProdImg" class="form-control form-control-sm form-control-mono">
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
                <form onsubmit="saveEditCat(event)">
                    <div class="modal-body font-mono small">
                        <input type="hidden" id="editCatId">
                        <div class="mb-2">
                            <label class="form-label mb-1">Tên danh mục</label>
                            <input type="text" id="editCatName" class="form-control form-control-sm form-control-mono" required>
                        </div>
                        <div class="mb-2">
                            <label class="form-label mb-1">Mô tả</label>
                            <input type="text" id="editCatDesc" class="form-control form-control-sm form-control-mono">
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

    <script src="${pageContext.request.contextPath}/assets/bootstrap/bootstrap.bundle.min.js"></script>
    <script src="${pageContext.request.contextPath}/assets/js/common/utils.js"></script>
    <script src="${pageContext.request.contextPath}/assets/js/admin/admin-common.js"></script>
    <script>
        const ADMIN_CATS = [
            { id: 1, name: 'Bánh Kem & Bánh Ngọt', desc: 'Bánh kem sinh nhật, bánh tầng và bánh lạnh thủ công' },
            { id: 2, name: 'Bánh Su & Tart', desc: 'Bánh su kem, tart trái cây và bánh ngàn lớp Pháp' },
            { id: 3, name: 'Bánh Mì Thủ Công', desc: 'Bánh mì men tự nhiên, baguette và bánh mì hạt dinh dưỡng' }
        ];

        const CTX = '${pageContext.request.contextPath}';
        const DEFAULT_IMG = CTX + '/picture/products/classic-vanilla-cake.png';

        const ADMIN_PRODS = [
            { id: 1, img: CTX + '/picture/products/chocolate-hazelnut-cake.png', name: 'Bánh Kem Hạt Dẻ Sô-cô-la', cat: 'Bánh Kem & Bánh Ngọt', opts: 'Ganache truyền thống,Hạt dẻ rang', price: 450000, stock: 15, active: true },
            { id: 2, img: CTX + '/picture/products/classic-vanilla-cake.png', name: 'Bánh Vani Cổ Điển', cat: 'Bánh Kem & Bánh Ngọt', opts: 'Kem bơ trắng,Kem hạt vani', price: 380000, stock: 4, active: true },
            { id: 3, img: CTX + '/picture/products/lemon-loaf-cake.png', name: 'Bánh Bông Lan Chanh Vàng', cat: 'Bánh Kem & Bánh Ngọt', opts: 'Cỡ 6-inch,Cỡ 8-inch', price: 220000, stock: 30, active: true },
            { id: 4, img: CTX + '/picture/products/chocolate-eclair.png', name: 'Bánh Su Dài Sô-cô-la', cat: 'Bánh Su & Tart', opts: 'Sô-cô-la đắng,Sô-cô-la sữa', price: 55000, stock: 45, active: true },
            { id: 5, img: CTX + '/picture/products/berry-danish.png', name: 'Bánh Ngàn Lớp Berry Danish', cat: 'Bánh Su & Tart', opts: 'Dâu tây,Phúc bồn tử', price: 65000, stock: 3, active: true },
            { id: 6, img: CTX + '/picture/products/almond-croissant.png', name: 'Bánh Sừng Bò Hạnh Nhân', cat: 'Bánh Su & Tart', opts: 'Hạnh nhân lát,Nhân kem', price: 65000, stock: 40, active: true },
            { id: 7, img: CTX + '/picture/banners/hero-baguette.png', name: 'Bánh Mì Baguette Pháp', cat: 'Bánh Mì Thủ Công', opts: 'Vỏ giòn vừa,Vỏ giòn đậm', price: 65000, stock: 50, active: true },
            { id: 8, img: CTX + '/picture/banners/hero-seeded.png', name: 'Bánh Mì Hạt Dinh Dưỡng', cat: 'Bánh Mì Thủ Công', opts: 'Nguyên ổ,Cắt lát sẵn', price: 110000, stock: 0, active: true },
            { id: 9, img: CTX + '/picture/banners/hero-sourdough.png', name: 'Bánh Mì Men Chua Sourdough', cat: 'Bánh Mì Thủ Công', opts: 'Nguyên ổ,Cắt lát sẵn', price: 95000, stock: 22, active: true },
            { id: 10, img: CTX + '/picture/products/lemon-loaf-cake-hover.jpg', name: 'Bánh Tart Chanh Dây Hoa Cơm Cháy', cat: 'Bánh Su & Tart', opts: 'Cỡ nhỏ,Cỡ vừa', price: 85000, stock: 20, active: true },
            { id: 11, img: CTX + '/picture/products/berry-danish-hover.jpg', name: 'Bánh Matcha Dâu Tây Shortcake', cat: 'Bánh Kem & Bánh Ngọt', opts: 'Cỡ 6-inch,Cỡ 8-inch', price: 420000, stock: 12, active: true }
        ];

        function loadSavedStocks() {
            try {
                const map = JSON.parse(localStorage.getItem('dolce_product_stocks') || '{}');
                ADMIN_PRODS.forEach(function (p) {
                    if (map.hasOwnProperty(p.name)) p.stock = Number(map[p.name]);
                });
            } catch (e) {}
        }

        function saveStocks() {
            const map = {};
            ADMIN_PRODS.forEach(function (p) { map[p.name] = p.stock; });
            localStorage.setItem('dolce_product_stocks', JSON.stringify(map));
        }

        loadSavedStocks();
        saveStocks();

        const PAGE_SIZE = 10;
        let prodPage = 1;
        let catPage = 1;

        function switchPanel(panel) {
            const pProd = document.getElementById('panelProducts');
            const pCat = document.getElementById('panelCategories');
            const bProd = document.getElementById('tabBtnProducts');
            const bCat = document.getElementById('tabBtnCategories');
            if (panel === 'products') {
                pProd.classList.remove('d-none');
                pCat.classList.add('d-none');
                bProd.classList.add('active');
                bCat.classList.remove('active');
            } else {
                pProd.classList.add('d-none');
                pCat.classList.remove('d-none');
                bProd.classList.remove('active');
                bCat.classList.add('active');
            }
        }

        function syncCategorySelects() {
            const pCat = document.getElementById('pCat');
            const prodCatFilter = document.getElementById('prodCatFilter');
            const prevFilter = prodCatFilter.value || 'all';

            pCat.innerHTML = ADMIN_CATS.map(function (c) {
                return '<option value="' + c.name + '">' + c.name + '</option>';
            }).join('');

            prodCatFilter.innerHTML = '<option value="all">Tất cả danh mục</option>' +
                ADMIN_CATS.map(function (c) {
                    return '<option value="' + c.name + '">' + c.name + '</option>';
                }).join('');

            prodCatFilter.value = ADMIN_CATS.some(function (c) { return c.name === prevFilter; }) ? prevFilter : 'all';
            document.getElementById('catTabCount').textContent = String(ADMIN_CATS.length);
            document.getElementById('prodTabCount').textContent = String(ADMIN_PRODS.length);
        }

        function showNotice(msg) {
            document.getElementById('noticeModalBody').textContent = msg;
            new bootstrap.Modal(document.getElementById('noticeModal')).show();
        }

        function addAdminCat(e) {
            e.preventDefault();
            const name = document.getElementById('cName').value.trim();
            const desc = document.getElementById('cDesc').value.trim() || '-';
            if (!name) return;
            if (ADMIN_CATS.some(function (c) { return c.name.toLowerCase() === name.toLowerCase(); })) {
                showNotice('Danh mục "' + name + '" đã tồn tại.');
                return;
            }
            const nextId = ADMIN_CATS.length ? Math.max.apply(null, ADMIN_CATS.map(function (c) { return c.id; })) + 1 : 1;
            ADMIN_CATS.push({ id: nextId, name: name, desc: desc });
            e.target.reset();
            syncCategorySelects();
            catPage = Math.ceil(ADMIN_CATS.length / PAGE_SIZE);
            renderCats();
        }

        function deleteCat(id) {
            const cat = ADMIN_CATS.find(function (c) { return c.id === id; });
            if (!cat) return;
            const usedCount = ADMIN_PRODS.filter(function (p) { return p.cat === cat.name; }).length;
            if (usedCount > 0) {
                showNotice('Không thể xóa danh mục đang có ' + usedCount + ' sản phẩm.');
                return;
            }
            document.getElementById('deleteCatId').value = id;
            document.getElementById('deleteCatName').textContent = '"' + cat.name + '"';
            new bootstrap.Modal(document.getElementById('confirmDeleteCatModal')).show();
        }

        function confirmDeleteCat() {
            const id = Number(document.getElementById('deleteCatId').value);
            const idx = ADMIN_CATS.findIndex(function (c) { return c.id === id; });
            if (idx !== -1) ADMIN_CATS.splice(idx, 1);
            bootstrap.Modal.getInstance(document.getElementById('confirmDeleteCatModal')).hide();
            syncCategorySelects();
            renderCats();
        }

        let uploadedImgData = '';
        document.getElementById('pImgFile').addEventListener('change', function (e) {
            const file = e.target.files && e.target.files[0];
            if (!file) { uploadedImgData = ''; return; }
            const reader = new FileReader();
            reader.onload = function (ev) { uploadedImgData = ev.target.result || ''; };
            reader.readAsDataURL(file);
        });

        function addAdminProd(e) {
            e.preventDefault();
            const nextId = ADMIN_PRODS.length ? Math.max.apply(null, ADMIN_PRODS.map(function (p) { return p.id; })) + 1 : 1;
            const resolvedImg = uploadedImgData || DEFAULT_IMG;
            ADMIN_PRODS.unshift({
                id: nextId,
                img: resolvedImg,
                name: document.getElementById('pName').value.trim(),
                cat: document.getElementById('pCat').value,
                opts: document.getElementById('pOpts').value.trim() || '-',
                price: Number(document.getElementById('pPrice').value),
                stock: Number(document.getElementById('pStock').value) || 10,
                active: true
            });
            uploadedImgData = '';
            e.target.reset();
            prodPage = 1;
            saveStocks();
            syncCategorySelects();
            renderProds();
            renderCats();
        }

        function toggleProd(id) {
            const p = ADMIN_PRODS.find(function (x) { return x.id === id; });
            if (p) p.active = !p.active;
            renderProds();
        }

        function quickRestock(id) {
            const p = ADMIN_PRODS.find(function (x) { return x.id === id; });
            if (!p) return;
            document.getElementById('restockProdId').value = p.id;
            document.getElementById('restockProdName').textContent = p.name;
            document.getElementById('restockCurrentStock').textContent = p.stock;
            document.getElementById('restockQtyInput').value = '10';
            new bootstrap.Modal(document.getElementById('restockModal')).show();
        }

        function submitRestock(e) {
            e.preventDefault();
            const id = Number(document.getElementById('restockProdId').value);
            const addNum = Number(document.getElementById('restockQtyInput').value);
            const p = ADMIN_PRODS.find(function (x) { return x.id === id; });
            if (p && !isNaN(addNum) && addNum > 0) {
                p.stock += addNum;
                saveStocks();
                renderProds();
            }
            bootstrap.Modal.getInstance(document.getElementById('restockModal')).hide();
        }

        function stockBadge(stock) {
            if (stock <= 0) {
                return '<span class="stock-pill stock-out">0</span>';
            }
            if (stock <= 14) {
                return '<span class="stock-pill stock-low">' + stock + '</span>';
            }
            return '<span class="stock-pill stock-ok">' + stock + '</span>';
        }

        function renderProds() {
            const q = document.getElementById('prodSearch').value.trim().toLowerCase();
            const catF = document.getElementById('prodCatFilter').value;
            const stockF = document.getElementById('prodStockFilter').value;
            const filtered = ADMIN_PRODS.filter(function (p) {
                const matchName = p.name.toLowerCase().includes(q);
                const matchCat = (catF === 'all' || p.cat === catF);
                const matchStock = stockF === 'all' ||
                    (stockF === 'low' && p.stock > 0 && p.stock <= 14) ||
                    (stockF === 'out' && p.stock <= 0);
                return matchName && matchCat && matchStock;
            });
            const totalPages = Math.ceil(filtered.length / PAGE_SIZE) || 1;
            if (prodPage > totalPages) prodPage = totalPages;
            const slice = filtered.slice((prodPage - 1) * PAGE_SIZE, prodPage * PAGE_SIZE);

            document.getElementById('prodBody').innerHTML = slice.map(function (p) {
                return '<tr>' +
                    '<td>#' + p.id + '</td>' +
                    '<td><img class="prod-thumb" src="' + (p.img || DEFAULT_IMG) + '" alt="' + p.name + '"></td>' +
                    '<td class="fw-bold">' + p.name + '</td>' +
                    '<td>' + p.cat + '</td>' +
                    '<td class="text-muted">' + p.opts + '</td>' +
                    '<td>' + p.price.toLocaleString('vi-VN') + '₫</td>' +
                    '<td>' + stockBadge(p.stock) + '</td>' +
                    '<td>' + (p.active ? '<span class="badge bg-success rounded-0 status-badge">Đang bán</span>' : '<span class="badge bg-secondary rounded-0 status-badge">Đã ẩn</span>') + '</td>' +
                    '<td class="text-end" style="white-space:nowrap;">' +
                        '<button type="button" class="btn-outline-rect me-1" onclick="quickRestock(' + p.id + ')">+ Kho</button>' +
                        '<button type="button" class="btn-outline-rect me-1" onclick="openEditProd(' + p.id + ')">Sửa</button>' +
                        '<button type="button" class="btn-outline-rect" onclick="toggleProd(' + p.id + ')">' + (p.active ? 'Ẩn' : 'Hiện') + '</button>' +
                    '</td>' +
                '</tr>';
            }).join('');

            document.getElementById('prodPageInfo').textContent = 'Trang ' + prodPage + ' / ' + totalPages + ' (' + filtered.length + ' sản phẩm)';
            let html = '';
            for (let i = 1; i <= totalPages; i++) {
                html += '<button type="button" class="page-btn ' + (i === prodPage ? 'active' : '') + '" onclick="prodPage=' + i + '; renderProds();">' + i + '</button>';
            }
            document.getElementById('prodPagination').innerHTML = html;
        }

        function renderCats() {
            const q = document.getElementById('catSearch').value.trim().toLowerCase();
            const filtered = ADMIN_CATS.filter(function (c) {
                return c.name.toLowerCase().includes(q) || c.desc.toLowerCase().includes(q);
            });
            const totalPages = Math.ceil(filtered.length / PAGE_SIZE) || 1;
            if (catPage > totalPages) catPage = totalPages;
            const slice = filtered.slice((catPage - 1) * PAGE_SIZE, catPage * PAGE_SIZE);

            document.getElementById('catBody').innerHTML = slice.map(function (c) {
                const count = ADMIN_PRODS.filter(function (p) { return p.cat === c.name; }).length;
                return '<tr>' +
                    '<td>#' + c.id + '</td>' +
                    '<td class="fw-bold">' + c.name + '</td>' +
                    '<td class="text-muted">' + c.desc + '</td>' +
                    '<td>' + count + '</td>' +
                    '<td class="text-end">' +
                        '<button type="button" class="btn-outline-rect me-1" onclick="openEditCat(' + c.id + ')">Sửa</button>' +
                        '<button type="button" class="btn-danger-rect" onclick="deleteCat(' + c.id + ')">Xóa</button>' +
                    '</td>' +
                '</tr>';
            }).join('');

            document.getElementById('catPageInfo').textContent = 'Trang ' + catPage + ' / ' + totalPages + ' (' + filtered.length + ' danh mục)';
            let html = '';
            for (let i = 1; i <= totalPages; i++) {
                html += '<button type="button" class="page-btn ' + (i === catPage ? 'active' : '') + '" onclick="catPage=' + i + '; renderCats();">' + i + '</button>';
            }
            document.getElementById('catPagination').innerHTML = html;
        }

        function openEditProd(id) {
            const p = ADMIN_PRODS.find(function (x) { return x.id === id; });
            if (!p) return;
            const editCatSel = document.getElementById('editProdCat');
            editCatSel.innerHTML = ADMIN_CATS.map(function (c) {
                return '<option value="' + c.name + '">' + c.name + '</option>';
            }).join('');
            document.getElementById('editProdId').value = p.id;
            document.getElementById('editProdName').value = p.name;
            editCatSel.value = p.cat;
            document.getElementById('editProdPrice').value = p.price;
            document.getElementById('editProdStock').value = p.stock;
            document.getElementById('editProdOpts').value = p.opts;
            document.getElementById('editProdImg').value = p.img || '';
            new bootstrap.Modal(document.getElementById('editProdModal')).show();
        }

        function saveEditProd(e) {
            e.preventDefault();
            const id = Number(document.getElementById('editProdId').value);
            const p = ADMIN_PRODS.find(function (x) { return x.id === id; });
            if (!p) return;
            p.name = document.getElementById('editProdName').value.trim();
            p.cat = document.getElementById('editProdCat').value;
            p.price = Number(document.getElementById('editProdPrice').value);
            p.stock = Number(document.getElementById('editProdStock').value);
            p.opts = document.getElementById('editProdOpts').value.trim() || '-';
            const imgVal = document.getElementById('editProdImg').value.trim();
            if (imgVal) p.img = imgVal;
            bootstrap.Modal.getInstance(document.getElementById('editProdModal')).hide();
            saveStocks();
            renderProds();
            renderCats();
        }

        function openEditCat(id) {
            const c = ADMIN_CATS.find(function (x) { return x.id === id; });
            if (!c) return;
            document.getElementById('editCatId').value = c.id;
            document.getElementById('editCatName').value = c.name;
            document.getElementById('editCatDesc').value = c.desc;
            new bootstrap.Modal(document.getElementById('editCatModal')).show();
        }

        function saveEditCat(e) {
            e.preventDefault();
            const id = Number(document.getElementById('editCatId').value);
            const c = ADMIN_CATS.find(function (x) { return x.id === id; });
            if (!c) return;
            const oldName = c.name;
            const newName = document.getElementById('editCatName').value.trim();
            c.name = newName;
            c.desc = document.getElementById('editCatDesc').value.trim() || '-';
            ADMIN_PRODS.forEach(function (p) {
                if (p.cat === oldName) p.cat = newName;
            });
            bootstrap.Modal.getInstance(document.getElementById('editCatModal')).hide();
            syncCategorySelects();
            renderCats();
            renderProds();
        }

        syncCategorySelects();
        renderProds();
        renderCats();
    </script>
</body>
</html>
