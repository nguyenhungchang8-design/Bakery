<%@ page contentType="text/html" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<fmt:setLocale value="vi_VN" />
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Giỏ hàng - Dolce Lemaire</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/bootstrap/bootstrap.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/common/base.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/user/user.css">
</head>
<body class="d-flex flex-column min-vh-100">

    <!-- HEADER DÙNG CHUNG -->
    <jsp:include page="/views/layout/header.jsp">
        <jsp:param name="activePage" value="cart" />
    </jsp:include>

    <main class="container-fluid px-3 px-lg-5 py-5 flex-grow-1">
        <c:if test="${not empty sessionScope.cartError}">
            <div class="alert alert-danger rounded-0 font-mono small py-2 mb-4" role="alert">
                <c:out value="${sessionScope.cartError}" />
            </div>
            <c:remove var="cartError" scope="session" />
        </c:if>
        <div class="row g-5">
            <!-- DANH SÁCH SẢN PHẨM TRONG GIỎ (TRÁI - giống ảnh My cart) -->
            <div class="col-lg-8">
                <div class="d-flex justify-content-between align-items-center font-mono small pb-3 border-bottom" style="border-color: var(--line) !important;">
                    <span class="fw-bold fs-6" style="font-family: system-ui, sans-serif;">Giỏ hàng của tôi</span>
                    <a href="${pageContext.request.contextPath}/shop" class="text-dark text-decoration-none">
                        &larr; Tiếp tục mua sắm
                    </a>
                </div>
                <c:choose>
                    <c:when test="${requestScope.cartItems != null}">
                        <c:choose>
                            <c:when test="${empty requestScope.cartItems}">
                                <div class="py-5 text-center font-mono small">
                                    <p class="text-muted mb-3">Giỏ hàng của bạn đang trống.</p>
                                    <a href="${pageContext.request.contextPath}/shop" class="btn-editorial text-decoration-none">Tiếp tục mua sắm</a>
                                </div>
                            </c:when>
                            <c:otherwise>
                                <c:forEach var="item" items="${requestScope.cartItems}">
                                    <div class="d-flex gap-3 py-4 border-bottom align-items-center" style="border-color: var(--line) !important;">
                                        <c:set var="fbIdx" value="${item.productId % 4}" />
                                        <c:set var="fbImg" value="${fbIdx == 0 ? '/picture/products/chocolate-hazelnut-cake.png' : (fbIdx == 1 ? '/picture/products/classic-vanilla-cake.png' : (fbIdx == 2 ? '/picture/products/lemon-loaf-cake.png' : '/picture/products/chocolate-eclair.png'))}" />
                                        <img src="${pageContext.request.contextPath}${empty item.productImage ? fbImg : item.productImage}"
                                             onerror="this.onerror=null;this.src='${pageContext.request.contextPath}${fbImg}';"
                                             alt="${item.productName}" style="width: 96px; height: 96px; object-fit: cover; border: 1px solid var(--line);">
                                        <div class="flex-grow-1 font-mono small">
                                            <div class="fw-bold mb-1" style="font-family: system-ui, sans-serif; font-size: 0.95rem;">${item.productName}</div>
                                            <div class="text-muted mb-1">
                                                Đơn giá: <fmt:formatNumber value="${item.productPrice}" type="number" maxFractionDigits="0" />₫
                                            </div>
                                            <c:if test="${not empty item.selectedOption}">
                                                <div class="text-muted mb-1">Tùy chọn: ${item.selectedOption}</div>
                                            </c:if>
                                        </div>
                                        <div class="d-inline-flex align-items-center border font-mono small" style="border-color: var(--line) !important;">
                                            <form action="${pageContext.request.contextPath}/cart" method="post" class="d-inline">
                                                <input type="hidden" name="action" value="update">
                                                <input type="hidden" name="cartItemId" value="${item.id}">
                                                <input type="hidden" name="quantity" value="${item.quantity - 1}">
                                                <button type="submit" class="btn btn-sm px-2 border-0">&#8722;</button>
                                            </form>
                                            <span class="px-2">${item.quantity}</span>
                                            <form action="${pageContext.request.contextPath}/cart" method="post" class="d-inline">
                                                <input type="hidden" name="action" value="update">
                                                <input type="hidden" name="cartItemId" value="${item.id}">
                                                <input type="hidden" name="quantity" value="${item.quantity + 1}">
                                                <button type="submit" class="btn btn-sm px-2 border-0">+</button>
                                            </form>
                                        </div>
                                        <div class="font-mono small fw-bold text-end" style="min-width: 105px;">
                                            <fmt:formatNumber value="${item.productPrice * item.quantity}" type="number" maxFractionDigits="0" />₫
                                        </div>
                                        <form action="${pageContext.request.contextPath}/cart" method="post" class="d-inline">
                                            <input type="hidden" name="action" value="remove">
                                            <input type="hidden" name="cartItemId" value="${item.id}">
                                            <button type="submit" class="btn btn-sm text-muted border-0 p-1" title="Xóa">
                                                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                                                    <polyline points="3 6 5 6 21 6"/>
                                                    <path d="M19 6l-1 14H6L5 6"/>
                                                    <path d="M10 11v6M14 11v6"/>
                                                    <path d="M9 6V4h6v2"/>
                                                </svg>
                                            </button>
                                        </form>
                                    </div>
                                </c:forEach>
                            </c:otherwise>
                        </c:choose>
                    </c:when>
                </c:choose>

                <!-- Thêm ghi chú đơn hàng -->
                <div class="pt-3 font-mono small">
                    <a href="javascript:void(0)" class="d-inline-flex align-items-center gap-2 text-dark text-decoration-none"
                       onclick="document.getElementById('cartNoteWrap').classList.toggle('d-none')">
                        <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                            <path d="M12 20h9"/>
                            <path d="M16.5 3.5a2.121 2.121 0 1 1 3 3L7 19l-4 1 1-4 12.5-12.5z"/>
                        </svg>
                        <span>Thêm ghi chú đơn hàng</span>
                    </a>
                    <div id="cartNoteWrap" class="mt-2 d-none" style="max-width: 420px;">
                        <input type="text" id="cartNoteInput" class="form-control form-control-sm form-control-mono"
                               placeholder="VD: Giao giờ hành chính...">
                    </div>
                </div>
            </div>

            <!-- ĐƠN HÀNG (PHẢI - đồng bộ với payment.jsp) -->
            <div class="col-lg-4">
                <div class="summary-box font-mono small">
                    <div class="pb-3 border-bottom fw-bold fs-6" style="border-color: var(--line) !important; font-family: system-ui, sans-serif;">
                        Đơn hàng
                    </div>

                    <div class="d-flex justify-content-between pt-3 mb-2">
                        <span class="text-muted">Tạm tính</span>
                        <span id="subtotalText" class="fw-semibold">
                            <fmt:formatNumber value="${requestScope.cartTotal != null ? requestScope.cartTotal : 0}" type="number" maxFractionDigits="0" />₫
                        </span>
                    </div>
                    <div class="d-flex justify-content-between pb-3 mb-3 border-bottom" style="border-color: var(--line) !important;">
                        <span class="text-muted">Phí giao hàng</span>
                        <span id="shippingText">Miễn phí</span>
                    </div>
                    <div class="d-flex justify-content-between align-items-center fw-bold fs-5 mb-4">
                        <span style="font-family: system-ui, sans-serif;">Tổng cộng</span>
                        <span id="totalText">
                            <fmt:formatNumber value="${requestScope.cartTotal != null ? requestScope.cartTotal : 0}" type="number" maxFractionDigits="0" />₫
                        </span>
                    </div>

                    <a href="${pageContext.request.contextPath}/checkout"
                       class="btn-editorial-dark w-100 d-block text-center text-decoration-none">
                        Thanh toán
                    </a>
                </div>
            </div>
        </div>
    </main>

    <!-- FOOTER DÙNG CHUNG -->
    <jsp:include page="/views/layout/footer.jsp" />

    <script src="${pageContext.request.contextPath}/assets/bootstrap/bootstrap.bundle.min.js"></script>
</body>
</html>
