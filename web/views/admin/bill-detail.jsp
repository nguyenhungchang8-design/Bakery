<%@ page contentType="text/html" pageEncoding="UTF-8" %>
    <%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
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
                            <div class="d-flex flex-wrap justify-content-between align-items-center mb-4 mx-auto no-print"
                                style="max-width: 820px;">
                                <%-- // <a href="${pageContext.request.contextPath}/views/admin/manage-bills.jsp"
                                    class="btn-outline-rect">&larr; Quay lại danh sách hóa đơn</a> --%>
                                    <a href="${pageContext.request.contextPath}/admin/bills"
                                        class="btn-outline-rect">&larr; Quay lại danh sách hóa đơn</a>
                                    <button type="button" class="btn-dark-rect" onclick="window.print()">In hóa
                                        đơn</button>
                            </div>

                            <div class="bill-sheet">
                                <div class="d-flex flex-wrap justify-content-between align-items-start pb-3 mb-3 border-bottom"
                                    style="border-color: var(--ink) !important;">
                                    <div>
                                        <div class="fw-bold fs-3" style="letter-spacing: -0.04em;">Dolce <i>L</i>emaire
                                        </div>
                                        <div class="font-mono text-uppercase"
                                            style="font-size: 0.7rem; letter-spacing: 0.08em; color: var(--muted);">
                                            Artisanal Bakery &amp; Patisserie</div>
                                        <div class="font-mono small text-muted mt-1">12 Nguyễn Huệ, Q.1, TP. Hồ Chí Minh
                                        </div>
                                        <div class="font-mono small text-muted">Hotline: 0909 000 111</div>
                                    </div>
                                    <div class="text-md-end font-mono small mt-2 mt-md-0">
                                        <div class="text-uppercase fw-bold fs-5">Hóa Đơn Bán Hàng</div>
                                        <%-- // <div>Mã Bill: <strong id="billCodeText">
                                                <c:out
                                                    value="${not empty requestScope.bill.billCode ? requestScope.bill.billCode : 'BILL-20261206-1021'}" />
                                            </strong>
                                    </div> --%>
                                    <div>Mã Bill: <strong id="billCodeText">
                                            <c:choose>
                                                <c:when test="${not empty requestScope.bill.billCode}">
                                                    <c:out value="${requestScope.bill.billCode}" />
                                                </c:when>
                                                <c:when test="${not empty requestScope.bill}">
                                                    BILL-${requestScope.bill.id}</c:when>
                                                <c:otherwise>BILL-20261206-1021</c:otherwise>
                                            </c:choose>
                                        </strong></div>
                                    <%-- // <div>Mã Đơn: <strong id="billOrderIdText">#DL-${not empty param.orderId ?
                                            param.orderId : '1021'}</strong>
                                </div> --%>
                                <div>Mã Đơn: <strong id="billOrderIdText">#DL-${not empty requestScope.bill ?
                                        requestScope.bill.id : (not empty param.orderId ? param.orderId :
                                        '1021')}</strong></div>
                                <%-- // <div>Ngày xuất: <span id="billDateText">06/12/2026 15:20</span>
                            </div> --%>
                            <div>Ngày xuất: <span id="billDateText">
                                    <c:choose>
                                        <c:when
                                            test="${not empty requestScope.bill and (not empty requestScope.bill.paidAt or not empty requestScope.bill.createdAt)}">
                                            <fmt:formatDate
                                                value="${not empty requestScope.bill.paidAt ? requestScope.bill.paidAt : requestScope.bill.createdAt}"
                                                pattern="dd/MM/yyyy HH:mm" />
                                        </c:when>
                                        <c:otherwise>06/12/2026 15:20</c:otherwise>
                                    </c:choose>
                                </span></div>
                    </div>
                </div>

                <div class="row g-3 mb-3 p-3 border font-mono small"
                    style="border-color: var(--line) !important; background: #f4efe6;">
                    <div class="col-6">
                        <div class="text-muted text-uppercase mb-1" style="font-size: 0.72rem;">Thông tin khách hàng
                        </div>
                        <%-- // <div class="fw-bold" id="billCustomer">Phạm Gia Hân
                    </div> --%>
                    <div class="fw-bold" id="billCustomer">
                        <c:out
                            value="${not empty requestScope.bill ? requestScope.bill.customerName : 'Phạm Gia Hân'}" />
                    </div>
                    <%-- // <div id="billPhone">SĐT: 0944567890
                </div> --%>
                <div id="billPhone">SĐT:
                    <c:out
                        value="${not empty requestScope.bill ? (empty requestScope.bill.customerPhone ? '—' : requestScope.bill.customerPhone) : '0944567890'}" />
                </div>
                <%-- // <div id="billAddress">19 Thảo Điền, TP. Thủ Đức</div> --%>
                    <div id="billAddress">
                        <c:out
                            value="${not empty requestScope.bill ? requestScope.bill.shippingAddress : '19 Thảo Điền, TP. Thủ Đức'}" />
                    </div>
                    <c:if test="${not empty requestScope.bill and not empty requestScope.bill.note}">
                        <div class="text-muted mt-1" style="font-size: 0.76rem;">Ghi chú:
                            <c:out value="${requestScope.bill.note}" />
                        </div>
                    </c:if>
                    </div>
                    <div class="col-6 text-end">
                        <div class="text-muted text-uppercase mb-1" style="font-size: 0.72rem;">Thông tin thanh toán
                        </div>
                        <%-- // <div>Phương thức: <strong id="billMethod">Tiền mặt</strong>
                    </div> --%>
                    <div>Phương thức: <strong id="billMethod">
                            <c:choose>
                                <c:when test="${not empty requestScope.bill}">
                                    ${requestScope.bill.paymentMethod == 'payos' ? 'Thanh toán QR' : 'Tiền mặt'}
                                </c:when>
                                <c:otherwise>Tiền mặt</c:otherwise>
                            </c:choose>
                        </strong></div>
                    <%-- // <div>Trạng thái: <strong id="billPayStatus">Đã thanh toán</strong></div> --%>
                        <div>Trạng thái: <strong id="billPayStatus">
                                <c:choose>
                                    <c:when
                                        test="${not empty requestScope.bill and requestScope.bill.paymentStatus == 'paid'}">
                                        Đã thanh toán</c:when>
                                    <c:when
                                        test="${not empty requestScope.bill and requestScope.bill.paymentStatus == 'unpaid'}">
                                        Chưa thanh toán</c:when>
                                    <c:when
                                        test="${not empty requestScope.bill and requestScope.bill.paymentStatus == 'refunded'}">
                                        Đã hoàn tiền</c:when>
                                    <c:when
                                        test="${not empty requestScope.bill and requestScope.bill.paymentStatus == 'failed'}">
                                        Thất bại</c:when>
                                    <c:otherwise>Đã thanh toán</c:otherwise>
                                </c:choose>
                            </strong></div>
                        <c:if test="${not empty requestScope.bill and not empty requestScope.bill.transactionCode}">
                            <div class="text-muted" style="font-size: 0.76rem;">Mã GD:
                                <c:out value="${requestScope.bill.transactionCode}" />
                            </div>
                        </c:if>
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
                                    <c:choose>
                                        <c:when test="${not empty requestScope.items}">
                                            <c:forEach var="it" items="${requestScope.items}" varStatus="st">
                                                <tr>
                                                    <td>${st.index + 1}</td>
                                                    <td class="fw-semibold">${it.productName}</td>
                                                    <td class="text-muted">${empty it.selectedOption ? '—' :
                                                        it.selectedOption}</td>
                                                    <td class="text-center">${it.quantity}</td>
                                                    <td class="text-end">
                                                        <fmt:formatNumber value="${it.unitPrice}" type="number"
                                                            maxFractionDigits="0" />₫
                                                    </td>
                                                    <td class="text-end fw-semibold">
                                                        <fmt:formatNumber value="${it.unitPrice * it.quantity}"
                                                            type="number" maxFractionDigits="0" />₫
                                                    </td>
                                                </tr>
                                            </c:forEach>
                                        </c:when>
                                        <c:when test="${not empty requestScope.orderItems}">
                                            <c:forEach var="it" items="${requestScope.orderItems}" varStatus="st">
                                                <tr>
                                                    <td>${st.index + 1}</td>
                                                    <td class="fw-semibold">${it.productName}</td>
                                                    <td class="text-muted">${empty it.selectedOption ? '—' :
                                                        it.selectedOption}</td>
                                                    <td class="text-center">${it.quantity}</td>
                                                    <td class="text-end">
                                                        <fmt:formatNumber value="${it.unitPrice}" type="number"
                                                            maxFractionDigits="0" />₫
                                                    </td>
                                                    <td class="text-end fw-semibold">
                                                        <fmt:formatNumber value="${it.unitPrice * it.quantity}"
                                                            type="number" maxFractionDigits="0" />₫
                                                    </td>
                                                </tr>
                                            </c:forEach>
                                        </c:when>
                                    </c:choose>
                                </tbody>
                            </table>
                        </div>

                        <div class="row justify-content-end font-mono small">
                            <div class="col-6 col-md-5">
                                <div class="d-flex justify-content-between py-1">
                                    <span class="text-muted">Tạm tính</span>
                                    <%-- // <span id="billSubtotal">1.250.000₫</span> --%>
                                        <span id="billSubtotal">
                                            <c:choose>
                                                <c:when
                                                    test="${not empty requestScope.bill and not empty requestScope.bill.totalAmount}">
                                                    <fmt:formatNumber value="${requestScope.bill.totalAmount}"
                                                        type="number" maxFractionDigits="0" />₫
                                                </c:when>
                                                <c:otherwise>1.250.000₫</c:otherwise>
                                            </c:choose>
                                        </span>
                                </div>
                                <div class="d-flex justify-content-between py-1">
                                    <span class="text-muted">Phí giao hàng</span>
                                    <span>Miễn phí</span>
                                </div>
                                <div class="d-flex justify-content-between pt-2 mt-2 border-top fs-6 fw-bold"
                                    style="border-color: var(--ink) !important;">
                                    <span>Tổng cộng</span>
                                    <%-- // <span id="billTotal">1.250.000₫</span> --%>
                                        <span id="billTotal">
                                            <c:choose>
                                                <c:when
                                                    test="${not empty requestScope.bill and not empty requestScope.bill.totalAmount}">
                                                    <fmt:formatNumber value="${requestScope.bill.totalAmount}"
                                                        type="number" maxFractionDigits="0" />₫
                                                </c:when>
                                                <c:otherwise>1.250.000₫</c:otherwise>
                                            </c:choose>
                                        </span>
                                </div>
                            </div>
                        </div>

                        <div class="mt-4 pt-3 border-top text-center font-mono small text-muted"
                            style="border-color: var(--line) !important;">
                            Cảm ơn quý khách đã tin tưởng lựa chọn bánh thủ công tại Dolce Lemaire.
                        </div>
                        </div>
                        </main>
                        </div>
                        </div>

                        <script
                            src="${pageContext.request.contextPath}/assets/bootstrap/bootstrap.bundle.min.js"></script>
                        <script src="${pageContext.request.contextPath}/assets/js/common/utils.js"></script>
                        <script src="${pageContext.request.contextPath}/assets/js/admin/admin-common.js"></script>
                        <script>
                            (function () {
                                // var hasServerItems = '${not empty requestScope.orderItems}' === 'true';
                                var hasServerItems = '${not empty requestScope.items or not empty requestScope.orderItems or not empty requestScope.bill}' === 'true';
                                if (hasServerItems) return;

                                var ADMIN_BILLS = {
                                    '1021': {
                                        bill: 'BILL-20261206-1021', date: '06/12/2026 15:20', customer: 'Phạm Gia Hân',
                                        phone: '0944567890', address: '19 Thảo Điền, TP. Thủ Đức',
                                        method: 'Tiền mặt', payStatus: 'Đã thanh toán',
                                        items: [
                                            { name: 'Bánh Kem Hạt Dẻ Sô-cô-la', opt: 'Ganache truyền thống', qty: 2, price: 450000 },
                                            { name: 'Bánh Sừng Bò Hạnh Nhân', opt: 'Hạnh nhân lát', qty: 5, price: 70000 }
                                        ]
                                    },
                                    '1019': {
                                        bill: 'BILL-20261205-1019', date: '05/12/2026 14:10', customer: 'Võ Khánh Linh',
                                        phone: '0977665544', address: '77 Nguyễn Thị Minh Khai, Q.3, TP.HCM',
                                        method: 'Thanh toán QR', payStatus: 'Đã thanh toán',
                                        items: [
                                            { name: 'Bánh Vani Cổ Điển', opt: 'Kem bơ trắng', qty: 1, price: 380000 },
                                            { name: 'Bánh Ngàn Lớp Berry Danish', opt: 'Dâu tây', qty: 4, price: 65000 },
                                            { name: 'Bánh Mì Men Chua Sourdough', opt: 'Cắt lát sẵn', qty: 1, price: 150000 }
                                        ]
                                    },
                                    '1018': {
                                        bill: 'BILL-20261204-1018', date: '04/12/2026 18:05', customer: 'Nguyễn Minh Anh',
                                        phone: '0901234567', address: '45 Lê Lợi, P. Bến Nghé, Q.1, TP.HCM',
                                        method: 'Thanh toán QR', payStatus: 'Đã thanh toán',
                                        items: [{ name: 'Bánh Vani Cổ Điển', opt: 'Kem hạt vani', qty: 1, price: 380000 }]
                                    },
                                    '1017': {
                                        bill: 'BILL-20261203-1017', date: '03/12/2026 11:45', customer: 'Trần Thảo Vy',
                                        phone: '0912345678', address: '88 Pasteur, P. Võ Thị Sáu, Q.3, TP.HCM',
                                        method: 'Tiền mặt', payStatus: 'Đã thanh toán',
                                        items: [{ name: 'Bánh Bông Lan Chanh Vàng', opt: 'Cỡ 8-inch', qty: 2, price: 320000 }]
                                    },
                                    '1016': {
                                        bill: 'BILL-20261202-1016', date: '02/12/2026 16:30', customer: 'Lê Hoàng Nam',
                                        phone: '0933456789', address: '102 Hai Bà Trưng, Q.1, TP.HCM',
                                        method: 'Thanh toán QR', payStatus: 'Đã thanh toán',
                                        items: [{ name: 'Bánh Kem Hạt Dẻ Sô-cô-la', opt: 'Hạt dẻ rang', qty: 1, price: 450000 }]
                                    },
                                    '1015': {
                                        bill: 'BILL-20261201-1015', date: '01/12/2026 09:50', customer: 'Đặng Quốc Bảo',
                                        phone: '0988776655', address: '15 Điện Biên Phủ, Bình Thạnh, TP.HCM',
                                        method: 'Tiền mặt', payStatus: 'Đã thanh toán',
                                        items: [{ name: 'Bánh Ngàn Lớp Berry Danish', opt: 'Phúc bồn tử', qty: 8, price: 65000 }]
                                    }
                                };

                                var params = new URLSearchParams(window.location.search);
                                var oid = params.get('orderId') || '1021';
                                var foundSaved = BakeryAdmin.getSavedBills().find(function (x) { return String(x.orderId) === String(oid); });
                                var b = foundSaved || ADMIN_BILLS[oid] || ADMIN_BILLS['1021'];

                                document.getElementById('billCodeText').textContent = b.bill;
                                document.getElementById('billOrderIdText').textContent = '#DL-' + oid;
                                document.getElementById('billDateText').textContent = b.date;
                                document.getElementById('billCustomer').textContent = b.customer;
                                document.getElementById('billPhone').textContent = 'SĐT: ' + b.phone;
                                document.getElementById('billAddress').textContent = b.address;
                                document.getElementById('billMethod').textContent = b.method;
                                document.getElementById('billPayStatus').textContent = b.payStatus;

                                var total = 0;
                                document.getElementById('billItemsBody').innerHTML = b.items.map(function (it, idx) {
                                    var sub = it.qty * it.price;
                                    total += sub;
                                    return '<tr>' +
                                        '<td>' + (idx + 1) + '</td>' +
                                        '<td class="fw-semibold">' + it.name + '</td>' +
                                        '<td class="text-muted">' + it.opt + '</td>' +
                                        '<td class="text-center">' + it.qty + '</td>' +
                                        '<td class="text-end">' + it.price.toLocaleString('vi-VN') + '₫</td>' +
                                        '<td class="text-end fw-semibold">' + sub.toLocaleString('vi-VN') + '₫</td>' +
                                        '</tr>';
                                }).join('');

                                var totalFmt = total.toLocaleString('vi-VN') + '₫';
                                document.getElementById('billSubtotal').textContent = totalFmt;
                                document.getElementById('billTotal').textContent = totalFmt;
                            })();
                        </script>
            </body>

            </html>