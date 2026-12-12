<%@ page contentType="text/html" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:if test="${empty requestScope.shopLoaded}">
    <c:redirect url="/shop" />
</c:if>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Cửa hàng - Dolce Lemaire</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/bootstrap/bootstrap.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/common/base.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/user/user.css">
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
                    <c:forEach var="cat" items="${requestScope.categories}">
                        <button class="cat-btn" onclick="filterCat('${cat.id}', this)">${cat.name} (${cat.productCount})</button>
                    </c:forEach>
                </div>

                <div class="mb-4">
                    <div class="filter-title">Khoảng giá tối đa</div>
                    <input type="range" class="form-range" id="priceRange" min="50000" max="1000000" step="10000" value="1000000" oninput="applyFilters()">
                    <div class="d-flex justify-content-between font-mono small text-muted">
                        <span>50.000₫</span>
                        <span id="priceVal" class="text-dark fw-bold">1.000.000₫</span>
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

                <c:set var="ctx" value="${pageContext.request.contextPath}" />
                <c:set var="fallbackImg" value="${ctx}/picture/products/classic-vanilla-cake.png" />
                <div class="row g-4" id="productGrid">
                    <c:forEach var="p" items="${requestScope.products}">
                        <c:set var="mainImg" value="${empty p.primaryImage ? fallbackImg : (p.primaryImage.startsWith('http') ? p.primaryImage : ctx.concat(p.primaryImage))}" />
                        <c:set var="hoverImg" value="${empty p.hoverImage ? mainImg : (p.hoverImage.startsWith('http') ? p.hoverImage : ctx.concat(p.hoverImage))}" />
                        <div class="col-6 col-md-4 product-item" data-id="${p.id}" data-cat="${p.categoryId}" data-price="${p.price}" data-name="${p.name}">
                            <div class="pastry-box mb-2" style="cursor:pointer;" onclick="if(!event.target.closest('.quick-add')) location.href='${ctx}/product-detail?id=${p.id}'">
                                <a href="javascript:void(0)" onclick="addToDbCart(${p.id})" class="quick-add" title="Thêm vào giỏ">+</a>
                                <img class="img-main" src="${mainImg}" alt="${p.name}">
                                <img class="img-hover" src="${hoverImg}" alt="${p.name}">
                            </div>
                            <div class="font-mono small">
                                <a href="${ctx}/product-detail?id=${p.id}" class="fw-semibold text-dark text-decoration-none d-block">${p.name}</a>
                                <div class="text-muted"><fmt:formatNumber value="${p.price}" type="number" maxFractionDigits="0" />₫</div>
                            </div>
                        </div>
                    </c:forEach>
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
    <script src="${pageContext.request.contextPath}/assets/js/user/user-pages.js"></script>
</body>
</html>
