<%@ page contentType="text/html" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Cửa hàng - Dolce Lemaire</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/bootstrap/bootstrap.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/common/base.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/user/user.css">
    <style>
        .filter-title {
            font-family: ui-monospace, SFMono-Regular, Menlo, Monaco, Consolas, monospace;
            font-size: 0.85rem;
            font-weight: 700;
            border-bottom: 1px solid var(--line);
            padding-bottom: 0.5rem;
            margin-bottom: 0.75rem;
        }
        .cat-btn {
            display: block;
            width: 100%;
            text-align: left;
            background: none;
            border: none;
            padding: 0.3rem 0;
            font-family: ui-monospace, SFMono-Regular, Menlo, Monaco, Consolas, monospace;
            font-size: 0.85rem;
            color: var(--muted);
            cursor: pointer;
        }
        .cat-btn.active, .cat-btn:hover {
            color: var(--ink);
            font-weight: 700;
        }
        .pastry-box {
            background-color: var(--cream-bg);
            aspect-ratio: 1 / 1;
            display: flex;
            align-items: center;
            justify-content: center;
            position: relative;
            overflow: hidden;
        }
        .pastry-box img.img-main {
            max-width: 92%;
            max-height: 92%;
            object-fit: contain;
            transition: opacity 0.3s ease;
        }
        .pastry-box img.img-hover {
            position: absolute;
            inset: 0;
            width: 100%;
            height: 100%;
            object-fit: cover;
            opacity: 0;
            transition: opacity 0.3s ease;
        }
        .pastry-box:hover img.img-hover { opacity: 1; }
        .pastry-box:hover img.img-main { opacity: 0; }
        .quick-add {
            position: absolute;
            bottom: 8px;
            left: 8px;
            width: 28px;
            height: 28px;
            color: var(--ink);
            display: inline-flex;
            align-items: center;
            justify-content: center;
            text-decoration: none;
            font-size: 1.15rem;
            z-index: 2;
        }
        .form-control-mono, .form-select-mono {
            background-color: transparent;
            border: 1px solid var(--line);
            border-radius: 0;
            font-family: ui-monospace, SFMono-Regular, Menlo, Monaco, Consolas, monospace;
            font-size: 0.85rem;
            color: var(--ink);
        }
        .page-btn {
            border: 1px solid var(--line);
            background: transparent;
            color: var(--ink);
            padding: 0.35rem 0.8rem;
            font-family: ui-monospace, SFMono-Regular, Menlo, Monaco, Consolas, monospace;
            font-size: 0.82rem;
            cursor: pointer;
        }
        .page-btn.active {
            background: var(--ink);
            border-color: var(--ink);
            color: var(--cream-bg);
        }
    </style>
</head>
<body class="d-flex flex-column min-vh-100">

    <!-- HEADER DÙNG CHUNG -->
    <jsp:include page="/views/layout/header.jsp">
        <jsp:param name="activePage" value="shop" />
    </jsp:include>

    <!-- NỘI DUNG CỬA HÀNG -->
    <main class="container py-5 flex-grow-1">
        <!-- Breadcrumb -->
        <nav class="font-mono small text-muted mb-3">
            <a href="${pageContext.request.contextPath}/index.jsp" class="text-muted text-decoration-none">Trang chủ</a>
            <span class="mx-2">&gt;</span>
            <span class="text-dark">Tất cả sản phẩm</span>
        </nav>

        <h1 class="fw-bold mb-4" style="letter-spacing: -0.02em;">Tất Cả Sản Phẩm</h1>

        <div class="row g-5">
            <!-- SIDEBAR BỘ LỌC TRÁI (Giống Wix Shop) -->
            <aside class="col-lg-3">
                <div class="mb-4">
                    <div class="filter-title">Lọc theo danh mục</div>
                    <button class="cat-btn active" onclick="filterCat('all', this)">Tất cả sản phẩm</button>
                    <button class="cat-btn" onclick="filterCat('cake', this)">Bánh Kem &amp; Bánh Ngọt</button>
                    <button class="cat-btn" onclick="filterCat('bread', this)">Bánh Mì Thủ Công</button>
                    <button class="cat-btn" onclick="filterCat('pastry', this)">Bánh Su &amp; Tart</button>
                </div>

                <div class="mb-4">
                    <div class="filter-title">Khoảng giá tối đa</div>
                    <input type="range" class="form-range" id="priceRange" min="50000" max="500000" step="10000" value="500000" oninput="applyFilters()">
                    <div class="d-flex justify-content-between font-mono small text-muted">
                        <span>50.000₫</span>
                        <span id="priceVal" class="text-dark fw-bold">500.000₫</span>
                    </div>
                </div>

                <div class="mb-4">
                    <div class="filter-title">Hương vị nổi bật</div>
                    <div class="font-mono small text-muted lh-lg">
                        <div>&bull; Sô-cô-la &amp; Hạt dẻ</div>
                        <div>&bull; Vani Madagascar</div>
                        <div>&bull; Chanh vàng tự nhiên</div>
                        <div>&bull; Men chua Sourdough</div>
                    </div>
                </div>
            </aside>

            <!-- LƯỚI SẢN PHẨM BÊN PHẢI -->
            <section class="col-lg-9">
                <div class="d-flex flex-wrap justify-content-between align-items-center gap-3 pb-3 mb-4 border-bottom" style="border-color: var(--line) !important;">
                    <input type="text" id="searchInput" class="form-control form-control-sm form-control-mono" style="max-width: 240px;" placeholder="Tìm tên bánh..." oninput="applyFilters()">

                    <div class="d-flex align-items-center gap-3 font-mono small">
                        <span id="countLabel" class="text-muted">9 sản phẩm</span>
                        <select id="sortSelect" class="form-select form-select-sm form-select-mono" style="width: auto;" onchange="applyFilters()">
                            <option value="default">Sắp xếp: Đề xuất</option>
                            <option value="asc">Giá: Thấp đến cao</option>
                            <option value="desc">Giá: Cao đến thấp</option>
                        </select>
                    </div>
                </div>

                <div class="row g-4" id="productGrid">
                    <c:choose>
                        <c:when test="${not empty requestScope.products}">
                            <c:forEach var="p" items="${requestScope.products}">
                                <div class="col-6 col-md-4 product-item" data-cat="${p.categoryId}" data-price="${p.price}" data-name="${p.name}">
                                    <div class="pastry-box mb-2">
                                        <a href="${pageContext.request.contextPath}/cart?action=add&amp;id=${p.id}" class="quick-add" title="Thêm vào giỏ">+</a>
                                        <span class="font-mono small text-muted">${p.name}</span>
                                    </div>
                                    <div class="font-mono small">
                                        <div class="fw-semibold">${p.name}</div>
                                        <div class="text-muted">${p.price}₫</div>
                                    </div>
                                </div>
                            </c:forEach>
                        </c:when>

                        <c:otherwise>
                            <div class="col-6 col-md-4 product-item" data-id="1" data-cat="cake" data-price="450000" data-name="Bánh Kem Hạt Dẻ Sô-cô-la">
                                <div class="pastry-box mb-2">
                                    <a href="#" class="quick-add" title="Thêm vào giỏ">+</a>
                                    <img class="img-main" src="${pageContext.request.contextPath}/picture/products/chocolate-hazelnut-cake.png" alt="Bánh Kem Hạt Dẻ Sô-cô-la">
                                    <img class="img-hover" src="${pageContext.request.contextPath}/picture/products/chocolate-hazelnut-cake-hover.jpg" alt="Bên trong bánh">
                                </div>
                                <div class="font-mono small">
                                    <div class="fw-semibold">Bánh Kem Hạt Dẻ Sô-cô-la</div>
                                    <div class="text-muted">450.000₫</div>
                                </div>
                            </div>

                            <div class="col-6 col-md-4 product-item" data-id="2" data-cat="cake" data-price="380000" data-name="Bánh Vani Cổ Điển">
                                <div class="pastry-box mb-2">
                                    <a href="#" class="quick-add" title="Thêm vào giỏ">+</a>
                                    <img class="img-main" src="${pageContext.request.contextPath}/picture/products/classic-vanilla-cake.png" alt="Bánh Vani Cổ Điển">
                                    <img class="img-hover" src="${pageContext.request.contextPath}/picture/products/classic-vanilla-cake-hover.png" alt="Bên trong bánh">
                                </div>
                                <div class="font-mono small">
                                    <div class="fw-semibold">Bánh Vani Cổ Điển</div>
                                    <div class="text-muted">380.000₫</div>
                                </div>
                            </div>

                            <div class="col-6 col-md-4 product-item" data-id="3" data-cat="cake" data-price="220000" data-name="Bánh Bông Lan Chanh Vàng">
                                <div class="pastry-box mb-2">
                                    <a href="#" class="quick-add" title="Thêm vào giỏ">+</a>
                                    <img class="img-main" src="${pageContext.request.contextPath}/picture/products/lemon-loaf-cake.png" alt="Bánh Bông Lan Chanh Vàng">
                                    <img class="img-hover" src="${pageContext.request.contextPath}/picture/products/lemon-loaf-cake-hover.jpg" alt="Bên trong bánh">
                                </div>
                                <div class="font-mono small">
                                    <div class="fw-semibold">Bánh Bông Lan Chanh Vàng</div>
                                    <div class="text-muted">220.000₫</div>
                                </div>
                            </div>

                            <div class="col-6 col-md-4 product-item" data-id="4" data-cat="pastry" data-price="55000" data-name="Bánh Su Dài Sô-cô-la">
                                <div class="pastry-box mb-2">
                                    <a href="#" class="quick-add" title="Thêm vào giỏ">+</a>
                                    <img class="img-main" src="${pageContext.request.contextPath}/picture/products/chocolate-eclair.png" alt="Bánh Su Dài Sô-cô-la">
                                    <img class="img-hover" src="${pageContext.request.contextPath}/picture/products/chocolate-eclair-hover.png" alt="Bên trong bánh">
                                </div>
                                <div class="font-mono small">
                                    <div class="fw-semibold">Bánh Su Dài Sô-cô-la</div>
                                    <div class="text-muted">55.000₫</div>
                                </div>
                            </div>

                            <div class="col-6 col-md-4 product-item" data-id="5" data-cat="pastry" data-price="65000" data-name="Bánh Ngàn Lớp Berry Danish">
                                <div class="pastry-box mb-2">
                                    <a href="#" class="quick-add" title="Thêm vào giỏ">+</a>
                                    <img class="img-main" src="${pageContext.request.contextPath}/picture/products/berry-danish.png" alt="Bánh Ngàn Lớp Berry Danish">
                                    <img class="img-hover" src="${pageContext.request.contextPath}/picture/products/berry-danish-hover.jpg" alt="Bên trong bánh">
                                </div>
                                <div class="font-mono small">
                                    <div class="fw-semibold">Bánh Ngàn Lớp Berry Danish</div>
                                    <div class="text-muted">65.000₫</div>
                                </div>
                            </div>

                            <div class="col-6 col-md-4 product-item" data-id="6" data-cat="pastry" data-price="65000" data-name="Bánh Sừng Bò Hạnh Nhân">
                                <div class="pastry-box mb-2">
                                    <a href="#" class="quick-add" title="Thêm vào giỏ">+</a>
                                    <img class="img-main" src="${pageContext.request.contextPath}/picture/products/almond-croissant.png" alt="Bánh Sừng Bò Hạnh Nhân">
                                    <img class="img-hover" src="${pageContext.request.contextPath}/picture/products/almond-croissant-hover.jpg" alt="Bên trong bánh">
                                </div>
                                <div class="font-mono small">
                                    <div class="fw-semibold">Bánh Sừng Bò Hạnh Nhân</div>
                                    <div class="text-muted">65.000₫</div>
                                </div>
                            </div>

                            <div class="col-6 col-md-4 product-item" data-id="7" data-cat="bread" data-price="65000" data-name="Bánh Mì Baguette Pháp">
                                <div class="pastry-box mb-2">
                                    <a href="#" class="quick-add" title="Thêm vào giỏ">+</a>
                                    <img class="img-main" src="${pageContext.request.contextPath}/picture/banners/hero-baguette.png" alt="Bánh Mì Baguette Pháp">
                                    <img class="img-hover" src="${pageContext.request.contextPath}/picture/products/baguette-hover.jpg" alt="Bên trong bánh">
                                </div>
                                <div class="font-mono small">
                                    <div class="fw-semibold">Bánh Mì Baguette Pháp</div>
                                    <div class="text-muted">65.000₫</div>
                                </div>
                            </div>

                            <div class="col-6 col-md-4 product-item" data-id="8" data-cat="bread" data-price="110000" data-name="Bánh Mì Hạt Dinh Dưỡng">
                                <div class="pastry-box mb-2">
                                    <a href="#" class="quick-add" title="Thêm vào giỏ">+</a>
                                    <img class="img-main" src="${pageContext.request.contextPath}/picture/banners/hero-seeded.png" alt="Bánh Mì Hạt Dinh Dưỡng">
                                    <img class="img-hover" src="${pageContext.request.contextPath}/picture/products/seeded-hover.jpg" alt="Bên trong bánh">
                                </div>
                                <div class="font-mono small">
                                    <div class="fw-semibold">Bánh Mì Hạt Dinh Dưỡng</div>
                                    <div class="text-muted">110.000₫</div>
                                </div>
                            </div>

                            <div class="col-6 col-md-4 product-item" data-id="9" data-cat="bread" data-price="95000" data-name="Bánh Mì Men Chua Sourdough">
                                <div class="pastry-box mb-2">
                                    <a href="#" class="quick-add" title="Thêm vào giỏ">+</a>
                                    <img class="img-main" src="${pageContext.request.contextPath}/picture/banners/hero-sourdough.png" alt="Bánh Mì Men Chua Sourdough">
                                    <img class="img-hover" src="${pageContext.request.contextPath}/picture/products/sourdough-hover.jpg" alt="Bên trong bánh">
                                </div>
                                <div class="font-mono small">
                                    <div class="fw-semibold">Bánh Mì Men Chua Sourdough</div>
                                    <div class="text-muted">95.000₫</div>
                                </div>
                            </div>
                        </c:otherwise>
                    </c:choose>
                </div>

                <!-- PHÂN TRANG CỬA HÀNG -->
                <div class="d-flex justify-content-between align-items-center mt-5 pt-3 border-top font-mono small" style="border-color: var(--line) !important;">
                    <span id="shopPageInfo" class="text-muted"></span>
                    <div id="shopPagination" class="d-flex gap-1"></div>
                </div>
            </section>
        </div>
    </main>

    <!-- FOOTER DÙNG CHUNG -->
    <jsp:include page="/views/layout/footer.jsp" />

    <script src="${pageContext.request.contextPath}/assets/bootstrap/bootstrap.bundle.min.js"></script>
    <script>
        let currentCat = 'all';
        let shopPage = 1;
        const SHOP_PAGE_SIZE = 6;
        document.querySelectorAll('#productGrid .product-item').forEach(card => {
            const pid = card.dataset.id;
            const box = card.querySelector('.pastry-box');
            if (box && pid) {
                box.style.cursor = 'pointer';
                box.addEventListener('click', function (e) {
                    if (e.target.closest('.quick-add')) return;
                    window.location.href = '${pageContext.request.contextPath}/views/user/product-detail.jsp?id=' + pid;
                });
            }
        });
        document.querySelectorAll('#productGrid .quick-add').forEach(btn => {
            btn.addEventListener('click', function (e) {
                const card = this.closest('.product-item');
                if (!card) return;
                e.preventDefault();
                const name = card.dataset.name;
                const price = card.dataset.price;
                const imgEl = card.querySelector('.img-main');
                const img = imgEl ? imgEl.getAttribute('src') : '';
                if (typeof addToLocalCart === 'function') {
                    addToLocalCart(name, price, img);
                }
            });
        });
        function filterCat(cat, btn) {
            currentCat = cat;
            shopPage = 1;
            document.querySelectorAll('.cat-btn').forEach(b => b.classList.remove('active'));
            btn.classList.add('active');
            applyFilters();
        }
        function applyFilters(resetPage) {
            if (resetPage !== false) shopPage = 1;
            const maxPrice = Number(document.getElementById('priceRange').value);
            document.getElementById('priceVal').textContent = maxPrice.toLocaleString('vi-VN') + '₫';
            const query = document.getElementById('searchInput').value.trim().toLowerCase();
            const sort = document.getElementById('sortSelect').value;

            const grid = document.getElementById('productGrid');
            const items = Array.from(grid.querySelectorAll('.product-item'));

            if (sort === 'asc') items.sort((a, b) => Number(a.dataset.price) - Number(b.dataset.price));
            else if (sort === 'desc') items.sort((a, b) => Number(b.dataset.price) - Number(a.dataset.price));
            items.forEach(el => grid.appendChild(el));

            const matched = [];
            items.forEach(el => {
                const matchCat = currentCat === 'all' || el.dataset.cat === currentCat;
                const matchPrice = Number(el.dataset.price) <= maxPrice;
                const matchName = el.dataset.name.toLowerCase().includes(query);
                if (matchCat && matchPrice && matchName) matched.push(el);
                el.style.display = 'none';
            });

            const totalPages = Math.ceil(matched.length / SHOP_PAGE_SIZE) || 1;
            if (shopPage > totalPages) shopPage = totalPages;
            const start = (shopPage - 1) * SHOP_PAGE_SIZE;
            matched.slice(start, start + SHOP_PAGE_SIZE).forEach(el => {
                el.style.display = '';
            });

            document.getElementById('countLabel').textContent = matched.length + ' sản phẩm';
            document.getElementById('shopPageInfo').textContent = 'Trang ' + shopPage + ' / ' + totalPages;

            let pagHtml = '';
            for (let p = 1; p <= totalPages; p++) {
                pagHtml += '<button type="button" class="page-btn ' + (p === shopPage ? 'active' : '') + '" onclick="shopPage=' + p + '; applyFilters(false);">' + p + '</button>';
            }
            document.getElementById('shopPagination').innerHTML = pagHtml;
        }
        applyFilters(false);
    </script>
</body>
</html>
