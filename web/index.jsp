<%@ page contentType="text/html" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Bakery Store - Trang chủ</title>
    <!-- Nhúng Bootstrap 5.1.3 offline trong web/assets/bootstrap/ -->
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/bootstrap/bootstrap.min.css">
    <style>
        .bg-bakery {
            background: linear-gradient(90deg, #9e0b22 0%, #c8102e 100%);
        }
        .text-bakery {
            color: #c8102e;
        }
        .btn-bakery {
            background-color: #c8102e;
            border-color: #c8102e;
            color: #fff;
        }
        .btn-bakery:hover {
            background-color: #9e0b22;
            border-color: #9e0b22;
            color: #fff;
        }
        .product-thumb {
            height: 180px;
            background-color: #fef2f2;
            color: #c8102e;
            display: flex;
            align-items: center;
            justify-content: center;
            font-weight: 700;
        }
    </style>
</head>
<body class="bg-light d-flex flex-column min-vh-100">

    <!-- Navbar (Phân luồng hiển thị theo Guest / User / Admin) -->
    <nav class="navbar navbar-expand-lg navbar-dark bg-bakery shadow-sm">
        <div class="container">
            <a class="navbar-brand fw-bold" href="${pageContext.request.contextPath}/">
                KINH ĐÔ BAKERY
            </a>
            <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#mainNav">
                <span class="navbar-toggler-icon"></span>
            </button>

            <div class="collapse navbar-collapse" id="mainNav">
                <ul class="navbar-nav me-auto mb-2 mb-lg-0">
                    <li class="nav-item">
                        <a class="nav-link active" href="${pageContext.request.contextPath}/">Trang chủ</a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link" href="${pageContext.request.contextPath}/products">Sản phẩm</a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link" href="${pageContext.request.contextPath}/cart">Giỏ hàng</a>
                    </li>
                </ul>

                <!-- Thanh tìm kiếm -->
                <form class="d-flex me-3" action="${pageContext.request.contextPath}/products" method="get">
                    <input class="form-control form-control-sm me-2" type="search" name="q" placeholder="Tìm bánh, hộp quà...">
                    <button class="btn btn-outline-light btn-sm" type="submit">Tìm</button>
                </form>

                <!-- Kiểm tra đăng nhập từ sessionScope.account -->
                <div class="d-flex align-items-center gap-2">
                    <c:choose>
                        <c:when test="${empty sessionScope.account}">
                            <!-- Chưa đăng nhập (Guest) -->
                            <a href="${pageContext.request.contextPath}/login" class="btn btn-outline-light btn-sm">Đăng nhập</a>
                            <a href="${pageContext.request.contextPath}/register" class="btn btn-light btn-sm text-bakery fw-semibold">Đăng ký</a>
                        </c:when>
                        <c:otherwise>
                            <!-- Đã đăng nhập (User hoặc Admin) -->
                            <span class="text-white small me-2">
                                Xin chào, <strong>${sessionScope.account.fullName}</strong>
                            </span>
                            <c:if test="${sessionScope.account.role eq 'admin'}">
                                <a href="${pageContext.request.contextPath}/admin/dashboard" class="btn btn-warning btn-sm fw-semibold">Quản trị</a>
                            </c:if>
                            <a href="${pageContext.request.contextPath}/my-orders" class="btn btn-outline-light btn-sm">Đơn hàng</a>
                            <a href="${pageContext.request.contextPath}/logout" class="btn btn-light btn-sm text-bakery">Đăng xuất</a>
                        </c:otherwise>
                    </c:choose>
                </div>
            </div>
        </div>
    </nav>

    <!-- Banner chính -->
    <section class="py-5 bg-white border-bottom">
        <div class="container">
            <div class="row align-items-center g-4">
                <div class="col-lg-7">
                    <span class="badge bg-danger mb-2">Bộ Sưu Tập Quà Tết &amp; Bánh Kẹo</span>
                    <h1 class="display-6 fw-bold mb-3">Hộp Quà Tết &amp; Bánh Kẹo Chính Hãng</h1>
                    <p class="text-muted mb-4">
                        Đặt hàng nhanh chóng, hỗ trợ thanh toán Tiền mặt (COD) và chuyển khoản QR qua PayOS.
                    </p>
                    <a href="${pageContext.request.contextPath}/products" class="btn btn-bakery px-4 py-2">
                        Xem tất cả sản phẩm
                    </a>
                </div>
                <div class="col-lg-5">
                    <div class="rounded-3 p-5 text-center text-white bg-bakery shadow-sm">
                        <h4 class="fw-bold mb-2">ƯU ĐÃI ĐƠN DOANH NGHIỆP</h4>
                        <p class="mb-0 small">Chiết khấu hấp dẫn cho đơn hàng số lượng lớn &amp; miễn phí giao hàng nội thành.</p>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <!-- Danh sách sản phẩm nổi bật -->
    <main class="container my-5 flex-grow-1">
        <div class="d-flex justify-content-between align-items-center mb-4">
            <h3 class="fw-bold mb-0">Sản phẩm nổi bật</h3>
            <a href="${pageContext.request.contextPath}/products" class="text-bakery text-decoration-none fw-semibold">
                Xem tất cả &rarr;
            </a>
        </div>

        <div class="row g-4">
            <c:choose>
                <%-- Nếu Servlet đã truyền danh sách products từ DB sang --%>
                <c:when test="${not empty requestScope.products}">
                    <c:forEach var="p" items="${requestScope.products}">
                        <div class="col-sm-6 col-md-4 col-lg-3">
                            <div class="card h-100 shadow-sm border-0">
                                <div class="product-thumb rounded-top">SẢN PHẨM</div>
                                <div class="card-body d-flex flex-column">
                                    <h6 class="card-title fw-bold">${p.name}</h6>
                                    <p class="text-muted small flex-grow-1">${p.description}</p>
                                    <div class="d-flex justify-content-between align-items-center mt-2">
                                        <span class="fw-bold text-bakery">${p.price}₫</span>
                                        <a href="${pageContext.request.contextPath}/product-detail?id=${p.id}" class="btn btn-bakery btn-sm">Chi tiết</a>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </c:forEach>
                </c:when>

                <%-- Dữ liệu mẫu hiển thị tạm khi chưa nối HomeServlet --%>
                <c:otherwise>
                    <div class="col-sm-6 col-md-4 col-lg-3">
                        <div class="card h-100 shadow-sm border-0">
                            <div class="product-thumb rounded-top">Set Quà Tết</div>
                            <div class="card-body d-flex flex-column">
                                <h6 class="card-title fw-bold">Hộp Quà Tết Xuân Phúc Lộc 2027</h6>
                                <p class="text-muted small flex-grow-1">Gồm bánh Cosy bơ, Nescafe, Kaskara, kẹo Kopiko.</p>
                                <div class="d-flex justify-content-between align-items-center mt-2">
                                    <span class="fw-bold text-bakery">300.000₫</span>
                                    <a href="#" class="btn btn-bakery btn-sm">Chi tiết</a>
                                </div>
                            </div>
                        </div>
                    </div>
                    <div class="col-sm-6 col-md-4 col-lg-3">
                        <div class="card h-100 shadow-sm border-0">
                            <div class="product-thumb rounded-top">Set Quà Tết</div>
                            <div class="card-body d-flex flex-column">
                                <h6 class="card-title fw-bold">Hộp Quà Tết Xuân Tài Lộc 2027</h6>
                                <p class="text-muted small flex-grow-1">Set quà Tết cao cấp biếu tặng doanh nghiệp và gia đình.</p>
                                <div class="d-flex justify-content-between align-items-center mt-2">
                                    <span class="fw-bold text-bakery">500.000₫</span>
                                    <a href="#" class="btn btn-bakery btn-sm">Chi tiết</a>
                                </div>
                            </div>
                        </div>
                    </div>
                    <div class="col-sm-6 col-md-4 col-lg-3">
                        <div class="card h-100 shadow-sm border-0">
                            <div class="product-thumb rounded-top">Tết Kinh Đô</div>
                            <div class="card-body d-flex flex-column">
                                <h6 class="card-title fw-bold">Tết Kinh Đô - Lộc Phú Quý Đỏ</h6>
                                <p class="text-muted small flex-grow-1">Hộp thiếc đỏ truyền thống Kinh Đô.</p>
                                <div class="d-flex justify-content-between align-items-center mt-2">
                                    <span class="fw-bold text-bakery">150.000₫</span>
                                    <a href="#" class="btn btn-bakery btn-sm">Chi tiết</a>
                                </div>
                            </div>
                        </div>
                    </div>
                    <div class="col-sm-6 col-md-4 col-lg-3">
                        <div class="card h-100 shadow-sm border-0">
                            <div class="product-thumb rounded-top">OREO</div>
                            <div class="card-body d-flex flex-column">
                                <h6 class="card-title fw-bold">Thùng OREO Vani 270.6g</h6>
                                <p class="text-muted small flex-grow-1">Quy cách nguyên thùng dành cho bán sỉ và đại lý.</p>
                                <div class="d-flex justify-content-between align-items-center mt-2">
                                    <span class="fw-bold text-bakery">483.600₫</span>
                                    <a href="#" class="btn btn-bakery btn-sm">Chi tiết</a>
                                </div>
                            </div>
                        </div>
                    </div>
                </c:otherwise>
            </c:choose>
        </div>
    </main>

    <!-- Footer -->
    <footer class="bg-dark text-light py-4 mt-auto">
        <div class="container text-center small">
            <div class="fw-bold mb-1">KINH ĐÔ BAKERY - PROJECT PRJ301</div>
            <div class="text-secondary">Hỗ trợ thanh toán Tiền mặt (COD) &amp; PayOS QR</div>
        </div>
    </footer>

    <script src="${pageContext.request.contextPath}/assets/bootstrap/bootstrap.bundle.min.js"></script>
</body>
</html>
