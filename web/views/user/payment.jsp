<%@ page contentType="text/html" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<fmt:setLocale value="vi_VN" />
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Thanh toán - Dolce Lemaire</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/bootstrap/bootstrap.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/common/base.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/user/user.css">
</head>
<body class="d-flex flex-column min-vh-100">

    <!-- HEADER THANH TOÁN TỐI GIẢN ĐỒNG BỘ MÀU KEM -->
    <div class="border-bottom py-3" style="border-color: var(--line) !important; background-color: var(--cream-bg);">
        <div class="container-fluid px-3 px-lg-5 d-flex justify-content-between align-items-center font-mono small">
            <span class="fw-semibold text-uppercase" style="letter-spacing: 0.08em;">Thanh Toán Bảo Mật</span>
            <a href="${pageContext.request.contextPath}/shop" class="text-dark text-decoration-underline">
                Tiếp tục mua sắm
            </a>
        </div>
    </div>

    <main id="paymentPage" data-ctx="${pageContext.request.contextPath}"
          data-payos-order="${not empty requestScope.payosData ? requestScope.payosData.orderCode : ''}"
          data-qr-order-id="${not empty requestScope.qrOrder ? requestScope.qrOrder.id : ''}"
          class="container-fluid px-3 px-lg-5 py-5 flex-grow-1">
        <c:if test="${not empty requestScope.checkoutError}">
            <div class="alert rounded-0 font-mono small mb-4" style="background: #f6e2e2; border: 1px solid #c98a8a; color: #a61b1b;">
                ${requestScope.checkoutError}
            </div>
        </c:if>

        <!-- Khối Bước 2 khi chọn PayOS: Thiết kế cân đối, tinh gọn theo phong cách Dolce Lemaire -->
        <div id="payosQrBox" class="${(not empty requestScope.qrOrder or not empty requestScope.payosData) ? '' : 'd-none'} mx-auto mb-5 font-mono"
             style="max-width: 820px; background: #faf7f2; border: 1px solid var(--ink);">
            <!-- Thanh tiêu đề -->
            <div class="d-flex justify-content-between align-items-center px-4 py-3 border-bottom"
                 style="background: var(--cream-card); border-color: var(--line) !important;">
                <div class="d-flex align-items-center gap-2">
                    <span class="fw-bold" style="font-family: system-ui, sans-serif; font-size: 1.05rem; letter-spacing: -0.02em;">Dolce <i>L</i>emaire</span>
                    <span class="text-muted" style="font-size: 0.78rem;">&middot; VietQR PayOS</span>
                </div>
                <span id="payosQrStatusBadge" class="px-2 py-1" style="background: #fdf3dc; border: 1px solid #d4b06a; color: #7a5813; font-size: 0.74rem;">
                    Chờ thanh toán
                </span>
            </div>

            <!-- Trạng thái tích xanh chuyển động khi thanh toán thành công -->
            <div id="payosSuccessView" class="d-none p-5 text-center" style="background: #faf7f2;">
                <svg class="payos-check-svg mb-3" viewBox="0 0 76 76">
                    <circle class="payos-check-circle" cx="38" cy="38" r="34"></circle>
                    <path class="payos-check-path" d="M23 39 L34 50 L54 27"></path>
                </svg>
                <h4 class="fw-bold mb-2" style="font-family: system-ui, sans-serif; color: #1f7a38;">Thanh toán thành công!</h4>
                <p class="text-muted mb-0" style="font-size: 0.85rem;">Hệ thống đã ghi nhận thanh toán. Đang chuyển sang hóa đơn (Bill)...</p>
            </div>

            <div id="payosQrBody" class="row g-0">
                <!-- Cột trái: Mã QR + Tổng tiền nổi bật -->
                <div class="col-md-5 p-4 d-flex flex-column align-items-center justify-content-center text-center"
                     style="background: var(--cream-card); border-right: 1px solid var(--line);">
                    <div class="bg-white p-2 mb-3" style="width: 214px; height: 214px; border: 1px solid var(--ink); display:flex; align-items:center; justify-content:center;">
                        <c:choose>
                            <c:when test="${not empty requestScope.payosData}">
                                <img id="payosQrImg"
                                     src="https://img.vietqr.io/image/${requestScope.payosData.bin}-${requestScope.payosData.accountNumber}-qr_only.png?amount=${requestScope.payosData.amount}&addInfo=${requestScope.payosData.description}"
                                     alt="Mã QR PayOS" class="img-fluid" style="max-height:100%;">
                            </c:when>
                            <c:otherwise>
                                <img id="payosQrImg" src="" alt="Mã QR PayOS" class="img-fluid d-none" style="max-height:100%;">
                                <div id="payosQrPlaceholder" class="text-center">
                                    <strong class="d-block fs-6 mb-1">MÃ QR PAYOS</strong>
                                    <span class="text-muted" style="font-size: 0.75rem;">Quét bằng app Ngân hàng</span>
                                </div>
                            </c:otherwise>
                        </c:choose>
                    </div>

                    <div class="text-muted text-uppercase" style="font-size: 0.7rem; letter-spacing: 0.08em;">Số tiền thanh toán</div>
                    <div class="fw-bold fs-4 mt-1 mb-2" id="qrAmount" style="font-family: system-ui, sans-serif;">
                        <c:choose>
                            <c:when test="${not empty requestScope.payosData}"><fmt:formatNumber value="${requestScope.payosData.amount}" type="number" maxFractionDigits="0" />₫</c:when>
                            <c:when test="${not empty requestScope.qrPayment}"><fmt:formatNumber value="${requestScope.qrPayment.amount}" type="number" maxFractionDigits="0" />₫</c:when>
                            <c:otherwise>0₫</c:otherwise>
                        </c:choose>
                    </div>
                    <div class="text-muted" id="payosStatusHint" style="font-size: 0.75rem;">
                        Đang chờ xác nhận chuyển khoản...
                    </div>
                </div>

                <!-- Cột phải: Thông tin chuyển khoản gọn gàng -->
                <div class="col-md-7 p-4">
                    <h5 class="fw-bold mb-3" style="font-family: system-ui, sans-serif;">Thông Tin Chuyển Khoản</h5>

                    <div class="py-2 border-bottom" style="border-color: var(--line) !important;">
                        <div class="text-muted" style="font-size: 0.72rem;">NGÂN HÀNG</div>
                        <div class="fw-bold mt-1" style="font-size: 0.84rem;">Ngân hàng TMCP Đầu tư và Phát triển Việt Nam (BIDV)</div>
                    </div>

                    <div class="py-2 border-bottom" style="border-color: var(--line) !important;">
                        <div class="text-muted" style="font-size: 0.72rem;">CHỦ TÀI KHOẢN</div>
                        <div class="fw-bold mt-1" style="font-size: 0.85rem;">${not empty requestScope.payosData ? requestScope.payosData.accountName : 'DOLCE LEMAIRE BAKERY'}</div>
                    </div>

                    <div class="py-2 border-bottom d-flex justify-content-between align-items-center" style="border-color: var(--line) !important;">
                        <div>
                            <div class="text-muted" style="font-size: 0.72rem;">SỐ TÀI KHOẢN</div>
                            <div class="fw-bold mt-1" id="qrAccountNo" style="font-size: 0.9rem;">${not empty requestScope.payosData ? requestScope.payosData.accountNumber : '0868385897'}</div>
                        </div>
                        <button type="button" class="btn-editorial py-1 px-2" style="font-size: 0.74rem;" onclick="copyQrField('qrAccountNo', this)">Sao chép</button>
                    </div>

                    <div class="py-2 border-bottom d-flex justify-content-between align-items-center" style="border-color: var(--line) !important;">
                        <div class="pe-2">
                            <div class="text-muted" style="font-size: 0.72rem;">NỘI DUNG CHUYỂN KHOẢN</div>
                            <div class="fw-bold mt-1" id="qrTransferContent" style="font-size: 0.85rem;"><c:choose><c:when test="${not empty requestScope.payosData}">${requestScope.payosData.description}</c:when><c:when test="${not empty requestScope.qrOrder}">DL${requestScope.qrOrder.id}</c:when><c:otherwise>-</c:otherwise></c:choose></div>
                        </div>
                        <button type="button" class="btn-editorial py-1 px-2" style="font-size: 0.74rem;" onclick="copyQrField('qrTransferContent', this)">Sao chép</button>
                    </div>

                    <div class="pt-2 d-flex justify-content-between align-items-center">
                        <span class="text-muted" style="font-size: 0.74rem;">MÃ ĐƠN / BILL</span>
                        <span class="fw-bold" id="qrBillCode" style="font-size: 0.82rem;">
                            <c:choose>
                                <c:when test="${not empty requestScope.qrPayment}">${requestScope.qrPayment.billCode}</c:when>
                                <c:when test="${not empty requestScope.payosData}">#DL-${requestScope.payosData.orderCode}</c:when>
                                <c:otherwise>-</c:otherwise>
                            </c:choose>
                        </span>
                    </div>

                    <div class="d-flex justify-content-end gap-2 pt-3 mt-3 border-top" style="border-color: var(--line) !important;">
                        <a href="${pageContext.request.contextPath}${not empty sessionScope.account ? '/home' : '/index.jsp'}"
                           class="btn-editorial py-1 px-3 text-decoration-none" style="font-size: 0.76rem;">
                            Về trang chủ
                        </a>
                        <c:if test="${not empty requestScope.qrOrder}">
                            <button type="button" class="btn-danger-rect py-1 px-3" style="font-size: 0.76rem;"
                                    data-bs-toggle="modal" data-bs-target="#cancelQrOrderModal">
                                Hủy đơn hàng
                            </button>
                        </c:if>
                    </div>
                </div>
            </div>
        </div>

        <!-- MODAL XÁC NHẬN HỦY ĐƠN HÀNG -->
        <c:if test="${not empty requestScope.qrOrder}">
            <div class="modal fade" id="cancelQrOrderModal" tabindex="-1" aria-hidden="true">
                <div class="modal-dialog modal-dialog-centered">
                    <div class="modal-content rounded-0 border" style="background: #f6f4ef; border-color: #dcd6ca !important;">
                        <div class="modal-header border-bottom" style="border-color: #dcd6ca !important;">
                            <h5 class="modal-title fw-bold font-mono">Xác nhận hủy đơn</h5>
                            <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                        </div>
                        <div class="modal-body font-mono small text-center py-4">
                            Bạn chắc chắn muốn hủy đơn hàng <strong>#DL-${requestScope.qrOrder.id}</strong>?
                        </div>
                        <div class="modal-footer justify-content-center gap-2 border-top" style="border-color: #dcd6ca !important;">
                            <button type="button" class="btn-editorial" data-bs-dismiss="modal">Quay lại</button>
                            <form method="post" action="${pageContext.request.contextPath}/my-orders" class="d-inline m-0">
                                <input type="hidden" name="action" value="cancel">
                                <input type="hidden" name="orderId" value="${requestScope.qrOrder.id}">
                                <input type="hidden" name="restoreCart" value="1">
                                <button type="submit" class="btn-danger-solid">Xác nhận hủy</button>
                            </form>
                        </div>
                    </div>
                </div>
            </div>
        </c:if>

        <div class="row g-4 ${(not empty requestScope.qrOrder or not empty requestScope.payosData) ? 'd-none' : ''}" id="checkoutSection">
            <!-- FORM THÔNG TIN GIAO HÀNG & PHƯƠNG THỨC THANH TOÁN (TRÁI) -->
            <div class="col-lg-7 checkout-divider">
                <div class="mb-3">
                    <a href="${pageContext.request.contextPath}/cart"
                       onclick="if (document.referrer && document.referrer.indexOf('/checkout') === -1) { history.back(); return false; }"
                       class="d-inline-flex align-items-center gap-2 font-mono small text-dark text-decoration-none">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                            <line x1="19" y1="12" x2="5" y2="12"/>
                            <polyline points="12 19 5 12 12 5"/>
                        </svg>
                        <span>Quay lại</span>
                    </a>
                </div>
                <form id="checkoutForm" action="${pageContext.request.contextPath}/checkout" method="post">
                    <h5 class="fw-bold mb-3">1. Thông tin giao hàng</h5>
                    <div class="row g-3 font-mono small mb-4">
                        <div class="col-md-6">
                            <label class="form-label fw-bold">Họ và tên</label>
                            <input type="text" name="fullName" id="fullName" class="form-control form-control-mono"
                                   value="${not empty sessionScope.account ? sessionScope.account.fullName : ''}"
                                   placeholder="VD: Nguyễn Văn A" required>
                        </div>
                        <div class="col-md-6">
                            <label class="form-label fw-bold">Số điện thoại</label>
                            <input type="text" name="phone" id="phone" class="form-control form-control-mono"
                                   value="${not empty sessionScope.account ? sessionScope.account.phone : ''}"
                                   placeholder="VD: 0901234567" required>
                        </div>
                        <div class="col-12">
                            <label class="form-label fw-bold">Địa chỉ nhận hàng</label>
                            <input type="text" name="shippingAddress" id="shippingAddress" class="form-control form-control-mono"
                                   placeholder="VD: 52 đường 128, Phước Long A, Thủ Đức, TP.HCM" required>
                        </div>
                        <div class="col-12">
                            <label class="form-label fw-bold">Ghi chú đơn hàng</label>
                            <input type="text" name="note" id="note" class="form-control form-control-mono"
                                   placeholder="VD: Giao giờ hành chính, gọi trước khi tới...">
                        </div>
                    </div>

                    <h5 class="fw-bold mb-3">2. Phương thức thanh toán</h5>
                    <div class="d-flex flex-column gap-3 font-mono small mb-4">
                        <label class="pay-option active" id="optCash" onclick="selectPay('cash')">
                            <div class="form-check d-flex align-items-center gap-2 mb-0">
                                <input class="form-check-input mt-0" type="radio" name="method" value="cash" checked>
                                <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                                    <rect x="2" y="6" width="20" height="12" rx="2"/>
                                    <circle cx="12" cy="12" r="2.5"/>
                                    <path d="M6 12h.01M18 12h.01"/>
                                </svg>
                                <span class="fw-bold">Tiền mặt</span>
                            </div>
                        </label>

                        <label class="pay-option" id="optPayOS" onclick="selectPay('payos')">
                            <div class="form-check d-flex align-items-center gap-2 mb-0">
                                <input class="form-check-input mt-0" type="radio" name="method" value="payos">
                                <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                                    <rect x="3" y="3" width="7" height="7"/>
                                    <rect x="14" y="3" width="7" height="7"/>
                                    <rect x="3" y="14" width="7" height="7"/>
                                    <path d="M14 14h3v3h-3zM18 18h3v3h-3zM14 21h2M21 14v2"/>
                                </svg>
                                <span class="fw-bold">Thanh toán QR</span>
                            </div>
                        </label>
                    </div>

                    <button type="submit" id="submitOrderBtn" class="btn-editorial-dark w-100">
                        Xác nhận đặt hàng
                    </button>
                </form>
            </div>

            <!-- ĐƠN HÀNG & BILL (PHẢI) -->
            <div class="col-lg-5 checkout-right">
                <div class="summary-box font-mono small">
                    <div class="d-flex justify-content-between align-items-center mb-3">
                        <span class="fw-bold fs-6" style="font-family: system-ui, sans-serif;">Đơn hàng</span>
                        <a href="${pageContext.request.contextPath}/cart" class="text-dark text-decoration-none" title="Chỉnh sửa giỏ">&#9998;</a>
                    </div>
                    <div id="checkoutItems" class="mb-3">
                        <c:if test="${not empty requestScope.cartItems}">
                            <c:forEach var="ci" items="${requestScope.cartItems}">
                                <div class="d-flex justify-content-between align-items-center gap-3 py-2 border-bottom" style="border-color: var(--line) !important;">
                                    <div class="d-flex align-items-center gap-3">
                                        <c:set var="fbIdx" value="${ci.productId % 4}" />
                                        <c:set var="fbImg" value="${fbIdx == 0 ? '/picture/products/chocolate-hazelnut-cake.png' : (fbIdx == 1 ? '/picture/products/classic-vanilla-cake.png' : (fbIdx == 2 ? '/picture/products/lemon-loaf-cake.png' : '/picture/products/chocolate-eclair.png'))}" />
                                        <c:set var="imgSrc" value="${empty ci.productImage ? fbImg : ci.productImage}" />
                                        <c:set var="imgUrl" value="${fn:startsWith(imgSrc, 'http') ? imgSrc : (fn:startsWith(imgSrc, '/') ? pageContext.request.contextPath.concat(imgSrc) : pageContext.request.contextPath.concat('/').concat(imgSrc))}" />
                                        <img src="${imgUrl}"
                                             onerror="this.onerror=null;this.src='${pageContext.request.contextPath}${fbImg}';"
                                             alt="${ci.productName}"
                                             style="width: 56px; height: 56px; object-fit: cover; border: 1px solid var(--line); background: #fff; flex-shrink: 0;">
                                        <div>
                                            <div class="fw-semibold" style="font-family: system-ui, sans-serif;">${ci.productName}</div>
                                            <div class="text-muted" style="font-size: 0.78rem;">
                                                SL: ${ci.quantity} &times; <fmt:formatNumber value="${ci.productPrice}" type="number" maxFractionDigits="0" />₫
                                                <c:if test="${not empty ci.selectedOption}"> &bull; ${ci.selectedOption}</c:if>
                                            </div>
                                        </div>
                                    </div>
                                    <div class="fw-bold text-nowrap">
                                        <fmt:formatNumber value="${ci.productPrice * ci.quantity}" type="number" maxFractionDigits="0" />₫
                                    </div>
                                </div>
                            </c:forEach>
                        </c:if>
                    </div>

                    <div class="border-top pt-3" style="border-color: var(--line) !important;">
                        <div class="d-flex justify-content-between mb-2">
                            <span class="text-muted">Tạm tính</span>
                            <span id="coSubtotal" class="fw-semibold"><fmt:formatNumber value="${not empty requestScope.cartTotal ? requestScope.cartTotal : 0}" type="number" maxFractionDigits="0" />₫</span>
                        </div>
                        <div class="d-flex justify-content-between mb-3">
                            <span class="text-muted">Phí giao hàng</span>
                            <span>Miễn phí</span>
                        </div>
                        <div class="d-flex justify-content-between align-items-center fw-bold fs-5 pt-3 border-top" style="border-color: var(--ink) !important;">
                            <span style="font-family: system-ui, sans-serif;">Tổng thanh toán</span>
                            <span id="coTotal" style="color: #1a1917;"><fmt:formatNumber value="${not empty requestScope.cartTotal ? requestScope.cartTotal : 0}" type="number" maxFractionDigits="0" />₫</span>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </main>

    <!-- FOOTER DÙNG CHUNG -->
    <jsp:include page="/views/layout/footer.jsp" />

    <script src="${pageContext.request.contextPath}/assets/bootstrap/bootstrap.bundle.min.js"></script>
    <script src="${pageContext.request.contextPath}/assets/js/user/user-pages.js"></script>
</body>
</html>
