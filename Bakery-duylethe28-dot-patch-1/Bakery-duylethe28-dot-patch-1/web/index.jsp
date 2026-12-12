<%@ page contentType="text/html" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Dolce Lemaire - Tiệm Bánh Thủ Công &amp; Bánh Ngọt</title>
    <!-- Nhúng Bootstrap 5.1.3 offline trong web/assets/bootstrap/ -->
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/bootstrap/bootstrap.min.css">
    <style>
        :root {
            --cream-bg: #f4efe6;
            --cream-band: #f3e6da;
            --cream-card: #ece5d8;
            --ink: #1a1917;
            --muted: #665f55;
            --line: #cfc6b8;
        }
        body {
            background-color: var(--cream-bg);
            color: var(--ink);
            font-family: system-ui, -apple-system, "Segoe UI", Roboto, sans-serif;
        }
        .font-mono {
            font-family: ui-monospace, SFMono-Regular, Menlo, Monaco, Consolas, monospace;
        }
        .brand-mark {
            font-weight: 800;
            letter-spacing: -0.04em;
            color: var(--ink);
            text-decoration: none;
        }
        .brand-mark i {
            font-style: italic;
            font-weight: 700;
        }
        .nav-mono .nav-link {
            font-family: ui-monospace, SFMono-Regular, Menlo, Monaco, Consolas, monospace;
            font-size: 0.875rem;
            color: var(--ink);
        }
        .nav-mono .nav-link.active {
            text-decoration: underline;
            text-underline-offset: 4px;
        }

        /* Khối hộp nét đứt giống ảnh 1 */
        .hero-dashed-box {
            border-top: 1px dashed #6b655c;
            border-bottom: 1px dashed #6b655c;
        }
        @media (min-width: 768px) {
            .hero-dashed-right {
                border-left: 1px dashed #6b655c;
            }
        }

        /* Cụm 3 ổ bánh mì xếp chồng giống ảnh mẫu */
        .bread-stage {
            position: relative;
            height: 265px;
            display: flex;
            align-items: flex-end;
            justify-content: flex-end;
        }
        .bread-stage img {
            position: absolute;
            object-fit: contain;
            filter: drop-shadow(0 10px 18px rgba(26, 25, 23, 0.12));
        }
        .bread-baguette {
            width: 350px;
            right: 215px;
            bottom: 58px;
            z-index: 3;
        }
        .bread-sourdough {
            width: 255px;
            right: 175px;
            bottom: 24px;
            z-index: 2;
        }
        .bread-seeded {
            width: 285px;
            right: 0;
            bottom: 4px;
            z-index: 1;
        }
        @media (max-width: 767.98px) {
            .bread-stage { height: 185px; justify-content: center; }
            .bread-baguette { width: 210px; right: 130px; bottom: 34px; }
            .bread-sourdough { width: 155px; right: 100px; bottom: 16px; }
            .bread-seeded { width: 170px; right: 0; bottom: 2px; }
        }

        .ticker-wrap {
            overflow: hidden;
            white-space: nowrap;
            padding: 0.45rem 0;
        }
        .ticker-track {
            display: inline-block;
            animation: tickerMove 18s linear infinite;
        }
        @keyframes tickerMove {
            0% { transform: translateX(0); }
            100% { transform: translateX(-50%); }
        }

        .btn-editorial {
            border: 1px solid var(--ink);
            background: transparent;
            color: var(--ink);
            border-radius: 0;
            padding: 0.5rem 1.5rem;
            font-family: ui-monospace, SFMono-Regular, Menlo, Monaco, Consolas, monospace;
            font-size: 0.85rem;
            transition: all 0.2s ease;
        }
        .btn-editorial:hover {
            background: var(--ink);
            color: var(--cream-bg);
        }

        /* Thẻ sản phẩm tách nền + hiệu ứng đổi ảnh bên trong khi hover */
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
        .pastry-box:hover img.img-hover {
            opacity: 1;
        }
        .pastry-box:hover img.img-main {
            opacity: 0;
        }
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
            font-weight: 400;
            z-index: 2;
        }
        .quick-add:hover {
            opacity: 0.65;
            color: var(--ink);
        }

        /* Khối ảnh nội thất rộng ngang + dải kem đè ngang giống mẫu */
        .story-section {
            position: relative;
        }
        .story-photo {
            width: 100%;
            height: 620px;
            object-fit: cover;
            object-position: center 65%;
            display: block;
        }
        .story-overlay-band {
            position: absolute;
            left: 0;
            right: 0;
            bottom: 120px;
            background-color: var(--cream-band);
            padding: 1.75rem 3rem;
            z-index: 2;
        }
        @media (max-width: 767.98px) {
            .story-photo { height: 280px; }
            .story-overlay-band {
                position: static;
                padding: 1.25rem;
            }
        }

        /* Banner ảnh tiệm bánh toàn màn hình giống ảnh 3 */
        .full-bakery-banner {
            position: relative;
            min-height: 430px;
            background-size: cover;
            background-position: center;
            color: #fff;
            display: flex;
            align-items: center;
            justify-content: center;
            text-align: center;
        }
        .full-bakery-banner::before {
            content: "";
            position: absolute;
            inset: 0;
            background: rgba(18, 16, 14, 0.36);
        }
        .full-bakery-banner > .container {
            position: relative;
            z-index: 1;
        }
    </style>
</head>
<body class="d-flex flex-column min-vh-100">

    <!-- 1. HEADER DÙNG CHUNG -->
    <jsp:include page="/views/layout/header.jsp">
        <jsp:param name="activePage" value="home" />
    </jsp:include>

    <!-- 2. KHỐI NÉT ĐỨT 2 CỘT + CỤM BÁNH MÌ & MARQUEE GIỐNG ẢNH 1 -->
    <section class="container pt-2 pb-4">
        <div class="hero-dashed-box row g-0 align-items-stretch">
            <div class="col-md-9 py-4 pe-md-4 d-flex align-items-center">
                <p class="font-mono small mb-0" style="max-width: 390px; line-height: 1.7;">
                    Bánh mì thủ công và bánh ngọt tinh tế<br>
                    nướng mới mỗi sáng để sưởi ấm tâm hồn bạn
                </p>
            </div>
            <div class="col-md-3 hero-dashed-right py-4 d-flex align-items-center justify-content-center">
                <a href="${pageContext.request.contextPath}/views/user/shop.jsp" class="font-mono small text-dark text-decoration-none">
                    Đặt bánh tươi
                </a>
            </div>
        </div>

        <div class="d-flex justify-content-between font-mono small pt-2 pb-3 text-muted">
            <span>Tiệm bánh thủ công</span>
            <span>2026</span>
        </div>

        <!-- Sản phẩm của chúng tôi (trái) + Cụm 3 bánh mì xếp chồng & Dải chữ chạy (phải) -->
        <div class="row align-items-end g-4 pt-2">
            <div class="col-md-5 pb-md-4">
                <p class="font-mono small mb-3">Sản phẩm của chúng tôi:</p>
                <ul class="font-mono small list-unstyled lh-lg mb-0">
                    <li class="mb-1"><span class="me-2">&#9679;</span> Bánh mì thủ công</li>
                    <li class="mb-1"><span class="me-2">&#9679;</span> Cà phê rang xay &amp; trà ủ lạnh</li>
                    <li class="mb-1"><span class="me-2">&#9679;</span> Bánh ngọt &amp; bánh kem nhà làm</li>
                    <li><span class="me-2">&#9679;</span> Bánh nướng nóng mỗi buổi sáng</li>
                </ul>
            </div>

            <div class="col-md-7">
                <div class="bread-stage">
                    <img src="${pageContext.request.contextPath}/picture/banners/hero-baguette.png" alt="Bánh mì Baguette" class="bread-baguette">
                    <img src="${pageContext.request.contextPath}/picture/banners/hero-sourdough.png" alt="Bánh mì Sourdough" class="bread-sourdough">
                    <img src="${pageContext.request.contextPath}/picture/banners/hero-seeded.png" alt="Bánh mì hạt" class="bread-seeded">
                </div>

                <div class="ticker-wrap font-mono small">
                    <div class="ticker-track">
                        <span class="me-5"><strong>Chỉ hôm nay:</strong> Giảm 30% một số bánh ngọt nướng mới trong ngày &bull;</span>
                        <span class="me-5"><strong>Chỉ hôm nay:</strong> Giảm 30% một số bánh ngọt nướng mới trong ngày &bull;</span>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <!-- 3. MỚI RA LÒ (4 CỘT + NÚT XEM TẤT CẢ CĂN PHẢI) -->
    <section class="container py-5">
        <h2 class="fw-bold mb-1" style="letter-spacing: -0.02em;">Mới Ra Lò</h2>
        <p class="font-mono small text-muted mb-4">Khám phá những món bánh được khách quen yêu thích nhất</p>

        <div class="row g-4">
            <c:choose>
                <c:when test="${not empty requestScope.products}">
                    <c:forEach var="p" items="${requestScope.products}">
                        <div class="col-6 col-md-3">
                            <div class="pastry-box mb-2">
                                <a href="${pageContext.request.contextPath}/cart?action=add&amp;id=${p.id}" class="quick-add" title="Thêm vào giỏ">+</a>
                                <span class="font-mono small text-muted px-2 text-center">${p.name}</span>
                            </div>
                            <div class="font-mono small">
                                <a href="${pageContext.request.contextPath}/product-detail?id=${p.id}" class="text-dark text-decoration-none d-block fw-semibold">
                                    ${p.name}
                                </a>
                                <span class="text-muted">${p.price}₫</span>
                            </div>
                        </div>
                    </c:forEach>
                </c:when>

                <c:otherwise>
                    <div class="col-6 col-md-3">
                        <div class="pastry-box mb-2" style="cursor:pointer;" onclick="if(!event.target.closest('.quick-add')) location.href='${pageContext.request.contextPath}/views/user/product-detail.jsp?id=1'">
                            <a href="javascript:void(0)" onclick="addToLocalCart('Bánh Kem Hạt Dẻ Sô-cô-la', 450000, '${pageContext.request.contextPath}/picture/products/chocolate-hazelnut-cake.png')" class="quick-add" title="Thêm vào giỏ">+</a>
                            <img class="img-main" src="${pageContext.request.contextPath}/picture/products/chocolate-hazelnut-cake.png" alt="Bánh Kem Hạt Dẻ Sô-cô-la">
                            <img class="img-hover" src="${pageContext.request.contextPath}/picture/products/chocolate-hazelnut-cake-hover.jpg" alt="Bên trong Bánh Kem Hạt Dẻ Sô-cô-la">
                        </div>
                        <div class="font-mono small">
                            <a href="${pageContext.request.contextPath}/views/user/product-detail.jsp?id=1" class="fw-semibold text-dark text-decoration-none d-block">Bánh Kem Hạt Dẻ Sô-cô-la</a>
                            <div class="text-muted">450.000₫</div>
                        </div>
                    </div>
                    <div class="col-6 col-md-3">
                        <div class="pastry-box mb-2" style="cursor:pointer;" onclick="if(!event.target.closest('.quick-add')) location.href='${pageContext.request.contextPath}/views/user/product-detail.jsp?id=2'">
                            <a href="javascript:void(0)" onclick="addToLocalCart('Bánh Vani Cổ Điển', 380000, '${pageContext.request.contextPath}/picture/products/classic-vanilla-cake.png')" class="quick-add" title="Thêm vào giỏ">+</a>
                            <img class="img-main" src="${pageContext.request.contextPath}/picture/products/classic-vanilla-cake.png" alt="Bánh Vani Cổ Điển">
                            <img class="img-hover" src="${pageContext.request.contextPath}/picture/products/classic-vanilla-cake-hover.png" alt="Bên trong Bánh Vani Cổ Điển">
                        </div>
                        <div class="font-mono small">
                            <a href="${pageContext.request.contextPath}/views/user/product-detail.jsp?id=2" class="fw-semibold text-dark text-decoration-none d-block">Bánh Vani Cổ Điển</a>
                            <div class="text-muted">380.000₫</div>
                        </div>
                    </div>
                    <div class="col-6 col-md-3">
                        <div class="pastry-box mb-2" style="cursor:pointer;" onclick="if(!event.target.closest('.quick-add')) location.href='${pageContext.request.contextPath}/views/user/product-detail.jsp?id=3'">
                            <a href="javascript:void(0)" onclick="addToLocalCart('Bánh Bông Lan Chanh Vàng', 220000, '${pageContext.request.contextPath}/picture/products/lemon-loaf-cake.png')" class="quick-add" title="Thêm vào giỏ">+</a>
                            <img class="img-main" src="${pageContext.request.contextPath}/picture/products/lemon-loaf-cake.png" alt="Bánh Bông Lan Chanh Vàng">
                            <img class="img-hover" src="${pageContext.request.contextPath}/picture/products/lemon-loaf-cake-hover.jpg" alt="Bên trong Bánh Bông Lan Chanh Vàng">
                        </div>
                        <div class="font-mono small">
                            <a href="${pageContext.request.contextPath}/views/user/product-detail.jsp?id=3" class="fw-semibold text-dark text-decoration-none d-block">Bánh Bông Lan Chanh Vàng</a>
                            <div class="text-muted">220.000₫</div>
                        </div>
                    </div>
                    <div class="col-6 col-md-3">
                        <div class="pastry-box mb-2" style="cursor:pointer;" onclick="if(!event.target.closest('.quick-add')) location.href='${pageContext.request.contextPath}/views/user/product-detail.jsp?id=4'">
                            <a href="javascript:void(0)" onclick="addToLocalCart('Bánh Su Dài Sô-cô-la', 55000, '${pageContext.request.contextPath}/picture/products/chocolate-eclair.png')" class="quick-add" title="Thêm vào giỏ">+</a>
                            <img class="img-main" src="${pageContext.request.contextPath}/picture/products/chocolate-eclair.png" alt="Bánh Su Dài Sô-cô-la">
                            <img class="img-hover" src="${pageContext.request.contextPath}/picture/products/chocolate-eclair-hover.png" alt="Bên trong Bánh Su Dài Sô-cô-la">
                        </div>
                        <div class="font-mono small">
                            <a href="${pageContext.request.contextPath}/views/user/product-detail.jsp?id=4" class="fw-semibold text-dark text-decoration-none d-block">Bánh Su Dài Sô-cô-la</a>
                            <div class="text-muted">55.000₫</div>
                        </div>
                    </div>
                </c:otherwise>
            </c:choose>
        </div>

        <div class="text-end mt-4">
            <a href="${pageContext.request.contextPath}/views/user/shop.jsp" class="btn-editorial text-decoration-none">
                Xem tất cả
            </a>
        </div>
    </section>

    <!-- 4. ẢNH NỘI THẤT TIỆM BÁNH RỘNG NGANG + DẢI KEM ĐÈ NGANG -->
    <section id="story" class="container-fluid px-3 px-lg-5 pb-4">
        <div class="story-section">
            <img src="${pageContext.request.contextPath}/picture/banners/bakery-interior.jpg" alt="Không gian tiệm bánh Dolce Lemaire" class="story-photo">

            <div class="story-overlay-band">
                <div class="row align-items-center g-3">
                    <div class="col-md-4">
                        <h3 class="fw-bold mb-0 lh-sm" style="letter-spacing: -0.02em;">
                            Làm Bánh Là<br>Ngôn Ngữ Yêu Thương
                        </h3>
                    </div>
                    <div class="col-md-5">
                        <p class="font-mono small mb-0" style="color: var(--muted); line-height: 1.65;">
                            Chúng tôi kết hợp kỹ thuật làm bánh truyền thống cùng niềm đam mê trọn vẹn. Từ mẻ men tự nhiên đến từng chiếc croissant giòn rụm, mỗi ổ bánh là một câu chuyện về sự kiên nhẫn và hương vị.
                        </p>
                    </div>
                    <div class="col-md-3 text-md-end">
                        <a href="${pageContext.request.contextPath}/views/user/about.jsp" class="btn-editorial text-decoration-none">
                            Về chúng tôi
                        </a>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <!-- 5. ĐÁNH GIÁ TỪ KHÁCH HÀNG -->
    <section class="container py-5">
        <div class="row g-4">
            <div class="col-md-5">
                <h2 class="fw-bold" style="letter-spacing: -0.02em;">Khách Hàng Nói Gì</h2>
            </div>
            <div class="col-md-7 font-mono small">
                <div class="pb-3 mb-3 border-bottom" style="border-color: var(--line) !important;">
                    <p class="mb-1">"Bánh mì vỏ giòn rụm, ruột mềm thơm bơ. Sáng nào mình cũng ghé mua kèm một ly cà phê."</p>
                    <span class="text-muted">— Minh Anh</span>
                </div>
                <div class="pb-3 mb-3 border-bottom" style="border-color: var(--line) !important;">
                    <p class="mb-1">"Bánh su sô-cô-la và bánh bông lan chanh rất vừa miệng, không quá ngọt, đóng gói chỉn chu."</p>
                    <span class="text-muted">— Gia Bảo</span>
                </div>
                <div>
                    <p class="mb-1">"Đặt bánh thanh toán QR PayOS rất nhanh, giao đúng giờ và bánh còn ấm."</p>
                    <span class="text-muted">— Thảo Vy</span>
                </div>
            </div>
        </div>
    </section>

    <!-- 6. BANNER CỬA SỔ TIỆM BÁNH TRÀN VIỀN GIỐNG ẢNH 3 -->
    <section class="full-bakery-banner mt-auto" style="background-image: url('${pageContext.request.contextPath}/picture/banners/dark-banner.jpg');">
        <div class="container">
            <h2 class="fw-bold mb-2">Bánh Mì Thủ Công, Bánh Ngọt Tinh Tế</h2>
            <p class="font-mono small mb-0 mx-auto" style="max-width: 480px; opacity: 0.92;">
                Kết hợp tinh hoa làm bánh châu Âu với sự ấm áp gần gũi, mang đến những ổ bánh mới ra lò thơm ngon mỗi ngày.
            </p>
        </div>
    </section>

    <!-- 7. FOOTER DÙNG CHUNG -->
    <jsp:include page="/views/layout/footer.jsp" />

    <script src="${pageContext.request.contextPath}/assets/bootstrap/bootstrap.bundle.min.js"></script>
</body>
</html>
