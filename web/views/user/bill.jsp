<%@ page contentType="text/html" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Hóa đơn thanh toán - Dolce Lemaire</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/bootstrap/bootstrap.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/common/base.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/user/user.css">
</head>
<body class="d-flex flex-column min-vh-100">

    <div class="no-print">
        <jsp:include page="/views/layout/header.jsp">
            <jsp:param name="activePage" value="orders" />
        </jsp:include>
    </div>

    <main class="container py-5 flex-grow-1">
        <div class="d-flex justify-content-between align-items-center mb-4 no-print" style="max-width: 780px; margin: 0 auto;">
            <a href="javascript:history.back()" class="btn-outline-rect">&larr; Quay lại</a>
            <button type="button" class="btn-dark-rect" onclick="window.print()">In hóa đơn</button>
        </div>

        <div class="bill-sheet">
            <div class="d-flex flex-wrap justify-content-between align-items-start pb-3 mb-4 border-bottom" style="border-color: var(--ink) !important;">
                <div>
                    <div class="fw-bold fs-4" style="letter-spacing: -0.04em;">Dolce <i>L</i>emaire</div>
                    <div class="font-mono small text-muted">12 Nguyễn Huệ, Q.1, TP. Hồ Chí Minh</div>
                    <div class="font-mono small text-muted">Hotline: 0909 000 111</div>
                </div>
                <div class="text-md-end font-mono small mt-2 mt-md-0">
                    <div class="text-uppercase fw-bold fs-6">Hóa Đơn Bán Hàng</div>
                    <div>Mã Bill: <strong id="billCodeText">
                        <c:out value="${not empty requestScope.bill.billCode ? requestScope.bill.billCode : 'BILL-20261207-1001'}" />
                    </strong></div>
                    <div>Mã Đơn: <strong id="billOrderIdText">#DL-${not empty requestScope.order ? requestScope.order.id : (not empty param.orderId ? param.orderId : '1001')}</strong></div>
                    <div>Ngày tạo: <span id="billDateText">
                        <c:choose>
                            <c:when test="${not empty requestScope.order.createdAt}">
                                <fmt:formatDate value="${requestScope.order.createdAt}" pattern="dd/MM/yyyy HH:mm" />
                            </c:when>
                            <c:otherwise>07/12/2026 09:30</c:otherwise>
                        </c:choose>
                    </span></div>
                </div>
            </div>

            <div class="row g-3 mb-4 font-mono small">
                <div class="col-md-6">
                    <div class="text-muted text-uppercase mb-1" style="font-size: 0.74rem;">Thông tin người nhận</div>
                    <div class="fw-bold" id="billCustomer">${not empty requestScope.order.customerName ? requestScope.order.customerName : 'Nguyễn Minh Anh'}</div>
                    <div id="billPhone">SĐT: ${not empty requestScope.order.customerPhone ? requestScope.order.customerPhone : '0901234567'}</div>
                    <div id="billAddress">${not empty requestScope.order.shippingAddress ? requestScope.order.shippingAddress : '45 Lê Lợi, P. Bến Nghé, Q.1, TP.HCM'}</div>
                </div>
                <div class="col-md-6 text-md-end">
                    <div class="text-muted text-uppercase mb-1" style="font-size: 0.74rem;">Thanh toán</div>
                    <div>Phương thức: <strong id="billMethod">${not empty requestScope.bill and requestScope.bill.method == 'payos' ? 'Thanh toán QR' : 'Tiền mặt'}</strong></div>
                    <div>Trạng thái: <strong id="billPayStatus">${not empty requestScope.bill and requestScope.bill.status == 'paid' ? 'Đã thanh toán' : 'Đã thanh toán'}</strong></div>
                </div>
            </div>

            <div class="table-responsive mb-4">
                <table class="table table-borderless align-middle font-mono small mb-0">
                    <thead style="border-top: 1px solid var(--ink); border-bottom: 1px solid var(--ink);">
                        <tr>
                            <th>Sản phẩm</th>
                            <th>Tùy chọn</th>
                            <th class="text-center">SL</th>
                            <th class="text-end">Đơn giá</th>
                            <th class="text-end">Thành tiền</th>
                        </tr>
                    </thead>
                    <tbody id="billItemsBody" style="border-bottom: 1px solid var(--line);">
                        <c:if test="${not empty requestScope.orderItems}">
                            <c:forEach var="it" items="${requestScope.orderItems}">
                                <tr>
                                    <td class="fw-semibold">${it.productName}</td>
                                    <td class="text-muted">${empty it.selectedOption ? '—' : it.selectedOption}</td>
                                    <td class="text-center">${it.quantity}</td>
                                    <td class="text-end"><fmt:formatNumber value="${it.unitPrice}" type="number" maxFractionDigits="0" />₫</td>
                                    <td class="text-end fw-semibold"><fmt:formatNumber value="${it.unitPrice * it.quantity}" type="number" maxFractionDigits="0" />₫</td>
                                </tr>
                            </c:forEach>
                        </c:if>
                    </tbody>
                </table>
            </div>

            <div class="row justify-content-end font-mono small">
                <div class="col-md-5">
                    <div class="d-flex justify-content-between py-1">
                        <span class="text-muted">Tạm tính</span>
                        <span id="billSubtotal">
                            <c:choose>
                                <c:when test="${not empty requestScope.order.totalAmount}">
                                    <fmt:formatNumber value="${requestScope.order.totalAmount}" type="number" maxFractionDigits="0" />₫
                                </c:when>
                                <c:otherwise>380.000₫</c:otherwise>
                            </c:choose>
                        </span>
                    </div>
                    <div class="d-flex justify-content-between py-1">
                        <span class="text-muted">Phí giao hàng</span>
                        <span>Miễn phí</span>
                    </div>
                    <div class="d-flex justify-content-between pt-2 mt-2 border-top fs-6 fw-bold" style="border-color: var(--ink) !important;">
                        <span>Tổng cộng</span>
                        <span id="billTotal">
                            <c:choose>
                                <c:when test="${not empty requestScope.order.totalAmount}">
                                    <fmt:formatNumber value="${requestScope.order.totalAmount}" type="number" maxFractionDigits="0" />₫
                                </c:when>
                                <c:otherwise>380.000₫</c:otherwise>
                            </c:choose>
                        </span>
                    </div>
                </div>
            </div>

            <div class="mt-5 pt-3 border-top text-center font-mono small text-muted" style="border-color: var(--line) !important;">
                Cảm ơn quý khách đã tin tưởng lựa chọn bánh thủ công tại Dolce Lemaire.
            </div>
        </div>
    </main>

    <div class="no-print">
        <jsp:include page="/views/layout/footer.jsp" />
    </div>

    <script src="${pageContext.request.contextPath}/assets/bootstrap/bootstrap.bundle.min.js"></script>
    <script src="${pageContext.request.contextPath}/assets/js/common/utils.js"></script>
</body>
</html>
