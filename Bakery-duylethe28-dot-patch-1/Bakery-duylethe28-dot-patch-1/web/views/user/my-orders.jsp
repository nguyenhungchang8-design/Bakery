<%@ page contentType="text/html" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%-- Mở thẳng file JSP (chưa có dữ liệu đơn hàng) thì chuyển qua MyOrdersServlet để lấy đơn của tài khoản đang đăng nhập --%>
<c:if test="${empty requestScope.ordersJson}">
    <c:redirect url="/my-orders" />
</c:if>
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

    <main class="container-fluid px-3 px-lg-5 py-5 flex-grow-1">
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
                    <tbody id="ordersBody"></tbody>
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
                    <button type="button" id="confirmCancelBtn" class="btn-danger-solid">Xác nhận hủy</button>
                </div>
            </div>
        </div>
    </div>

    <jsp:include page="/views/layout/footer.jsp" />

    <script src="${pageContext.request.contextPath}/assets/bootstrap/bootstrap.bundle.min.js"></script>
    <script src="${pageContext.request.contextPath}/assets/js/common/utils.js"></script>
    <script src="${pageContext.request.contextPath}/assets/js/user/user-common.js"></script>
    <script>
        const CTX = '${pageContext.request.contextPath}';
        // Danh sách đơn của CHÍNH tài khoản đang đăng nhập (MyOrdersServlet lọc theo user_id và gửi sang)
        const ORDERS_DATA = ${requestScope.ordersJson};

        // Escape HTML để dữ liệu từ DB không chèn được mã vào trang
        function esc(v) {
            return String(v).replace(/[&<>"']/g, function (c) {
                return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c];
            });
        }
        const PAGE_SIZE = 10;
        let currentPage = 1;
        let pendingCancelId = null;

        function canViewBill(o) {
            return o.status === 'completed';
        }

        function canTrack(o) {
            return o.status === 'pending' || o.status === 'confirmed' || o.status === 'shipping';
        }

        function statusLabel(st) {
            const map = {
                pending: '<span class="status-pill st-pending">Chờ xác nhận</span>',
                confirmed: '<span class="status-pill st-confirmed">Đã xác nhận</span>',
                shipping: '<span class="status-pill st-shipping">Đang giao</span>',
                completed: '<span class="status-pill st-completed">Hoàn thành</span>',
                cancelled: '<span class="status-pill st-cancelled">Đã hủy</span>'
            };
            return map[st] || st;
        }

        function openCancelModal(id) {
            const o = ORDERS_DATA.find(x => x.id === id);
            if (!o || o.status !== 'pending') return;
            pendingCancelId = id;
            document.getElementById('cancelOrderCodeText').textContent = o.code;
            new bootstrap.Modal(document.getElementById('cancelConfirmModal')).show();
        }

        // Bấm "Xác nhận hủy": gọi MyOrdersServlet (POST action=cancel) để hủy trong DB rồi mới cập nhật bảng
        document.getElementById('confirmCancelBtn').addEventListener('click', function () {
            const id = pendingCancelId;
            const o = ORDERS_DATA.find(x => x.id === id);
            if (o && o.status === 'pending') {
                fetch(CTX + '/my-orders', {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/x-www-form-urlencoded; charset=UTF-8' },
                    body: 'action=cancel&orderId=' + id
                })
                .then(function (r) { return r.json(); })
                .then(function (res) {
                    if (res.ok) {
                        o.status = 'cancelled';
                        renderOrders();
                    } else {
                        alert(res.message || 'Không hủy được đơn hàng.');
                    }
                })
                .catch(function () { alert('Lỗi kết nối tới máy chủ, vui lòng thử lại.'); });
            }
            pendingCancelId = null;
            bootstrap.Modal.getInstance(document.getElementById('cancelConfirmModal')).hide();
        });

        function trackOrder(id) {
            const o = ORDERS_DATA.find(x => x.id === id);
            if (!o) return;
            document.getElementById('trackModalTitle').textContent = 'Tiến trình đơn ' + o.code;
            document.getElementById('trackItems').textContent = o.items;
            document.getElementById('trackMethod').textContent = o.method;
            document.getElementById('trackDate').textContent = o.date;
            document.getElementById('trackTotal').textContent = o.total.toLocaleString('vi-VN') + '₫';

            const billBtn = document.getElementById('trackBillLink');
            if (canViewBill(o)) {
                billBtn.href = CTX + '/views/user/bill.jsp?orderId=' + o.id;
                billBtn.classList.remove('d-none');
            } else {
                billBtn.classList.add('d-none');
            }

            const box = document.getElementById('trackStepperBox');
            if (o.status === 'cancelled') {
                box.innerHTML = '<div class="fw-bold text-center py-2" style="color: #a61b1b;">Đơn hàng này đã bị hủy.</div>';
            } else {
                const steps = [
                    { key: 'pending', label: '1. Chờ xác nhận' },
                    { key: 'confirmed', label: '2. Đã xác nhận' },
                    { key: 'shipping', label: '3. Đang giao' },
                    { key: 'completed', label: '4. Hoàn thành' }
                ];
                const activeIdx = steps.findIndex(s => s.key === o.status);
                box.innerHTML = '<div class="stepper">' + steps.map(function (st, idx) {
                    const cls = idx < activeIdx ? 'done' : (idx === activeIdx ? 'active' : '');
                    const icon = idx < activeIdx ? '✓' : String(idx + 1);
                    return '<div class="step-node ' + cls + '">' +
                        '<div class="step-dot">' + icon + '</div>' +
                        '<div class="step-label">' + st.label + '</div>' +
                    '</div>';
                }).join('') + '</div>';
            }

            new bootstrap.Modal(document.getElementById('trackOrderModal')).show();
        }

        function renderOrders() {
            const totalPages = Math.ceil(ORDERS_DATA.length / PAGE_SIZE) || 1;
            if (currentPage > totalPages) currentPage = totalPages;
            const start = (currentPage - 1) * PAGE_SIZE;
            const slice = ORDERS_DATA.slice(start, start + PAGE_SIZE);

            document.getElementById('ordersBody').innerHTML = ORDERS_DATA.length === 0
                ? '<tr><td colspan="7" class="text-center text-muted py-4">Bạn chưa có đơn hàng nào.</td></tr>'
                : slice.map(o =>
                '<tr>' +
                    '<td class="fw-bold nowrap">' + esc(o.code) + '</td>' +
                    '<td class="nowrap">' + esc(o.date) + '</td>' +
                    '<td>' + esc(o.items) + '</td>' +
                    '<td class="nowrap">' + esc(o.method) + '</td>' +
                    '<td class="fw-bold nowrap">' + o.total.toLocaleString('vi-VN') + '₫</td>' +
                    '<td class="nowrap">' + statusLabel(o.status) + '</td>' +
                    '<td class="text-end nowrap">' +
                        '<div class="d-inline-flex gap-1">' +
                            (canTrack(o)
                                ? '<button type="button" class="btn-editorial" onclick="trackOrder(' + o.id + ')">Theo dõi</button>'
                                : '') +
                            (canViewBill(o)
                                ? '<a href="' + CTX + '/views/user/bill.jsp?orderId=' + o.id + '" class="btn-editorial">Xem Bill</a>'
                                : '') +
                            (o.status === 'pending'
                                ? '<button type="button" class="btn-danger-rect" onclick="openCancelModal(' + o.id + ')">Hủy đơn</button>'
                                : '') +
                            (!canTrack(o) && !canViewBill(o) && o.status !== 'pending'
                                ? '<span class="text-muted">—</span>'
                                : '') +
                        '</div>' +
                    '</td>' +
                '</tr>'
            ).join('');

            document.getElementById('orderPageInfo').textContent =
                'Trang ' + currentPage + ' / ' + totalPages + ' (Tổng ' + ORDERS_DATA.length + ' đơn)';

            let pagHtml = '';
            for (let p = 1; p <= totalPages; p++) {
                pagHtml += '<button type="button" class="page-btn ' + (p === currentPage ? 'active' : '') + '" onclick="currentPage=' + p + '; renderOrders();">' + p + '</button>';
            }
            document.getElementById('orderPagination').innerHTML = pagHtml;
        }

        renderOrders();
    </script>
</body>
</html>
