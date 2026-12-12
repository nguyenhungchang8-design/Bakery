<%@ page contentType="text/html" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Đơn hàng của tôi - Dolce Lemaire</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/bootstrap/bootstrap.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/common/base.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/user/user.css">
</head>
<body class="d-flex flex-column min-vh-100">

    <jsp:include page="/views/layout/header.jsp">
        <jsp:param name="activePage" value="orders" />
    </jsp:include>

    <main id="myOrdersPage" data-ctx="${pageContext.request.contextPath}" class="container-fluid px-3 px-lg-5 py-5 flex-grow-1">
        <div class="mb-4">
            <h1 class="fw-bold mb-1" style="letter-spacing: -0.02em;">Đơn Hàng Của Tôi</h1>
            <p class="font-mono small text-muted mb-0">Theo dõi tiến trình giao hàng và xem hóa đơn sau khi thanh toán</p>
        </div>

        <div class="orders-card">
            <div class="table-responsive">
                <table class="table table-borderless table-editorial mb-0 font-mono">
                    <thead>
                        <tr>
                            <th>Mã đơn</th>
                            <th>Ngày đặt</th>
                            <th>Sản phẩm</th>
                            <th>Thanh toán</th>
                            <th>Tổng tiền</th>
                            <th>Trạng thái</th>
                            <th class="text-end">Thao tác</th>
                        </tr>
                    </thead>
                    <tbody id="ordersBody">
                        <c:forEach var="o" items="${requestScope.orders}">
                            <c:set var="isPaid" value="${o.paymentStatus == 'paid' || o.status == 'completed'}" />
                            <c:set var="payMethodText" value="${o.paymentMethod == 'payos' ? (isPaid ? 'QR · Đã thanh toán' : 'QR · Chờ thanh toán') : (o.status == 'completed' ? 'Tiền mặt · Đã thanh toán' : 'Tiền mặt · Thu khi giao')}" />
                            <tr class="my-order-row"
                                data-id="${o.id}"
                                data-code="#DL-${o.id}"
                                data-date="<fmt:formatDate value='${o.createdAt}' pattern='dd/MM/yyyy HH:mm' />"
                                data-items="${o.itemsSummary}"
                                data-method="${payMethodText}"
                                data-paid="${isPaid}"
                                data-total="${o.totalAmount}"
                                data-status="${o.status}">
                                <td class="fw-bold nowrap">#DL-${o.id}</td>
                                <td class="nowrap"><fmt:formatDate value="${o.createdAt}" pattern="dd/MM/yyyy HH:mm" /></td>
                                <td><c:out value="${o.itemsSummary}" /></td>
                                <td class="nowrap">${payMethodText}</td>
                                <td class="fw-bold nowrap"><fmt:formatNumber value="${o.totalAmount}" type="number" maxFractionDigits="0" />₫</td>
                                <td class="nowrap">
                                    <c:choose>
                                        <c:when test="${o.status == 'pending'}"><span class="status-pill st-pending">Chờ xác nhận</span></c:when>
                                        <c:when test="${o.status == 'confirmed'}"><span class="status-pill st-confirmed">Đã xác nhận</span></c:when>
                                        <c:when test="${o.status == 'shipping'}"><span class="status-pill st-shipping">Đang giao</span></c:when>
                                        <c:when test="${o.status == 'completed'}"><span class="status-pill st-completed">Hoàn thành</span></c:when>
                                        <c:otherwise><span class="status-pill st-cancelled">Đã hủy</span></c:otherwise>
                                    </c:choose>
                                </td>
                                <td class="text-end nowrap">
                                    <div class="d-inline-flex gap-1">
                                        <c:if test="${o.status == 'pending' || o.status == 'confirmed' || o.status == 'shipping'}">
                                            <button type="button" class="btn-editorial" onclick="trackOrder(this)">Theo dõi</button>
                                        </c:if>
                                        <c:if test="${o.status == 'completed' || isPaid}">
                                            <a href="${pageContext.request.contextPath}/bill?orderId=${o.id}" class="btn-editorial">Xem Bill</a>
                                        </c:if>
                                        <c:if test="${o.status == 'pending'}">
                                            <button type="button" class="btn-danger-rect" onclick="openCancelModal(this)">Hủy đơn</button>
                                        </c:if>
                                    </div>
                                </td>
                            </tr>
                        </c:forEach>
                    </tbody>
                </table>
            </div>
        </div>

        <!-- PHÂN TRANG -->
        <div class="d-flex justify-content-between align-items-center mt-4 font-mono small">
            <span id="orderPageInfo" class="text-muted"></span>
            <div id="orderPagination" class="d-flex gap-1"></div>
        </div>
    </main>

    <!-- MODAL THEO DÕI TIẾN TRÌNH GIAO HÀNG -->
    <div class="modal fade" id="trackOrderModal" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered modal-lg">
            <div class="modal-content rounded-0 border" style="background: #f6f4ef; border-color: #dcd6ca !important;">
                <div class="modal-header border-bottom" style="border-color: #dcd6ca !important;">
                    <h5 class="modal-title fw-bold font-mono" id="trackModalTitle">Theo dõi đơn hàng</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <div class="modal-body font-mono small">
                    <div id="trackStepperBox" class="p-3 mb-3 border" style="background: #f0ede6; border-color: #dcd6ca !important;"></div>
                    <div class="row g-2">
                        <div class="col-md-6"><strong>Sản phẩm:</strong> <span id="trackItems"></span></div>
                        <div class="col-md-6"><strong>Thanh toán:</strong> <span id="trackMethod"></span></div>
                        <div class="col-md-6"><strong>Ngày đặt:</strong> <span id="trackDate"></span></div>
                        <div class="col-md-6"><strong>Tổng tiền:</strong> <span id="trackTotal" class="fw-bold"></span></div>
                    </div>
                </div>
                <div class="modal-footer justify-content-center gap-2 border-top" style="border-color: #dcd6ca !important;">
                    <a id="trackBillLink" href="#" class="btn-editorial d-none">Xem Bill</a>
                    <button type="button" class="btn-editorial" data-bs-dismiss="modal">Đóng</button>
                </div>
            </div>
        </div>
    </div>

    <!-- MODAL XÁC NHẬN HỦY ĐƠN -->
    <div class="modal fade" id="cancelConfirmModal" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content rounded-0 border" style="background: #f6f4ef; border-color: #dcd6ca !important;">
                <div class="modal-header border-bottom" style="border-color: #dcd6ca !important;">
                    <h5 class="modal-title fw-bold font-mono">Xác nhận hủy đơn</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <div class="modal-body font-mono small text-center py-4">
                    Bạn chắc chắn muốn hủy đơn hàng <strong id="cancelOrderCodeText"></strong>?
                </div>
                <div class="modal-footer justify-content-center gap-2 border-top" style="border-color: #dcd6ca !important;">
                    <button type="button" class="btn-editorial" data-bs-dismiss="modal">Quay lại</button>
                    <form id="cancelOrderServerForm" action="${pageContext.request.contextPath}/my-orders" method="post" class="d-inline">
                        <input type="hidden" name="action" value="cancel">
                        <input type="hidden" name="orderId" id="cancelOrderServerId">
                        <button type="button" id="confirmCancelBtn" class="btn-danger-solid">Xác nhận hủy</button>
                    </form>
                </div>
            </div>
        </div>
    </div>

    <jsp:include page="/views/layout/footer.jsp" />

    <script src="${pageContext.request.contextPath}/assets/bootstrap/bootstrap.bundle.min.js"></script>
    <script src="${pageContext.request.contextPath}/assets/js/common/utils.js"></script>
    <script src="${pageContext.request.contextPath}/assets/js/user/user-pages.js"></script>
</body>
</html>
