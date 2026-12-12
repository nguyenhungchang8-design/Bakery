<%@ page contentType="text/html" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Thanh toán - Dolce Lemaire</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/bootstrap/bootstrap.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/common/base.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/user/user.css">
    <style>
        .pay-option {
            border: 1px solid var(--line);
            padding: 1rem;
            cursor: pointer;
        }
        .pay-option.active {
            border-color: var(--ink);
            background-color: var(--cream-card);
        }
        .summary-box {
            background-color: transparent;
            padding: 0;
        }
        @media (min-width: 992px) {
            .checkout-divider {
                border-right: 1px solid var(--line);
                padding-right: 3rem;
            }
            .checkout-right {
                padding-left: 3rem;
            }
        }
    </style>
</head>
<body class="d-flex flex-column min-vh-100">

    <!-- HEADER THANH TOÁN TỐI GIẢN ĐỒNG BỘ MÀU KEM -->
    <div class="border-bottom py-3" style="border-color: var(--line) !important; background-color: var(--cream-bg);">
        <div class="container-fluid px-3 px-lg-5 d-flex justify-content-between align-items-center font-mono small">
            <span class="fw-semibold text-uppercase" style="letter-spacing: 0.08em;">Thanh Toán Bảo Mật</span>
            <a href="${pageContext.request.contextPath}/views/user/shop.jsp" class="text-dark text-decoration-underline">
                Tiếp tục mua sắm
            </a>
        </div>
    </div>

    <main class="container-fluid px-3 px-lg-5 py-5 flex-grow-1">

        <!-- Khối Bước 2 khi chọn PayOS: Bên trái sinh QR - Bên phải thông tin ngân hàng (không có nút bấm thủ công) -->
        <div id="payosQrBox" class="d-none border p-4 p-lg-5 mb-4 font-mono small" style="border-color: var(--ink) !important; background-color: var(--cream-card);">
            <div class="row g-4 align-items-center">
                <!-- Bên trái: Mã QR -->
                <div class="col-md-5 text-center">
                    <div class="bg-white border p-3 mx-auto mb-2" style="width: 220px; height: 220px; display:flex; align-items:center; justify-content:center; border-color: var(--ink) !important;">
                        <img id="payosQrImg" src="" alt="Mã QR PayOS" class="img-fluid d-none" style="max-height:100%;">
                        <div id="payosQrPlaceholder" class="text-center">
                            <strong class="d-block fs-6 mb-1">MÃ QR PAYOS</strong>
                            <span class="text-muted" style="font-size: 0.75rem;">Quét bằng app Ngân hàng</span>
                        </div>
                    </div>
                    <div class="text-muted" style="font-size: 0.78rem;">
                        Đang chờ hệ thống xác nhận tự động...
                    </div>
                </div>

                <!-- Bên phải: Thông tin ngân hàng, STK, Nội dung CK -->
                <div class="col-md-7">
                    <h4 class="fw-bold mb-3" style="font-family: system-ui, sans-serif;">Thông Tin Chuyển Khoản</h4>
                    <table class="table table-sm mb-0" style="border-color: var(--line);">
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
                                <td class="fw-bold py-2 text-end">
                                    <span id="qrAccountNo">0868385897</span>
                                </td>
                            </tr>
                            <tr>
                                <td class="text-muted py-2">Số tiền</td>
                                <td class="fw-bold py-2 text-end" id="qrAmount">0₫</td>
                            </tr>
                            <tr>
                                <td class="text-muted py-2">Nội dung CK</td>
                                <td class="fw-bold py-2 text-end" id="qrTransferContent">-</td>
                            </tr>
                            <tr>
                                <td class="text-muted py-2">Mã Bill</td>
                                <td class="fw-bold py-2 text-end" id="qrBillCode">-</td>
                            </tr>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>

        <!-- Khối thành công + Nút Xem Bill -->
        <div id="orderSuccessBox" class="d-none border p-4 p-lg-5 mb-4 font-mono small" style="border-color: var(--ink) !important; background-color: var(--cream-card);">
            <h4 class="fw-bold mb-2" style="font-family: system-ui, sans-serif;">Đặt hàng thành công</h4>
            <p class="mb-2" id="successOrderMsg"></p>
            <p class="text-muted mb-4" id="successPayMsg"></p>
            <div class="d-flex flex-wrap gap-2">
                <button type="button" class="btn-editorial-dark" onclick="toggleBillModal(true)">
                    Xem hóa đơn (Bill)
                </button>
                <a href="${pageContext.request.contextPath}/views/user/shop.jsp" class="btn-editorial text-decoration-none d-inline-block">
                    Tiếp tục mua sắm
                </a>
            </div>
        </div>

        <!-- BẢNG CHI TIẾT HÓA ĐƠN (BILL) -->
        <div id="billDetailBox" class="d-none border bg-white p-4 p-lg-5 mb-4 font-mono small" style="border-color: var(--ink) !important; max-width: 720px;">
            <div class="d-flex justify-content-between align-items-start border-bottom pb-3 mb-3" style="border-color: var(--line) !important;">
                <div>
                    <h4 class="fw-bold mb-1" style="font-family: system-ui, sans-serif;">Dolce <i>L</i>emaire</h4>
                    <div class="text-muted">52 đường 128, Thủ Đức, TP.HCM &bull; 0868 385 897</div>
                </div>
                <div class="text-end">
                    <div class="fw-bold">HÓA ĐƠN BÁN HÀNG</div>
                    <div id="billCodeView" class="text-muted"></div>
                    <div id="billDateView" class="text-muted"></div>
                </div>
            </div>

            <div class="mb-3 lh-lg">
                <div><strong>Khách hàng:</strong> <span id="billCustName"></span> (<span id="billCustPhone"></span>)</div>
                <div><strong>Địa chỉ giao:</strong> <span id="billCustAddr"></span></div>
                <div><strong>Ghi chú:</strong> <span id="billCustNote"></span></div>
            </div>

            <table class="table table-sm border-top border-bottom mb-3" style="border-color: var(--line) !important;">
                <thead>
                    <tr>
                        <th>Sản phẩm</th>
                        <th class="text-center">SL</th>
                        <th class="text-end">Đơn giá</th>
                        <th class="text-end">Thành tiền</th>
                    </tr>
                </thead>
                <tbody id="billItemsBody"></tbody>
            </table>

            <div class="d-flex justify-content-between mb-1">
                <span>Phương thức thanh toán</span>
                <strong id="billMethodView"></strong>
            </div>
            <div class="d-flex justify-content-between mb-2">
                <span>Trạng thái tiền</span>
                <strong id="billPayStatusView"></strong>
            </div>
            <div class="d-flex justify-content-between fw-bold fs-6 border-top pt-2 mb-4" style="border-color: var(--ink) !important;">
                <span>TỔNG CỘNG</span>
                <span id="billTotalView"></span>
            </div>

            <div class="d-flex gap-2">
                <button type="button" class="btn-editorial-dark" onclick="window.print()">In hóa đơn</button>
                <button type="button" class="btn-editorial" onclick="toggleBillModal(false)">Đóng Bill</button>
            </div>
        </div>

        <div class="row g-4" id="checkoutSection">
            <!-- FORM THÔNG TIN GIAO HÀNG & PHƯƠNG THỨC THANH TOÁN (TRÁI) -->
            <div class="col-lg-7 checkout-divider">
                <form id="checkoutForm" action="${pageContext.request.contextPath}/payment" method="post" onsubmit="handleCheckout(event)">
                    <h5 class="fw-bold mb-3">1. Thông tin giao hàng</h5>
                    <div class="row g-3 font-mono small mb-4">
                        <div class="col-md-6">
                            <label class="form-label fw-bold">Họ và tên</label>
                            <input type="text" name="fullName" id="fullName" class="form-control form-control-mono"
                                   maxlength="50" placeholder="Tên người nhận. VD: Nguyễn Văn A" required>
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
                            <div class="form-check mb-0">
                                <input class="form-check-input" type="radio" name="method" value="cash" checked>
                                <span class="fw-bold">Tiền mặt</span>
                            </div>
                        </label>

                        <label class="pay-option" id="optPayOS" onclick="selectPay('payos')">
                            <div class="form-check mb-0">
                                <input class="form-check-input" type="radio" name="method" value="payos">
                                <span class="fw-bold">Thanh toán QR</span>
                            </div>
                        </label>
                    </div>

                    <button type="submit" id="submitOrderBtn" class="btn-editorial-dark w-100">
                        Xác nhận đặt hàng
                    </button>
                </form>
            </div>

            <!-- TÓM TẮT ĐƠN HÀNG & BILL (PHẢI) -->
            <div class="col-lg-5 checkout-right">
                <div class="summary-box font-mono small">
                    <div class="d-flex justify-content-between align-items-center mb-3">
                        <span class="fw-bold" style="font-family: system-ui, sans-serif;">Tóm tắt đơn hàng</span>
                        <a href="${pageContext.request.contextPath}/views/user/cart.jsp" class="text-dark text-decoration-none" title="Chỉnh sửa giỏ">&#9998;</a>
                    </div>
                    <div id="checkoutItems" class="mb-3"></div>

                    <div class="border-top pt-3" style="border-color: var(--line) !important;">
                        <div class="d-flex justify-content-between mb-2">
                            <span class="text-muted">Tạm tính</span>
                            <span id="coSubtotal">0₫</span>
                        </div>
                        <div class="d-flex justify-content-between mb-3">
                            <span class="text-muted">Phí giao hàng</span>
                            <span>Miễn phí</span>
                        </div>
                        <div class="d-flex justify-content-between fw-bold fs-6 pt-2 border-top" style="border-color: var(--line) !important;">
                            <span>Tổng thanh toán</span>
                            <span id="coTotal">0₫</span>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </main>

    <!-- FOOTER DÙNG CHUNG -->
    <jsp:include page="/views/layout/footer.jsp" />

    <script src="${pageContext.request.contextPath}/assets/bootstrap/bootstrap.bundle.min.js"></script>
    <script>
        function getLocalCart() {
            try { return JSON.parse(localStorage.getItem('dolce_cart')) || []; }
            catch (e) { return []; }
        }
        function saveLocalCart(cart) {
            localStorage.setItem('dolce_cart', JSON.stringify(cart));
        }

        const fmtCo = n => Number(n).toLocaleString('vi-VN') + '₫';

        let lastOrder = null;

        function selectPay(method) {
            document.getElementById('optCash').classList.toggle('active', method === 'cash');
            document.getElementById('optPayOS').classList.toggle('active', method === 'payos');
        }

        function renderCheckoutItems() {
            const cart = typeof getLocalCart === 'function' ? getLocalCart() : [];
            const box = document.getElementById('checkoutItems');
            if (cart.length === 0) {
                box.innerHTML = '<p class="text-muted mb-0">Chưa có sản phẩm nào trong giỏ.</p>';
                document.getElementById('coSubtotal').textContent = '0₫';
                document.getElementById('coTotal').textContent = '0₫';
                return;
            }
            let sum = 0;
            box.innerHTML = cart.map(item => {
                const line = item.price * item.qty;
                sum += line;
                return '<div class="d-flex justify-content-between align-items-center py-2 border-bottom" style="border-color: var(--line) !important;">' +
                    '<div>' +
                        '<div class="fw-semibold">' + item.name + '</div>' +
                        '<div class="text-muted">SL: ' + item.qty + ' &times; ' + fmtCo(item.price) + '</div>' +
                    '</div>' +
                    '<span>' + fmtCo(line) + '</span>' +
                '</div>';
            }).join('');
            document.getElementById('coSubtotal').textContent = fmtCo(sum);
            document.getElementById('coTotal').textContent = fmtCo(sum);
        }

        // Kiểm tra định dạng (giống ValidationUtil.java): trả về [id ô lỗi, câu báo lỗi], hoặc null nếu hợp lệ
        function validateCheckout(name, phone, addr) {
            if (name.length < 2 || name.length > 50 || !/^[\p{L}\p{M}]+( [\p{L}\p{M}]+)*$/u.test(name)) {
                return ['fullName', 'Tên người nhận chỉ gồm chữ cái và khoảng trắng, không chứa số hay ký tự đặc biệt.'];
            }
            if (!/^0\d{9}$/.test(phone)) {
                return ['phone', 'Số điện thoại phải gồm đúng 10 chữ số và bắt đầu bằng 0.'];
            }
            if (addr.length < 5 || addr.length > 200 || !/^[\p{L}\p{M}\d ,.\/\-]+$/u.test(addr) || !/\p{L}/u.test(addr)) {
                return ['shippingAddress', 'Địa chỉ giao hàng không hợp lệ (cần có chữ, không chỉ toàn số, chỉ dùng , . / - làm ký hiệu).'];
            }
            return null;
        }

        function handleCheckout(e) {
            e.preventDefault();
            const cart = getLocalCart();
            if (cart.length === 0) {
                alert('Giỏ hàng đang trống!');
                return;
            }

            const nameVal = document.getElementById('fullName').value.replace(/\s+/g, ' ').trim();
            const phoneVal = document.getElementById('phone').value.trim();
            const addrVal = document.getElementById('shippingAddress').value.replace(/\s+/g, ' ').trim();
            const problem = validateCheckout(nameVal, phoneVal, addrVal);
            if (problem) {
                alert(problem[1]);
                document.getElementById(problem[0]).focus();
                return;
            }
            document.getElementById('fullName').value = nameVal;
            document.getElementById('shippingAddress').value = addrVal;
            const method = document.querySelector('input[name="method"]:checked').value;
            const submitBtn = document.getElementById('submitOrderBtn');
            submitBtn.disabled = true;

            // Gửi đơn lên PaymentServlet (POST /payment) để lưu vào DB; server trả về mã Bill thật
            const params = new URLSearchParams();
            params.append('fullName', nameVal);
            params.append('phone', phoneVal);
            params.append('shippingAddress', addrVal);
            params.append('note', document.getElementById('note').value.trim());
            params.append('method', method);
            cart.forEach(function (i) {
                params.append('itemName', i.name);
                params.append('itemQty', i.qty);
                params.append('itemPrice', i.price);
            });

            fetch('${pageContext.request.contextPath}/payment', {
                method: 'POST',
                headers: { 'Content-Type': 'application/x-www-form-urlencoded; charset=UTF-8' },
                body: params.toString()
            })
            .then(function (r) { return r.json(); })
            .then(function (res) {
                if (!res.ok) {
                    alert(res.message || 'Không đặt được hàng, vui lòng thử lại.');
                    submitBtn.disabled = false;
                    if (res.needLogin) {
                        window.location.href = '${pageContext.request.contextPath}/login';
                    }
                    return;
                }
                finishCheckout(cart, method, res.billCode, res.total);
            })
            .catch(function () {
                alert('Lỗi kết nối tới máy chủ, vui lòng thử lại.');
                submitBtn.disabled = false;
            });
        }

        // Đặt hàng thành công: dựng thông tin Bill, xóa giỏ, hiện QR (PayOS) hoặc màn hình thành công (tiền mặt)
        function finishCheckout(cart, method, billCode, total) {
            lastOrder = {
                billCode: billCode,
                date: new Date().toLocaleString('vi-VN'),
                fullName: document.getElementById('fullName').value.trim(),
                phone: document.getElementById('phone').value.trim(),
                address: document.getElementById('shippingAddress').value.trim(),
                note: document.getElementById('note').value.trim() || 'Không có',
                method: method,
                payStatus: method === 'payos' ? 'Chờ xác nhận thanh toán (unpaid)' : 'Chưa thu (unpaid - thu khi giao)',
                items: cart.slice(),
                total: total
            };

            saveLocalCart([]);
            document.getElementById('checkoutSection').classList.add('d-none');

            if (method === 'payos') {
                // Bên trái sinh QR, bên phải hiện thông tin ngân hàng, STK, nội dung CK
                document.getElementById('payosQrBox').classList.remove('d-none');
                document.getElementById('qrAmount').textContent = fmtCo(total);
                document.getElementById('qrTransferContent').textContent = 'THANHTOAN ' + billCode;
                document.getElementById('qrBillCode').textContent = billCode;

                // Khi nối Backend PayOS thật: gắn link QR vào #payosQrImg và gọi API poll trạng thái đơn
            } else {
                showOrderSuccess(lastOrder);
            }
        }

        function showOrderSuccess(order) {
            document.getElementById('payosQrBox').classList.add('d-none');
            document.getElementById('orderSuccessBox').classList.remove('d-none');
            document.getElementById('successOrderMsg').innerHTML =
                'Mã Bill: <strong>' + order.billCode + '</strong> &bull; Tổng tiền: <strong>' + fmtCo(order.total) + '</strong>';
            document.getElementById('successPayMsg').textContent =
                order.method === 'payos' ? 'Phương thức: Thanh toán QR (PayOS)' : 'Phương thức: Tiền mặt';
            fillBillData(order);
        }

        function fillBillData(order) {
            document.getElementById('billCodeView').textContent = order.billCode;
            document.getElementById('billDateView').textContent = order.date;
            document.getElementById('billCustName').textContent = order.fullName;
            document.getElementById('billCustPhone').textContent = order.phone;
            document.getElementById('billCustAddr').textContent = order.address;
            document.getElementById('billCustNote').textContent = order.note;
            document.getElementById('billMethodView').textContent = order.method === 'payos' ? 'Thanh toán QR (PayOS)' : 'Tiền mặt (COD)';
            document.getElementById('billPayStatusView').textContent = order.payStatus;
            document.getElementById('billTotalView').textContent = fmtCo(order.total);

            document.getElementById('billItemsBody').innerHTML = order.items.map(i =>
                '<tr>' +
                    '<td>' + i.name + '</td>' +
                    '<td class="text-center">' + i.qty + '</td>' +
                    '<td class="text-end">' + fmtCo(i.price) + '</td>' +
                    '<td class="text-end">' + fmtCo(i.price * i.qty) + '</td>' +
                '</tr>'
            ).join('');
        }

        function toggleBillModal(show) {
            document.getElementById('billDetailBox').classList.toggle('d-none', !show);
        }

        renderCheckoutItems();
    </script>
</body>
</html>
