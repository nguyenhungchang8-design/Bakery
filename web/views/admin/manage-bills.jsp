<%@page contentType="text/html" pageEncoding="UTF-8" %>
    <%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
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
                            <div class="d-flex flex-wrap justify-content-between align-items-end pb-3 mb-4 border-bottom"
                                style="border-color: var(--line) !important;">
                                <div>
                                    <p class="font-mono text-uppercase mb-1"
                                        style="font-size: 0.76rem; color: var(--muted);">Lưu trữ đơn đã hoàn thành</p>
                                    <h1 class="h3 fw-bold mb-0">Quản lý hóa đơn</h1>
                                </div>
                                <div class="d-flex flex-wrap gap-2 mt-2 mt-md-0">
                                    <%-- // <input type="text" id="billSearch" class="form-control form-control-mono"
                                        style="width: 240px;" placeholder="Tìm mã hóa đơn / đơn / khách..."> --%>
                                        <input type="text" id="billSearch" name="q"
                                            value="<c:out value='${requestScope.keyword}' />"
                                            class="form-control form-control-mono" style="width: 240px;"
                                            placeholder="Tìm mã hóa đơn / đơn / khách...">
                                        <select id="methodFilter" class="form-select form-select-mono"
                                            style="width: 185px;">
                                            <option value="all">Tất cả phương thức</option>
                                            <option value="cash">Tiền mặt</option>
                                            <option value="payos">Thanh toán QR</option>
                                        </select>
                                </div>
                            </div>

                            <c:if test="${not empty sessionScope.flashSuccess}">
                                <div class="alert rounded-0 font-mono mb-4"
                                    style="background: #e3efe6; border: 1px solid #7dad87; color: #1f542b; font-size: 0.85rem;">
                                    ${sessionScope.flashSuccess}
                                </div>
                                <c:remove var="flashSuccess" scope="session" />
                            </c:if>
                            <c:if test="${not empty sessionScope.flashError}">
                                <div class="alert rounded-0 font-mono mb-4"
                                    style="background: #f6e2e2; border: 1px solid #c98a8a; color: #a61b1b; font-size: 0.85rem;">
                                    ${sessionScope.flashError}
                                </div>
                                <c:remove var="flashError" scope="session" />
                            </c:if>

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
                                                        <%-- // <tr class="bill-row"
                                                            data-search="${b.billCode} ${b.orderId} ${b.customerName}"
                                                            data-method="${b.paymentMethod}"> --%>
                                                            <tr class="bill-row"
                                                                data-search="${b.billCode} ${b.id} ${b.customerName}"
                                                                data-method="${empty b.paymentMethod ? 'cash' : b.paymentMethod}">
                                                                <%-- // <td class="font-mono fw-semibold">${b.billCode}
                                                                    </td> --%>
                                                                    <td class="font-mono fw-semibold">
                                                                        <c:choose>
                                                                            <c:when test="${not empty b.billCode}">
                                                                                ${b.billCode}</c:when>
                                                                            <c:otherwise>BILL-${b.id}</c:otherwise>
                                                                        </c:choose>
                                                                    </td>
                                                                    <%-- // <td class="font-mono">#DL-${b.orderId}</td>
                                                                        --%>
                                                                        <td class="font-mono">#DL-${b.id}</td>
                                                                        <td>${b.customerName}</td>
                                                                        <td>
                                                                            <span
                                                                                class="method-badge ${b.paymentMethod == 'payos' ? 'method-qr' : 'method-cash'}">
                                                                                <%-- // ${b.paymentMethod == 'payos' ? 'Thanh
                                                                                toán QR' : 'Tiền mặt'} --%>
                                                                                ${b.paymentMethod == 'payos' ? 'Thanh toán QR' : 'Tiền mặt'}
                                                                            </span>
                                                                        </td>
                                                                        <td class="font-mono"
                                                                            style="font-size: 0.84rem;">
                                                                            <%-- // <fmt:formatDate
                                                                                value="${b.completedAt}"
                                                                                pattern="dd/MM/yyyy HH:mm" /> --%>
                                                                            <fmt:formatDate
                                                                                value="${not empty b.paidAt ? b.paidAt : b.createdAt}"
                                                                                pattern="dd/MM/yyyy HH:mm" />
                                                                        </td>
                                                                        <td class="font-mono fw-semibold">
                                                                            <%-- // <fmt:formatNumber
                                                                                value="${b.amount}" type="number"
                                                                                maxFractionDigits="0" />đ --%>
                                                                            <fmt:formatNumber value="${b.totalAmount}"
                                                                                type="number" maxFractionDigits="0" />đ
                                                                        </td>
                                                                        <td class="text-end">
                                                                            <%-- // <a
                                                                                href="${pageContext.request.contextPath}/views/admin/bill-detail.jsp?orderId=${b.orderId}"
                                                                                class="btn-outline-rect">Xem Bill</a>
                                                                                --%>
                                                                                <a href="${pageContext.request.contextPath}/admin/bills?orderId=${b.id}"
                                                                                    class="btn-outline-rect">Xem
                                                                                    Bill</a>
                                                                        </td>
                                                            </tr>
                                                    </c:forEach>
                                                </c:when>
                                                <c:when test="${requestScope.bills != null}">
                                                </c:when>
                                                <c:otherwise>
                                                    <tr class="bill-row"
                                                        data-search="BILL-20261206-1021 1021 Phạm Gia Hân"
                                                        data-method="cash">
                                                        <td class="font-mono fw-semibold">BILL-20261206-1021</td>
                                                        <td class="font-mono">#DL-1021</td>
                                                        <td>Phạm Gia Hân</td>
                                                        <td><span class="method-badge method-cash">Tiền mặt</span></td>
                                                        <td class="font-mono" style="font-size: 0.84rem;">06/12/2026
                                                            15:20</td>
                                                        <td class="font-mono fw-semibold">1.250.000đ</td>
                                                        <td class="text-end">
                                                            <a href="${pageContext.request.contextPath}/views/admin/bill-detail.jsp?orderId=1021"
                                                                class="btn-outline-rect">Xem Bill</a>
                                                        </td>
                                                    </tr>
                                                    <tr class="bill-row"
                                                        data-search="BILL-20261205-1019 1019 Võ Khánh Linh"
                                                        data-method="payos">
                                                        <td class="font-mono fw-semibold">BILL-20261205-1019</td>
                                                        <td class="font-mono">#DL-1019</td>
                                                        <td>Võ Khánh Linh</td>
                                                        <td><span class="method-badge method-qr">Thanh toán QR</span>
                                                        </td>
                                                        <td class="font-mono" style="font-size: 0.84rem;">05/12/2026
                                                            14:10</td>
                                                        <td class="font-mono fw-semibold">790.000đ</td>
                                                        <td class="text-end">
                                                            <a href="${pageContext.request.contextPath}/views/admin/bill-detail.jsp?orderId=1019"
                                                                class="btn-outline-rect">Xem Bill</a>
                                                        </td>
                                                    </tr>
                                                    <tr class="bill-row"
                                                        data-search="BILL-20261204-1018 1018 Nguyễn Minh Anh"
                                                        data-method="payos">
                                                        <td class="font-mono fw-semibold">BILL-20261204-1018</td>
                                                        <td class="font-mono">#DL-1018</td>
                                                        <td>Nguyễn Minh Anh</td>
                                                        <td><span class="method-badge method-qr">Thanh toán QR</span>
                                                        </td>
                                                        <td class="font-mono" style="font-size: 0.84rem;">04/12/2026
                                                            18:05</td>
                                                        <td class="font-mono fw-semibold">380.000đ</td>
                                                        <td class="text-end">
                                                            <a href="${pageContext.request.contextPath}/views/admin/bill-detail.jsp?orderId=1018"
                                                                class="btn-outline-rect">Xem Bill</a>
                                                        </td>
                                                    </tr>
                                                    <tr class="bill-row"
                                                        data-search="BILL-20261203-1017 1017 Trần Thảo Vy"
                                                        data-method="cash">
                                                        <td class="font-mono fw-semibold">BILL-20261203-1017</td>
                                                        <td class="font-mono">#DL-1017</td>
                                                        <td>Trần Thảo Vy</td>
                                                        <td><span class="method-badge method-cash">Tiền mặt</span></td>
                                                        <td class="font-mono" style="font-size: 0.84rem;">03/12/2026
                                                            11:45</td>
                                                        <td class="font-mono fw-semibold">640.000đ</td>
                                                        <td class="text-end">
                                                            <a href="${pageContext.request.contextPath}/views/admin/bill-detail.jsp?orderId=1017"
                                                                class="btn-outline-rect">Xem Bill</a>
                                                        </td>
                                                    </tr>
                                                    <tr class="bill-row"
                                                        data-search="BILL-20261202-1016 1016 Lê Hoàng Nam"
                                                        data-method="payos">
                                                        <td class="font-mono fw-semibold">BILL-20261202-1016</td>
                                                        <td class="font-mono">#DL-1016</td>
                                                        <td>Lê Hoàng Nam</td>
                                                        <td><span class="method-badge method-qr">Thanh toán QR</span>
                                                        </td>
                                                        <td class="font-mono" style="font-size: 0.84rem;">02/12/2026
                                                            16:30</td>
                                                        <td class="font-mono fw-semibold">450.000đ</td>
                                                        <td class="text-end">
                                                            <a href="${pageContext.request.contextPath}/views/admin/bill-detail.jsp?orderId=1016"
                                                                class="btn-outline-rect">Xem Bill</a>
                                                        </td>
                                                    </tr>
                                                    <tr class="bill-row"
                                                        data-search="BILL-20261201-1015 1015 Đặng Quốc Bảo"
                                                        data-method="cash">
                                                        <td class="font-mono fw-semibold">BILL-20261201-1015</td>
                                                        <td class="font-mono">#DL-1015</td>
                                                        <td>Đặng Quốc Bảo</td>
                                                        <td><span class="method-badge method-cash">Tiền mặt</span></td>
                                                        <td class="font-mono" style="font-size: 0.84rem;">01/12/2026
                                                            09:50</td>
                                                        <td class="font-mono fw-semibold">520.000đ</td>
                                                        <td class="text-end">
                                                            <a href="${pageContext.request.contextPath}/views/admin/bill-detail.jsp?orderId=1015"
                                                                class="btn-outline-rect">Xem Bill</a>
                                                        </td>
                                                    </tr>
                                                </c:otherwise>
                                            </c:choose>
                                        </tbody>
                                    </table>
                                </div>

                                <div id="emptyBillsMsg" class="text-center py-4 font-mono d-none"
                                    style="color: var(--muted); font-size: 0.88rem;">
                                    Không tìm thấy hóa đơn nào phù hợp.
                                </div>

                                <div class="d-flex flex-wrap justify-content-between align-items-center pt-3 mt-3 border-top"
                                    style="border-color: var(--line) !important;">
                                    <div id="billsPaginationInfo" class="font-mono"
                                        style="font-size: 0.82rem; color: var(--muted);"></div>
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
                        var tbodyEl = document.querySelector('.table-editorial tbody');

                        // Khi chạy dữ liệu thật từ AdminBillServlet (requestScope.bills != null) thì không chèn dữ liệu demo localStorage
                        if ('${requestScope.bills != null}' !== 'true') {
                            BakeryAdmin.getSavedBills().slice().reverse().forEach(function (sb) {
                                var tr = document.createElement('tr');
                                tr.className = 'bill-row';
                                tr.setAttribute('data-search', sb.bill + ' ' + sb.orderId + ' ' + sb.customer);
                                tr.setAttribute('data-method', sb.methodKey || 'cash');
                                var methodCls = (sb.methodKey === 'payos') ? 'method-qr' : 'method-cash';
                                tr.innerHTML =
                                    '<td class="font-mono fw-semibold">' + sb.bill + '</td>' +
                                    '<td class="font-mono">#DL-' + sb.orderId + '</td>' +
                                    '<td>' + sb.customer + '</td>' +
                                    '<td><span class="method-badge ' + methodCls + '">' + sb.method + '</span></td>' +
                                    '<td class="font-mono" style="font-size: 0.84rem;">' + sb.date + '</td>' +
                                    '<td class="font-mono fw-semibold">' + Number(sb.amount).toLocaleString('vi-VN') + 'đ</td>' +
                                    '<td class="text-end"><a href="${pageContext.request.contextPath}/views/admin/bill-detail.jsp?orderId=' + sb.orderId + '" class="btn-outline-rect">Xem Bill</a></td>';
                                tbodyEl.insertBefore(tr, tbodyEl.firstChild);
                            });
                        }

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