<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%-- Mở thẳng file JSP (chưa có dữ liệu) thì chuyển qua servlet để lấy dữ liệu từ DB --%>
<c:if test="${empty requestScope.adminLoaded}">
    <c:redirect url="/admin/orders" />
</c:if>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Quản lý đơn hàng — Dolce Lemaire Admin</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/bootstrap/bootstrap.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/common/base.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/admin/admin.css">
</head>
<body>
    <div class="container-fluid">
        <div class="row">
            <jsp:include page="/views/layout/admin-sidebar.jsp">
                <jsp:param name="activeMenu" value="orders" />
            </jsp:include>

            <main class="col-md-9 col-lg-10 px-4 py-4">
                <div class="d-flex flex-wrap justify-content-between align-items-end pb-3 mb-4 border-bottom" style="border-color: var(--line) !important;">
                    <div>
                        <p class="font-mono text-uppercase mb-1" style="font-size: 0.76rem; color: var(--muted);">Quản trị hệ thống</p>
                        <h1 class="h3 fw-bold mb-0">Quản lý đơn hàng &amp; giao nhận</h1>
                    </div>
                    <div class="d-flex flex-wrap gap-2 mt-2 mt-md-0">
                        <input type="text" id="orderSearch" class="form-control form-control-mono" style="width: 240px;" placeholder="Tìm mã đơn / khách hàng / SĐT...">
                        <button type="button" class="btn-dark-rect" data-bs-toggle="modal" data-bs-target="#inStoreOrderModal">+ Tạo đơn tại tiệm</button>
                    </div>
                </div>

                <c:if test="${not empty sessionScope.adminMessage}">
                    <div class="alert rounded-0 font-mono mb-4" style="background: #e3efe6; border: 1px solid #7dad87; color: #1f542b; font-size: 0.85rem;">
                        ${sessionScope.adminMessage}
                    </div>
                    <c:remove var="adminMessage" scope="session" />
                </c:if>

                <div id="demoToast" class="alert rounded-0 font-mono mb-4 d-none" style="background: #e3efe6; border: 1px solid #7dad87; color: #1f542b; font-size: 0.85rem;"></div>

                <!-- Tách riêng từng trạng thái thành các tab xử lý theo quy trình -->
                <div class="status-tabs" id="orderStatusTabs">
                    <button type="button" class="status-tab-btn active" data-tab="pending">
                        Chờ xác nhận <span class="tab-count" data-count-for="pending">0</span>
                    </button>
                    <button type="button" class="status-tab-btn" data-tab="confirmed">
                        Đã xác nhận <span class="tab-count" data-count-for="confirmed">0</span>
                    </button>
                    <button type="button" class="status-tab-btn" data-tab="shipping">
                        Đang giao <span class="tab-count" data-count-for="shipping">0</span>
                    </button>
                    <button type="button" class="status-tab-btn" data-tab="completed">
                        Hoàn thành <span class="tab-count" data-count-for="completed">0</span>
                    </button>
                    <button type="button" class="status-tab-btn" data-tab="cancelled">
                        Đã hủy <span class="tab-count" data-count-for="cancelled">0</span>
                    </button>
                </div>

                <div class="editorial-card">
                    <div class="table-responsive">
                        <table class="table table-borderless table-editorial mb-0">
                            <thead>
                                <tr>
                                    <th>Mã đơn</th>
                                    <th>Khách hàng</th>
                                    <th>Địa chỉ giao</th>
                                    <th>Ngày đặt</th>
                                    <th>Tổng tiền</th>
                                    <th>Thanh toán</th>
                                    <th>Chi tiết</th>
                                    <th class="text-end">Thao tác</th>
                                </tr>
                            </thead>
                            <tbody id="ordersTableBody">
                                <c:choose>
                                    <c:when test="${not empty requestScope.orders}">
                                        <c:forEach var="o" items="${requestScope.orders}">
                                            <tr class="order-row"
                                                data-search="<c:out value='${o.orderId} ${o.customerName} ${o.receiverPhone} ${o.shippingAddress}'/>"
                                                data-status="${o.status}">
                                                <td class="font-mono fw-semibold nowrap">#DL-${o.orderId}</td>
                                                <td class="nowrap">
                                                    <div><c:out value="${o.customerName}"/></div>
                                                    <div class="font-mono" style="font-size: 0.74rem; color: var(--muted);"><c:out value="${o.receiverPhone}"/></div>
                                                </td>
                                                <td class="addr-cell" title="<c:out value='${o.shippingAddress}'/>"><c:out value="${o.shippingAddress}"/></td>
                                                <td class="font-mono nowrap" style="font-size: 0.8rem;">
                                                    <fmt:formatDate value="${o.createdAt}" pattern="dd/MM/yyyy HH:mm" />
                                                </td>
                                                <td class="font-mono fw-semibold nowrap">
                                                    <fmt:formatNumber value="${o.totalAmount}" type="number" maxFractionDigits="0" />đ
                                                </td>
                                                <td class="nowrap">
                                                    <c:choose>
                                                        <c:when test="${o.paymentMethod == 'payos' && o.paid}">
                                                            <span class="status-pill status-completed">QR · Đã thanh toán</span>
                                                        </c:when>
                                                        <c:when test="${o.paymentMethod == 'payos'}">
                                                            <span class="status-pill status-pending">QR · Chờ đối soát</span>
                                                        </c:when>
                                                        <c:when test="${o.paid}">
                                                            <span class="status-pill status-completed">Tiền mặt · Đã thu</span>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <span class="status-pill status-pending">Tiền mặt · Thu khi giao</span>
                                                        </c:otherwise>
                                                    </c:choose>
                                                </td>
                                                <td class="nowrap">
                                                    <button type="button" class="btn-outline-rect view-order-detail" data-order-id="${o.orderId}">Xem món</button>
                                                </td>
                                                <td class="text-end nowrap">
                                                    <div class="d-inline-flex align-items-center gap-1">
                                                        <c:choose>
                                                            <c:when test="${o.status == 'pending'}">
                                                                <form action="${pageContext.request.contextPath}/admin/orders/update-status" method="post" class="d-inline">
                                                                    <input type="hidden" name="orderId" value="${o.orderId}">
                                                                    <input type="hidden" name="status" value="confirmed">
                                                                    <button type="submit" class="btn-dark-rect">Xác nhận</button>
                                                                </form>
                                                                <form action="${pageContext.request.contextPath}/admin/orders/update-status" method="post" class="d-inline"
                                                                      onsubmit="return confirm('Hủy đơn hàng #DL-${o.orderId}?');">
                                                                    <input type="hidden" name="orderId" value="${o.orderId}">
                                                                    <input type="hidden" name="status" value="cancelled">
                                                                    <button type="submit" class="btn-danger-rect">Hủy</button>
                                                                </form>
                                                            </c:when>
                                                            <c:when test="${o.status == 'confirmed'}">
                                                                <form action="${pageContext.request.contextPath}/admin/orders/update-status" method="post" class="d-inline">
                                                                    <input type="hidden" name="orderId" value="${o.orderId}">
                                                                    <input type="hidden" name="status" value="shipping">
                                                                    <button type="submit" class="btn-dark-rect">Giao hàng</button>
                                                                </form>
                                                            </c:when>
                                                            <c:when test="${o.status == 'shipping'}">
                                                                <form action="${pageContext.request.contextPath}/admin/orders/update-status" method="post" class="d-inline">
                                                                    <input type="hidden" name="orderId" value="${o.orderId}">
                                                                    <input type="hidden" name="status" value="completed">
                                                                    <button type="submit" class="btn-dark-rect">Hoàn thành</button>
                                                                </form>
                                                            </c:when>
                                                            <c:otherwise>
                                                                <span class="font-mono" style="font-size: 0.76rem; color: var(--muted);">Đã đóng</span>
                                                            </c:otherwise>
                                                        </c:choose>
                                                    </div>
                                                </td>
                                            </tr>
                                        </c:forEach>
                                    </c:when>
                                </c:choose>
                            </tbody>
                        </table>
                    </div>

                    <div id="emptyOrdersMsg" class="text-center py-4 font-mono d-none" style="color: var(--muted); font-size: 0.88rem;">
                        Không có đơn hàng nào ở trạng thái này.
                    </div>

                    <div class="d-flex flex-wrap justify-content-between align-items-center pt-3 mt-3 border-top" style="border-color: var(--line) !important;">
                        <div id="ordersPaginationInfo" class="font-mono" style="font-size: 0.82rem; color: var(--muted);"></div>
                        <div id="ordersPaginationControls" class="d-flex gap-1"></div>
                    </div>
                </div>
            </main>
        </div>
    </div>

    <!-- Modal tạo đơn mua tại tiệm -->
    <div class="modal fade" id="inStoreOrderModal" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered modal-lg">
            <div class="modal-content rounded-0 border" style="background: #f4efe6; border-color: #cfc6b8 !important;">
                <div class="modal-header border-bottom" style="border-color: #cfc6b8 !important;">
                    <h5 class="modal-title fw-bold font-mono">Tạo &amp; Xác nhận đơn tại tiệm</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <form id="inStoreOrderForm">
                    <div class="modal-body font-mono small">
                        <div class="row g-2 mb-3">
                            <div class="col-md-5">
                                <label class="form-label mb-1">Tên khách hàng</label>
                                <input type="text" id="isCustomerName" class="form-control form-control-sm form-control-mono" placeholder="Nhập tên khách hàng..." required>
                            </div>
                            <div class="col-md-3">
                                <label class="form-label mb-1">Số điện thoại</label>
                                <input type="text" id="isCustomerPhone" class="form-control form-control-sm form-control-mono" placeholder="Nhập SĐT...">
                            </div>
                            <div class="col-md-4">
                                <label class="form-label mb-1">Phương thức thanh toán</label>
                                <select id="isPaymentMethod" class="form-select form-select-sm form-control-mono">
                                    <option value="cash">Tiền mặt</option>
                                    <option value="payos">Thanh toán QR</option>
                                </select>
                            </div>
                        </div>

                        <div class="p-3 border mb-3" style="background: #ece5d8; border-color: #cfc6b8 !important;">
                            <div class="fw-bold mb-2">Chọn bánh</div>
                            <div class="row g-2 align-items-end">
                                <div class="col-md-4">
                                    <label class="form-label mb-1">Sản phẩm</label>
                                    <select id="isProductSelect" class="form-select form-select-sm form-control-mono"></select>
                                </div>
                                <div class="col-md-3">
                                    <label class="form-label mb-1">Tùy chọn</label>
                                    <select id="isOptionSelect" class="form-select form-select-sm form-control-mono"></select>
                                </div>
                                <div class="col-md-2">
                                    <label class="form-label mb-1">Đơn giá (<span id="isStockAvail" class="text-muted">Kho: -</span>)</label>
                                    <input type="text" id="isUnitPrice" class="form-control form-control-sm form-control-mono" readonly>
                                </div>
                                <div class="col-md-1">
                                    <label class="form-label mb-1">SL</label>
                                    <input type="number" id="isQtyInput" class="form-control form-control-sm form-control-mono" value="1" min="1">
                                </div>
                                <div class="col-md-2">
                                    <button type="button" id="isAddItemBtn" class="btn-outline-rect w-100">+ Thêm món</button>
                                </div>
                            </div>
                        </div>

                        <div class="table-responsive border mb-2" style="border-color: #cfc6b8 !important; background: #faf7f2;">
                            <table class="table table-borderless align-middle mb-0">
                                <thead style="border-bottom: 1px solid #1a1917;">
                                    <tr>
                                        <th>Tên bánh</th>
                                        <th>Tùy chọn</th>
                                        <th class="text-center">SL</th>
                                        <th class="text-end">Thành tiền</th>
                                        <th class="text-end"></th>
                                    </tr>
                                </thead>
                                <tbody id="isCartBody"></tbody>
                            </table>
                        </div>
                        <div class="text-end fw-bold fs-6">
                            Tổng thanh toán: <span id="isTotalAmount">0đ</span>
                        </div>
                    </div>
                    <div class="modal-footer justify-content-center gap-2 border-top" style="border-color: #cfc6b8 !important;">
                        <button type="button" class="btn-outline-rect" data-bs-dismiss="modal">Đóng</button>
                        <button type="submit" class="btn-dark-rect">Xác nhận</button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <!-- Modal quét QR thanh toán tại tiệm (giống giao diện User) -->
    <div class="modal fade" id="posQrModal" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered modal-lg">
            <div class="modal-content rounded-0 border" style="background: #ece5d8; border-color: #1a1917 !important;">
                <div class="modal-header border-bottom" style="border-color: #cfc6b8 !important;">
                    <h5 class="modal-title fw-bold font-mono">Thanh toán QR tại quầy</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <div class="modal-body p-4 font-mono small">
                    <div class="row g-4 align-items-center">
                        <div class="col-md-5 text-center">
                            <div class="bg-white border p-3 mx-auto mb-2" style="width: 210px; height: 210px; display:flex; align-items:center; justify-content:center; border-color: #1a1917 !important;">
                                <svg width="175" height="175" viewBox="0 0 29 29" shape-rendering="crispEdges" aria-label="Mã QR PayOS">
                                    <rect width="29" height="29" fill="#ffffff"/>
                                    <path fill="#1a1917" d="M1,1h7v7h-7z M2,2v5h5v-5z M3,3h3v3h-3z M21,1h7v7h-7z M22,2v5h5v-5z M23,3h3v3h-3z M1,21h7v7h-7z M2,22v5h5v-5z M3,23h3v3h-3z M10,2h2v2h-2z M14,1h3v2h-3z M11,5h2v3h-2z M15,4h3v2h-3z M10,10h2v2h-2z M14,9h3v3h-3z M19,10h2v3h-2z M23,10h4v2h-4z M1,10h3v2h-3z M5,11h3v2h-3z M2,14h2v3h-2z M6,15h3v2h-3z M11,14h4v3h-4z M17,15h2v3h-2z M21,14h3v2h-3z M26,14h2v4h-2z M10,19h3v2h-3z M15,19h2v3h-2z M19,19h4v2h-4z M25,20h3v2h-3z M11,23h2v4h-2z M15,24h3v3h-3z M20,23h2v3h-2z M24,24h4v3h-4z"/>
                                </svg>
                            </div>
                            <div class="text-muted" style="font-size: 0.78rem;">
                                Quét bằng app Ngân hàng để thanh toán
                            </div>
                        </div>
                        <div class="col-md-7">
                            <h5 class="fw-bold mb-3" style="font-family: system-ui, sans-serif;">Thông Tin Chuyển Khoản</h5>
                            <table class="table table-sm mb-0" style="border-color: #cfc6b8;">
                                <tbody>
                                    <tr>
                                        <td class="text-muted py-2">Ngân hàng</td>
                                        <td class="fw-bold py-2 text-end">MB Bank (Quân Đội)</td>
                                    </tr>
                                    <tr>
                                        <td class="text-muted py-2">Chủ tài khoản</td>
                                        <td class="fw-bold py-2 text-end">DOLCE LEMAIRE BAKERY</td>
                                    </tr>
                                    <tr>
                                        <td class="text-muted py-2">Số tài khoản</td>
                                        <td class="fw-bold py-2 text-end">0868385897</td>
                                    </tr>
                                    <tr>
                                        <td class="text-muted py-2">Khách hàng</td>
                                        <td class="fw-bold py-2 text-end" id="qrModalCustomer"></td>
                                    </tr>
                                    <tr>
                                        <td class="text-muted py-2">Số tiền</td>
                                        <td class="fw-bold py-2 text-end" id="qrModalAmount">0đ</td>
                                    </tr>
                                    <tr>
                                        <td class="text-muted py-2">Nội dung CK</td>
                                        <td class="fw-bold py-2 text-end" id="qrModalNote">DL1026</td>
                                    </tr>
                                    <tr>
                                        <td class="text-muted py-2">Mã Bill</td>
                                        <td class="fw-bold py-2 text-end" id="qrModalOrderCode">BILL-...</td>
                                    </tr>
                                </tbody>
                            </table>
                        </div>
                    </div>
                </div>
                <div class="modal-footer justify-content-center gap-2 border-top" style="border-color: #cfc6b8 !important;">
                    <button type="button" class="btn-outline-rect" data-bs-dismiss="modal">Quay lại</button>
                    <button type="button" id="confirmQrPaidBtn" class="btn-dark-rect">Đã nhận tiền &amp; Xuất Bill</button>
                </div>
            </div>
        </div>
    </div>

    <!-- Modal chi tiết món bánh trong đơn -->
    <div class="modal fade" id="orderDetailModal" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered modal-lg">
            <div class="modal-content rounded-0 border" style="background: #f4efe6; border-color: #cfc6b8 !important;">
                <div class="modal-header border-bottom" style="border-color: #cfc6b8 !important;">
                    <h5 class="modal-title fw-bold font-mono" id="orderDetailTitle">Chi tiết đơn hàng</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <div class="modal-body font-mono small">
                    <div class="mb-3" id="orderDetailMeta"></div>
                    <div class="table-responsive border" style="border-color: #cfc6b8 !important; background: #ece5d8;">
                        <table class="table table-borderless align-middle mb-0">
                            <thead style="border-bottom: 1px solid #1a1917;">
                                <tr>
                                    <th>Tên bánh</th>
                                    <th>Tùy chọn (options)</th>
                                    <th class="text-center">SL</th>
                                    <th class="text-center">Tồn kho</th>
                                    <th class="text-end">Đơn giá</th>
                                    <th class="text-end">Thành tiền</th>
                                </tr>
                            </thead>
                            <tbody id="orderDetailItems"></tbody>
                        </table>
                    </div>
                </div>
                <div class="modal-footer border-top" style="border-color: #cfc6b8 !important;">
                    <button type="button" class="btn-outline-rect" data-bs-dismiss="modal">Đóng</button>
                </div>
            </div>
        </div>
    </div>

    <script src="${pageContext.request.contextPath}/assets/bootstrap/bootstrap.bundle.min.js"></script>
    <script src="${pageContext.request.contextPath}/assets/js/common/utils.js"></script>
    <script src="${pageContext.request.contextPath}/assets/js/admin/admin-common.js"></script>
    <script>
        (function () {
            var PAGE_SIZE = 10;
            var currentTab = 'pending';
            var currentPage = 1;
            var searchInput = document.getElementById('orderSearch');
            var allRows = Array.prototype.slice.call(document.querySelectorAll('.order-row'));
            var tabButtons = Array.prototype.slice.call(document.querySelectorAll('.status-tab-btn'));
            var emptyMsg = document.getElementById('emptyOrdersMsg');
            var infoEl = document.getElementById('ordersPaginationInfo');
            var controlsEl = document.getElementById('ordersPaginationControls');
            var demoToast = document.getElementById('demoToast');

            var STATUS_META = {
                pending: { label: 'Chờ xác nhận', cls: 'status-pending' },
                confirmed: { label: 'Đã xác nhận', cls: 'status-confirmed' },
                shipping: { label: 'Đang giao', cls: 'status-shipping' },
                completed: { label: 'Hoàn thành', cls: 'status-completed' },
                cancelled: { label: 'Đã hủy', cls: 'status-cancelled' }
            };

            function showToast(msg) {
                if (!demoToast) return;
                demoToast.textContent = msg;
                demoToast.classList.remove('d-none');
            }

            function syncDemoRow(row) {
                if (row.getAttribute('data-mode') !== 'demo') return;
                var st = row.getAttribute('data-status');
                var actionCell = row.querySelector('.action-cell');
                if (!actionCell) return;

                if (st === 'pending') {
                    actionCell.innerHTML =
                        '<button type="button" class="btn-dark-rect" data-next="confirmed">Xác nhận</button>' +
                        '<button type="button" class="btn-danger-rect" data-next="cancelled">Hủy</button>';
                } else if (st === 'confirmed') {
                    actionCell.innerHTML = '<button type="button" class="btn-dark-rect" data-next="shipping">Giao hàng</button>';
                } else if (st === 'shipping') {
                    actionCell.innerHTML = '<button type="button" class="btn-dark-rect" data-next="completed">Hoàn thành</button>';
                } else {
                    actionCell.innerHTML = '';
                }

                actionCell.querySelectorAll('button[data-next]').forEach(function (btn) {
                    btn.addEventListener('click', function () {
                        var nextStatus = btn.getAttribute('data-next');
                        if (nextStatus === 'cancelled' && !confirm('Xác nhận hủy đơn hàng này?')) return;
                        var orderCode = row.cells[0].textContent.trim();
                        if (nextStatus === 'confirmed') {
                            var detailBtn = row.querySelector('.view-order-detail');
                            var oid = detailBtn ? detailBtn.getAttribute('data-order-id') : '';
                            var items = ORDER_ITEMS_MAP[oid] || [];
                            var stockMap = getStockMap();
                            var lacking = items.filter(function (it) {
                                var avail = stockMap.hasOwnProperty(it.name) ? stockMap[it.name] : 20;
                                return avail < it.qty;
                            });
                            if (lacking.length > 0 && !confirm('Cảnh báo: Kho hiện không đủ "' + lacking[0].name + '" (còn ' + (stockMap[lacking[0].name] || 0) + '). Vẫn xác nhận đơn?')) {
                                return;
                            }
                            deductStockItems(items);
                        }
                        row.setAttribute('data-status', nextStatus);
                        syncDemoRow(row);
                        showToast('Đơn ' + orderCode + ' đã chuyển sang trạng thái "' + STATUS_META[nextStatus].label + '".');
                        updateTabCounts();
                        render();
                    });
                });
            }

            function updateTabCounts() {
                var counts = { pending: 0, confirmed: 0, shipping: 0, completed: 0, cancelled: 0 };
                allRows.forEach(function (row) {
                    var st = row.getAttribute('data-status');
                    if (counts.hasOwnProperty(st)) counts[st]++;
                });
                Object.keys(counts).forEach(function (key) {
                    var el = document.querySelector('[data-count-for="' + key + '"]');
                    if (el) el.textContent = String(counts[key]);
                });
            }

            function getFilteredRows() {
                var q = (searchInput.value || '').trim().toLowerCase();
                return allRows.filter(function (row) {
                    var text = (row.getAttribute('data-search') || '').toLowerCase();
                    var rowSt = row.getAttribute('data-status') || '';
                    return rowSt === currentTab && (!q || text.indexOf(q) !== -1);
                });
            }

            function render() {
                var filtered = getFilteredRows();
                var total = filtered.length;
                var totalPages = Math.max(1, Math.ceil(total / PAGE_SIZE));
                if (currentPage > totalPages) currentPage = totalPages;

                allRows.forEach(function (r) { r.style.display = 'none'; });

                if (total === 0) {
                    emptyMsg.classList.remove('d-none');
                    infoEl.textContent = 'Hiển thị 0 đơn hàng';
                    controlsEl.innerHTML = '';
                    return;
                }
                emptyMsg.classList.add('d-none');

                var start = (currentPage - 1) * PAGE_SIZE;
                var end = Math.min(start + PAGE_SIZE, total);
                for (var i = start; i < end; i++) {
                    filtered[i].style.display = '';
                }

                infoEl.textContent = 'Hiển thị ' + (start + 1) + '-' + end + ' / ' + total + ' đơn hàng';
                renderControls(totalPages);
            }

            function renderControls(totalPages) {
                controlsEl.innerHTML = '';
                var prevBtn = document.createElement('button');
                prevBtn.type = 'button';
                prevBtn.className = 'page-btn';
                prevBtn.textContent = 'Trước';
                prevBtn.disabled = currentPage === 1;
                prevBtn.onclick = function () { currentPage--; render(); };
                controlsEl.appendChild(prevBtn);

                for (var p = 1; p <= totalPages; p++) {
                    (function (pageNum) {
                        var btn = document.createElement('button');
                        btn.type = 'button';
                        btn.className = 'page-btn' + (pageNum === currentPage ? ' active' : '');
                        btn.textContent = String(pageNum);
                        btn.onclick = function () { currentPage = pageNum; render(); };
                        controlsEl.appendChild(btn);
                    })(p);
                }

                var nextBtn = document.createElement('button');
                nextBtn.type = 'button';
                nextBtn.className = 'page-btn';
                nextBtn.textContent = 'Sau';
                nextBtn.disabled = currentPage === totalPages;
                nextBtn.onclick = function () { currentPage++; render(); };
                controlsEl.appendChild(nextBtn);
            }

            tabButtons.forEach(function (btn) {
                btn.addEventListener('click', function () {
                    tabButtons.forEach(function (b) { b.classList.remove('active'); });
                    btn.classList.add('active');
                    currentTab = btn.getAttribute('data-tab');
                    currentPage = 1;
                    render();
                });
            });

            searchInput.addEventListener('input', function () { currentPage = 1; render(); });

            allRows.forEach(syncDemoRow);
            updateTabCounts();
            render();

            // Các món của từng đơn (lấy từ DB, do AdminOrderServlet gửi sang)
            var ORDER_ITEMS_MAP = ${requestScope.orderItemsJson};

            // Escape HTML để dữ liệu từ DB không chèn được mã vào trang
            function esc(v) {
                return String(v).replace(/[&<>"']/g, function (c) {
                    return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c];
                });
            }

            function getStockMap() {
                var defaults = {
                    'Bánh Kem Hạt Dẻ Sô-cô-la': 15,
                    'Bánh Vani Cổ Điển': 4,
                    'Bánh Bông Lan Chanh Vàng': 30,
                    'Bánh Su Dài Sô-cô-la': 45,
                    'Bánh Ngàn Lớp Berry Danish': 3,
                    'Bánh Sừng Bò Hạnh Nhân': 40,
                    'Bánh Mì Baguette Pháp': 50,
                    'Bánh Mì Hạt Dinh Dưỡng': 0,
                    'Bánh Mì Men Chua Sourdough': 22
                };
                try {
                    var saved = JSON.parse(localStorage.getItem('dolce_product_stocks') || '{}');
                    Object.keys(saved).forEach(function (k) { defaults[k] = Number(saved[k]); });
                } catch (e) {}
                return defaults;
            }

            function deductStockItems(items) {
                var map = getStockMap();
                items.forEach(function (it) {
                    if (map.hasOwnProperty(it.name)) {
                        map[it.name] = Math.max(0, Number(map[it.name]) - Number(it.qty));
                    }
                });
                localStorage.setItem('dolce_product_stocks', JSON.stringify(map));
            }

            function bindOrderDetailBtn(btn) {
                btn.addEventListener('click', function () {
                    var row = btn.closest('tr');
                    var oid = btn.getAttribute('data-order-id');
                    var items = ORDER_ITEMS_MAP[oid] || [];
                    document.getElementById('orderDetailTitle').textContent = 'Chi tiết đơn ' + row.cells[0].textContent.trim();
                    document.getElementById('orderDetailMeta').innerHTML =
                        '<div><strong>Khách hàng:</strong> ' + esc(row.cells[1].innerText.replace(/\n/g, ' — ')) + '</div>' +
                        '<div><strong>Địa chỉ:</strong> ' + esc(row.cells[2].textContent.trim()) + '</div>' +
                        '<div><strong>Thanh toán:</strong> ' + esc(row.cells[5].textContent.trim()) + '</div>';
                    document.getElementById('orderDetailItems').innerHTML = items.map(function (it) {
                        // stock < 0: sản phẩm ẩn (chưa có trong danh mục) nên không quản lý kho
                        var stockHtml = it.stock < 0
                            ? '<span class="text-muted">—</span>'
                            : (it.stock < it.qty
                                ? '<span class="fw-bold" style="color:#a61b1b;">' + it.stock + ' (Thiếu)</span>'
                                : '<span>' + it.stock + '</span>');
                        return '<tr>' +
                            '<td class="fw-semibold">' + esc(it.name) + '</td>' +
                            '<td class="text-muted">' + esc(it.opt) + '</td>' +
                            '<td class="text-center">' + it.qty + '</td>' +
                            '<td class="text-center">' + stockHtml + '</td>' +
                            '<td class="text-end">' + it.price.toLocaleString('vi-VN') + 'đ</td>' +
                            '<td class="text-end fw-semibold">' + (it.qty * it.price).toLocaleString('vi-VN') + 'đ</td>' +
                        '</tr>';
                    }).join('');
                    new bootstrap.Modal(document.getElementById('orderDetailModal')).show();
                });
            }

            document.querySelectorAll('.view-order-detail').forEach(bindOrderDetailBtn);

            // Tạo đơn mua tại tiệm (POS nhanh)
            var POS_PRODUCTS = [
                { name: 'Bánh Kem Hạt Dẻ Sô-cô-la', price: 450000, opts: ['Ganache truyền thống', 'Hạt dẻ rang'] },
                { name: 'Bánh Vani Cổ Điển', price: 380000, opts: ['Kem bơ trắng', 'Kem hạt vani'] },
                { name: 'Bánh Bông Lan Chanh Vàng', price: 220000, opts: ['Cỡ 6-inch', 'Cỡ 8-inch'] },
                { name: 'Bánh Su Dài Sô-cô-la', price: 55000, opts: ['Sô-cô-la đắng', 'Sô-cô-la sữa'] },
                { name: 'Bánh Ngàn Lớp Berry Danish', price: 65000, opts: ['Dâu tây', 'Phúc bồn tử'] },
                { name: 'Bánh Sừng Bò Hạnh Nhân', price: 65000, opts: ['Hạnh nhân lát', 'Nhân kem'] },
                { name: 'Bánh Mì Baguette Pháp', price: 65000, opts: ['Vỏ giòn vừa', 'Vỏ giòn đậm'] },
                { name: 'Bánh Mì Hạt Dinh Dưỡng', price: 110000, opts: ['Nguyên ổ', 'Cắt lát sẵn'] }
            ];

            var isProdSel = document.getElementById('isProductSelect');
            var isOptSel = document.getElementById('isOptionSelect');
            var isUnitPriceEl = document.getElementById('isUnitPrice');
            var isCartBody = document.getElementById('isCartBody');
            var isTotalEl = document.getElementById('isTotalAmount');
            var inStoreCart = [];
            var pendingQrOrder = null;
            var CTX = '${pageContext.request.contextPath}';

            function syncPosOptions() {
                var idx = Number(isProdSel.value) || 0;
                var p = POS_PRODUCTS[idx] || POS_PRODUCTS[0];
                isOptSel.innerHTML = p.opts.map(function (o) {
                    return '<option value="' + o + '">' + o + '</option>';
                }).join('');
                if (isUnitPriceEl) {
                    isUnitPriceEl.value = p.price.toLocaleString('vi-VN') + 'đ';
                }
                var stockMap = getStockMap();
                var avail = stockMap.hasOwnProperty(p.name) ? stockMap[p.name] : 20;
                var stockEl = document.getElementById('isStockAvail');
                if (stockEl) {
                    stockEl.textContent = 'Kho: ' + avail;
                    stockEl.style.color = avail <= 0 ? '#a61b1b' : (avail <= 14 ? '#7a5813' : '#1f542b');
                }
            }

            isProdSel.innerHTML = POS_PRODUCTS.map(function (p, i) {
                return '<option value="' + i + '">' + p.name + '</option>';
            }).join('');
            syncPosOptions();
            isProdSel.addEventListener('change', syncPosOptions);

            function renderInStoreCart() {
                if (inStoreCart.length === 0) {
                    isCartBody.innerHTML = '';
                    isTotalEl.textContent = '0đ';
                    return;
                }
                var sum = 0;
                isCartBody.innerHTML = inStoreCart.map(function (it, idx) {
                    var sub = it.qty * it.price;
                    sum += sub;
                    return '<tr>' +
                        '<td class="fw-semibold">' + it.name + '</td>' +
                        '<td class="text-muted">' + it.opt + '</td>' +
                        '<td class="text-center">' + it.qty + '</td>' +
                        '<td class="text-end">' + sub.toLocaleString('vi-VN') + 'đ</td>' +
                        '<td class="text-end"><button type="button" class="btn-danger-rect" data-rm-idx="' + idx + '">Xóa</button></td>' +
                    '</tr>';
                }).join('');
                isTotalEl.textContent = sum.toLocaleString('vi-VN') + 'đ';

                isCartBody.querySelectorAll('[data-rm-idx]').forEach(function (rmBtn) {
                    rmBtn.addEventListener('click', function () {
                        inStoreCart.splice(Number(rmBtn.getAttribute('data-rm-idx')), 1);
                        renderInStoreCart();
                    });
                });
            }
            renderInStoreCart();

            document.getElementById('isAddItemBtn').addEventListener('click', function () {
                var p = POS_PRODUCTS[Number(isProdSel.value) || 0];
                var opt = isOptSel.value;
                var qty = Math.max(1, Number(document.getElementById('isQtyInput').value) || 1);
                var stockMap = getStockMap();
                var avail = stockMap.hasOwnProperty(p.name) ? stockMap[p.name] : 20;
                var alreadyInCart = 0;
                inStoreCart.forEach(function (x) { if (x.name === p.name) alreadyInCart += x.qty; });
                if (avail <= 0) {
                    alert('Bánh "' + p.name + '" đã hết hàng trong kho.');
                    return;
                }
                if (alreadyInCart + qty > avail) {
                    alert('Trong kho chỉ còn ' + avail + ' "' + p.name + '".');
                    return;
                }
                var existing = inStoreCart.find(function (x) { return x.name === p.name && x.opt === opt; });
                if (existing) {
                    existing.qty += qty;
                } else {
                    inStoreCart.push({ name: p.name, opt: opt, qty: qty, price: p.price });
                }
                document.getElementById('isQtyInput').value = '1';
                renderInStoreCart();
            });

            // Lưu đơn tại tiệm vào DB (POST /admin/orders/create) rồi mở hóa đơn vừa tạo.
            // Server kiểm tra tồn kho, trừ kho và đánh dấu đơn đã hoàn thành + đã thanh toán.
            function finalizeInStoreOrder(orderData) {
                var params = new URLSearchParams();
                params.append('customer', orderData.customer);
                params.append('phone', orderData.phone === '—' ? '' : orderData.phone);
                params.append('method', orderData.method);
                orderData.items.forEach(function (it) {
                    params.append('itemName', it.name + ' (' + it.opt + ')');
                    params.append('itemQty', it.qty);
                    params.append('itemPrice', it.price);
                });

                fetch(CTX + '/admin/orders/create', {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/x-www-form-urlencoded; charset=UTF-8' },
                    body: params.toString()
                })
                .then(function (r) { return r.json(); })
                .then(function (res) {
                    if (!res.ok) {
                        alert(res.message || 'Không lưu được đơn hàng.');
                        return;
                    }
                    inStoreCart = [];
                    renderInStoreCart();
                    document.getElementById('isCustomerName').value = '';
                    document.getElementById('isCustomerPhone').value = '';
                    window.location.href = CTX + '/admin/bills/detail?orderId=' + res.orderId;
                })
                .catch(function () { alert('Lỗi kết nối tới máy chủ, vui lòng thử lại.'); });
            }

            document.getElementById('inStoreOrderForm').addEventListener('submit', function (e) {
                e.preventDefault();
                if (inStoreCart.length === 0) {
                    alert('Vui lòng thêm ít nhất 1 món bánh vào đơn.');
                    return;
                }
                var cname = document.getElementById('isCustomerName').value.trim();
                var cphone = document.getElementById('isCustomerPhone').value.trim() || '—';
                var pm = document.getElementById('isPaymentMethod').value;
                var total = 0;
                var itemsCopy = inStoreCart.map(function (it) {
                    total += it.qty * it.price;
                    return { name: it.name, opt: it.opt, qty: it.qty, price: it.price };
                });

                var orderData = {
                    customer: cname,
                    phone: cphone,
                    method: pm,
                    total: total,
                    items: itemsCopy
                };

                bootstrap.Modal.getInstance(document.getElementById('inStoreOrderModal')).hide();

                if (pm === 'payos') {
                    pendingQrOrder = orderData;
                    // Mã đơn / mã bill do server tạo sau khi xác nhận đã nhận tiền
                    document.getElementById('qrModalOrderCode').textContent = 'Tạo sau khi xác nhận';
                    document.getElementById('qrModalCustomer').textContent = cname;
                    document.getElementById('qrModalAmount').textContent = total.toLocaleString('vi-VN') + 'đ';
                    document.getElementById('qrModalNote').textContent = 'DLTAITIEM';
                    new bootstrap.Modal(document.getElementById('posQrModal')).show();
                } else {
                    finalizeInStoreOrder(orderData);
                }
            });

            document.getElementById('confirmQrPaidBtn').addEventListener('click', function () {
                if (!pendingQrOrder) return;
                var data = pendingQrOrder;
                pendingQrOrder = null;
                bootstrap.Modal.getInstance(document.getElementById('posQrModal')).hide();
                finalizeInStoreOrder(data);
            });
        })();
    </script>
</body>
</html>
