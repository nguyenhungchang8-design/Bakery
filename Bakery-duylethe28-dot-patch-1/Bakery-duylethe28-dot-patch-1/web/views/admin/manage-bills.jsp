<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%-- Mở thẳng file JSP (chưa có dữ liệu) thì chuyển qua servlet để lấy dữ liệu từ DB --%>
<c:if test="${empty requestScope.adminLoaded}">
    <c:redirect url="/admin/bills" />
</c:if>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Quản lý hóa đơn — Dolce Lemaire Admin</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/bootstrap/bootstrap.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/common/base.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/admin/admin.css">
</head>
<body>
    <div class="container-fluid">
        <div class="row">
            <jsp:include page="/views/layout/admin-sidebar.jsp">
                <jsp:param name="activeMenu" value="bills" />
            </jsp:include>

            <main class="col-md-9 col-lg-10 px-4 py-4">
                <div class="d-flex flex-wrap justify-content-between align-items-end pb-3 mb-4 border-bottom" style="border-color: var(--line) !important;">
                    <div>
                        <p class="font-mono text-uppercase mb-1" style="font-size: 0.76rem; color: var(--muted);">Lưu trữ đơn đã hoàn thành</p>
                        <h1 class="h3 fw-bold mb-0">Quản lý hóa đơn</h1>
                    </div>
                    <div class="d-flex flex-wrap gap-2 mt-2 mt-md-0">
                        <input type="text" id="billSearch" class="form-control form-control-mono" style="width: 240px;" placeholder="Tìm mã hóa đơn / đơn / khách...">
                        <select id="methodFilter" class="form-select form-select-mono" style="width: 185px;">
                            <option value="all">Tất cả phương thức</option>
                            <option value="cash">Tiền mặt</option>
                            <option value="payos">Thanh toán QR</option>
                        </select>
                    </div>
                </div>

                <div class="editorial-card">
                    <div class="table-responsive">
                        <table class="table table-borderless table-editorial mb-0">
                            <thead>
                                <tr>
                                    <th>Mã hóa đơn</th>
                                    <th>Mã đơn</th>
                                    <th>Khách hàng</th>
                                    <th>Phương thức thanh toán</th>
                                    <th>Ngày hoàn thành</th>
                                    <th>Tổng tiền</th>
                                    <th class="text-end">Thao tác</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:choose>
                                    <c:when test="${not empty requestScope.bills}">
                                        <c:forEach var="b" items="${requestScope.bills}">
                                            <tr class="bill-row"
                                                data-search="<c:out value='${b.billCode} ${b.orderId} ${b.customerName}'/>"
                                                data-method="${b.paymentMethod}">
                                                <td class="font-mono fw-semibold">${b.billCode}</td>
                                                <td class="font-mono">#DL-${b.orderId}</td>
                                                <td><c:out value="${b.customerName}"/></td>
                                                <td>
                                                    <span class="method-badge ${b.paymentMethod == 'payos' ? 'method-qr' : 'method-cash'}">
                                                        ${b.paymentMethod == 'payos' ? 'Thanh toán QR' : 'Tiền mặt'}
                                                    </span>
                                                </td>
                                                <td class="font-mono" style="font-size: 0.84rem;">
                                                    <fmt:formatDate value="${b.completedAt}" pattern="dd/MM/yyyy HH:mm" />
                                                </td>
                                                <td class="font-mono fw-semibold">
                                                    <fmt:formatNumber value="${b.amount}" type="number" maxFractionDigits="0" />đ
                                                </td>
                                                <td class="text-end">
                                                    <a href="${pageContext.request.contextPath}/admin/bills/detail?orderId=${b.orderId}" class="btn-outline-rect">Xem Bill</a>
                                                </td>
                                            </tr>
                                        </c:forEach>
                                    </c:when>
                                </c:choose>
                            </tbody>
                        </table>
                    </div>

                    <div id="emptyBillsMsg" class="text-center py-4 font-mono d-none" style="color: var(--muted); font-size: 0.88rem;">
                        Không tìm thấy hóa đơn nào phù hợp.
                    </div>

                    <div class="d-flex flex-wrap justify-content-between align-items-center pt-3 mt-3 border-top" style="border-color: var(--line) !important;">
                        <div id="billsPaginationInfo" class="font-mono" style="font-size: 0.82rem; color: var(--muted);"></div>
                        <div id="billsPaginationControls" class="d-flex gap-1"></div>
                    </div>
                </div>
            </main>
        </div>
    </div>

    <script src="${pageContext.request.contextPath}/assets/bootstrap/bootstrap.bundle.min.js"></script>
    <script src="${pageContext.request.contextPath}/assets/js/common/utils.js"></script>
    <script src="${pageContext.request.contextPath}/assets/js/admin/admin-common.js"></script>
    <script>
        (function () {
            var searchInput = document.getElementById('billSearch');
            var methodFilter = document.getElementById('methodFilter');
            var pager = BakeryAdmin.initTablePagination({
                pageSize: 10,
                rowSelector: '.bill-row',
                emptyMsgId: 'emptyBillsMsg',
                infoId: 'billsPaginationInfo',
                controlsId: 'billsPaginationControls',
                noun: 'hóa đơn',
                filterFn: function (row) {
                    var q = (searchInput.value || '').trim().toLowerCase();
                    var mt = methodFilter.value;
                    var text = (row.getAttribute('data-search') || '').toLowerCase();
                    var rowMt = row.getAttribute('data-method') || '';
                    return (!q || text.indexOf(q) !== -1) && (mt === 'all' || rowMt === mt);
                }
            });

            searchInput.addEventListener('input', pager.resetAndRender);
            methodFilter.addEventListener('change', pager.resetAndRender);
            pager.render();
        })();
    </script>
</body>
</html>
