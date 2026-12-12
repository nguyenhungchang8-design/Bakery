<%@ page contentType="text/html" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%-- Mở thẳng file JSP (chưa có dữ liệu) thì chuyển qua servlet để lấy dữ liệu từ DB --%>
<c:if test="${empty requestScope.bill}">
    <c:redirect url="/admin/bills" />
</c:if>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Chi tiết hóa đơn — Dolce Lemaire Admin</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/bootstrap/bootstrap.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/common/base.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/admin/admin.css">
</head>
<body>
    <div class="container-fluid">
        <div class="row admin-layout-row">
            <jsp:include page="/views/layout/admin-sidebar.jsp">
                <jsp:param name="activeMenu" value="bills" />
            </jsp:include>

            <main class="col-md-9 col-lg-10 px-4 py-4">
                <div class="d-flex flex-wrap justify-content-between align-items-center mb-4 mx-auto no-print" style="max-width: 820px;">
                    <a href="${pageContext.request.contextPath}/admin/bills" class="btn-outline-rect">&larr; Quay lại danh sách hóa đơn</a>
                    <button type="button" class="btn-dark-rect" onclick="window.print()">In hóa đơn</button>
                </div>

                <div class="bill-sheet">
                    <div class="d-flex flex-wrap justify-content-between align-items-start pb-3 mb-3 border-bottom" style="border-color: var(--ink) !important;">
                        <div>
                            <div class="fw-bold fs-3" style="letter-spacing: -0.04em;">Dolce <i>L</i>emaire</div>
                            <div class="font-mono text-uppercase" style="font-size: 0.7rem; letter-spacing: 0.08em; color: var(--muted);">Artisanal Bakery &amp; Patisserie</div>
                            <div class="font-mono small text-muted mt-1">12 Nguyễn Huệ, Q.1, TP. Hồ Chí Minh</div>
                            <div class="font-mono small text-muted">Hotline: 0909 000 111</div>
                        </div>
                        <div class="text-md-end font-mono small mt-2 mt-md-0">
                            <div class="text-uppercase fw-bold fs-5">Hóa Đơn Bán Hàng</div>
                            <div>Mã Bill: <strong id="billCodeText">
                                <c:out value="${requestScope.bill.billCode}" />
                            </strong></div>
                            <div>Mã Đơn: <strong id="billOrderIdText">#DL-${requestScope.bill.orderId}</strong></div>
                            <div>Ngày xuất: <span id="billDateText"><fmt:formatDate value="${requestScope.bill.date}" pattern="dd/MM/yyyy HH:mm" /></span></div>
                        </div>
                    </div>

                    <div class="row g-3 mb-3 p-3 border font-mono small" style="border-color: var(--line) !important; background: #f4efe6;">
                        <div class="col-6">
                            <div class="text-muted text-uppercase mb-1" style="font-size: 0.72rem;">Thông tin khách hàng</div>
                            <div class="fw-bold" id="billCustomer"><c:out value="${requestScope.bill.customer}" /></div>
                            <div id="billPhone">SĐT: <c:out value="${requestScope.bill.phone}" /></div>
                            <div id="billAddress"><c:out value="${requestScope.bill.address}" /></div>
                        </div>
                        <div class="col-6 text-end">
                            <div class="text-muted text-uppercase mb-1" style="font-size: 0.72rem;">Thông tin thanh toán</div>
                            <div>Phương thức: <strong id="billMethod"><c:out value="${requestScope.bill.methodLabel}" /></strong></div>
                            <div>Trạng thái: <strong id="billPayStatus"><c:out value="${requestScope.bill.payLabel}" /></strong></div>
                        </div>
                    </div>

                    <div class="table-responsive mb-3">
                        <table class="table table-borderless align-middle font-mono small mb-0">
                            <thead style="border-top: 1px solid var(--ink); border-bottom: 1px solid var(--ink);">
                                <tr>
                                    <th style="width: 40px;">STT</th>
                                    <th>Sản phẩm</th>
                                    <th>Tùy chọn</th>
                                    <th class="text-center">SL</th>
                                    <th class="text-end">Đơn giá</th>
                                    <th class="text-end">Thành tiền</th>
                                </tr>
                            </thead>
                            <tbody id="billItemsBody" style="border-bottom: 1px solid var(--ink);">
                                <c:if test="${not empty requestScope.orderItems}">
                                    <c:forEach var="it" items="${requestScope.orderItems}" varStatus="st">
                                        <tr>
                                            <td>${st.index + 1}</td>
                                            <td class="fw-semibold"><c:out value="${it.productName}" /></td>
                                            <td class="text-muted"><c:out value="${empty it.selectedOption ? '—' : it.selectedOption}" /></td>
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
                        <div class="col-6 col-md-5">
                            <div class="d-flex justify-content-between py-1">
                                <span class="text-muted">Tạm tính</span>
                                <span id="billSubtotal"><fmt:formatNumber value="${requestScope.bill.total}" type="number" maxFractionDigits="0" />₫</span>
                            </div>
                            <div class="d-flex justify-content-between py-1">
                                <span class="text-muted">Phí giao hàng</span>
                                <span>Miễn phí</span>
                            </div>
                            <div class="d-flex justify-content-between pt-2 mt-2 border-top fs-6 fw-bold" style="border-color: var(--ink) !important;">
                                <span>Tổng cộng</span>
                                <span id="billTotal"><fmt:formatNumber value="${requestScope.bill.total}" type="number" maxFractionDigits="0" />₫</span>
                            </div>
                        </div>
                    </div>

                    <div class="mt-4 pt-3 border-top text-center font-mono small text-muted" style="border-color: var(--line) !important;">
                        Cảm ơn quý khách đã tin tưởng lựa chọn bánh thủ công tại Dolce Lemaire.
                    </div>
                </div>
            </main>
        </div>
    </div>

    <script src="${pageContext.request.contextPath}/assets/bootstrap/bootstrap.bundle.min.js"></script>
    <script src="${pageContext.request.contextPath}/assets/js/common/utils.js"></script>
    <script src="${pageContext.request.contextPath}/assets/js/admin/admin-common.js"></script>
</body>
</html>
