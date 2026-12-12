<%@ page contentType="text/html" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%
    if (request.getAttribute("products") == null) {
        try (dal.ProductDAO pDao = new dal.ProductDAO()) {
            request.setAttribute("products", pDao.getFeaturedProductsForUser(4));
        } catch (Exception ignored) {
        }
    }
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Dolce Lemaire - Tiệm Bánh Thủ Công &amp; Bánh Ngọt</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/bootstrap/bootstrap.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/common/base.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/user/user.css">
</head>
<body class="d-flex flex-column min-vh-100">

    <c:set var="requireLoginUrl" value="${pageContext.request.contextPath}/login" />

    <!-- 1. HEADER DÙNG CHUNG -->
    <jsp:include page="/views/layout/header.jsp">
        <jsp:param name="activePage" value="home" />
    </jsp:include>

    <!-- 2. HERO GIỐNG HOME.JSP & CĂN ĐỀU FULL-WIDTH THEO HEADER -->
    <section class="container-fluid px-3 px-lg-5 pt-2 pb-4">
        <div class="hero-dashed-box row g-0 align-items-stretch">
            <div class="col-md-9 py-4 pe-md-4 d-flex align-items-center">
                <p class="font-mono small mb-0" style="max-width: 390px; line-height: 1.7;">
                    Bánh mì thủ công và bánh ngọt tinh tế<br>
                    nướng mới mỗi sáng để sưởi ấm tâm hồn bạn
                </p>
            </div>
            <div class="col-md-3 hero-dashed-right py-4 d-flex align-items-center justify-content-center">
                <a href="${not empty sessionScope.account ? pageContext.request.contextPath.concat('/views/user/shop.jsp') : requireLoginUrl}"
                   class="font-mono small text-dark text-decoration-none">
                    Đặt bánh tươi
                </a>
            </div>
        </div>

        <div class="d-flex justify-content-between font-mono small pt-2 pb-3 text-muted">
            <span>Tiệm bánh thủ công</span>
            <span>2026</span>
        </div>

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

                <div class="ticker-wrap font-mono small mt-2">
                    <div class="ticker-track">
                        <span class="me-5"><strong>Chỉ hôm nay:</strong> Giảm 30% một số bánh ngọt nướng mới trong ngày &bull;</span>
                        <span class="me-5"><strong>Chỉ hôm nay:</strong> Giảm 30% một số bánh ngọt nướng mới trong ngày &bull;</span>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <!-- 3. MỚI RA LÒ (CHƯA ĐĂNG NHẬP -> YÊU CẦU ĐĂNG NHẬP KHI TRẢI NGHIỆM SẢN PHẨM) -->
    <section class="container-fluid px-3 px-lg-5 py-5">
        <h2 class="fw-bold mb-1" style="letter-spacing: -0.02em;">Mới Ra Lò</h2>
        <p class="font-mono small text-muted mb-4">Khám phá những món bánh được khách quen yêu thích nhất &mdash; đăng nhập để xem chi tiết &amp; đặt bánh</p>

        <c:set var="ctx" value="${pageContext.request.contextPath}" />
        <c:set var="fallbackImg" value="${ctx}/picture/products/classic-vanilla-cake.png" />
        <div class="row g-4">
            <c:forEach var="p" items="${requestScope.products}">
                <c:set var="mainImg" value="${empty p.primaryImage ? fallbackImg : (p.primaryImage.startsWith('http') ? p.primaryImage : ctx.concat(p.primaryImage))}" />
                <c:set var="hoverImg" value="${empty p.hoverImage ? mainImg : (p.hoverImage.startsWith('http') ? p.hoverImage : ctx.concat(p.hoverImage))}" />
                <div class="col-6 col-md-3">
                    <div class="pastry-box mb-2" style="cursor:pointer;" onclick="location.href='${requireLoginUrl}'">
                        <a href="${requireLoginUrl}" class="quick-add" title="Đăng nhập để đặt bánh">+</a>
                        <img class="img-main" src="${mainImg}" alt="${p.name}">
                        <img class="img-hover" src="${hoverImg}" alt="${p.name}">
                    </div>
                    <div class="font-mono small">
                        <a href="${requireLoginUrl}" class="fw-semibold text-dark text-decoration-none d-block">${p.name}</a>
                        <div class="text-muted"><fmt:formatNumber value="${p.price}" type="number" maxFractionDigits="0" />₫</div>
                    </div>
                </div>
            </c:forEach>
        </div>

        <div class="text-end mt-4">
            <a href="${requireLoginUrl}" class="btn-editorial text-decoration-none">
                Đăng nhập để xem tất cả
            </a>
        </div>
    </section>

    <!-- 4. ẢNH NỘI THẤT TIỆM BÁNH FULL MÀN HÌNH + DẢI KEM ĐÈ NGANG -->
    <section id="story" class="container-fluid px-0 pb-4">
        <div class="story-section">
            <img src="${pageContext.request.contextPath}/picture/banners/bakery-interior.jpg" alt="Không gian tiệm bánh Dolce Lemaire" class="story-photo">

            <div class="story-overlay-band">
                <div class="container-fluid px-3 px-lg-5">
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
        </div>
    </section>

    <!-- 5. ĐÁNH GIÁ TỪ KHÁCH HÀNG -->
    <section class="container-fluid px-3 px-lg-5 py-5">
        <div class="row g-4 align-items-start">
            <div class="col-md-5">
                <h2 class="fw-bold mb-1" style="letter-spacing: -0.02em;">Khách Hàng Nói Gì</h2>
                <p class="font-mono small text-muted mb-0">Cảm nhận thực tế từ những vị khách ghé tiệm mỗi ngày</p>
            </div>
            <div class="col-md-7 font-mono small">
                <div class="pb-3 mb-3 border-bottom" style="border-color: var(--line) !important;">
                    <p class="mb-1">"Bánh mì vỏ giòn rụm, ruột mềm thơm bơ. Sáng nào mình cũng ghé mua kèm một ly cà phê."</p>
                    <span class="text-muted">&mdash; Minh Anh</span>
                </div>
                <div class="pb-3 mb-3 border-bottom" style="border-color: var(--line) !important;">
                    <p class="mb-1">"Bánh su sô-cô-la và bánh bông lan chanh rất vừa miệng, không quá ngọt, đóng gói chỉn chu."</p>
                    <span class="text-muted">&mdash; Gia Bảo</span>
                </div>
                <div>
                    <p class="mb-1">"Đặt bánh thanh toán QR PayOS rất nhanh, giao đúng giờ và bánh còn ấm."</p>
                    <span class="text-muted">&mdash; Thảo Vy</span>
                </div>
            </div>
        </div>
    </section>

    <!-- 6. BANNER CỬA SỔ TIỆM BÁNH TRÀN VIỀN -->
    <section class="full-bakery-banner mt-auto" style="background-image: url('${pageContext.request.contextPath}/picture/banners/dark-banner.jpg');">
        <div class="container-fluid px-3 px-lg-5">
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
