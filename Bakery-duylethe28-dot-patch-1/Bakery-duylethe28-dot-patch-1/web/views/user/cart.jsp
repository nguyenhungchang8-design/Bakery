<%@ page contentType="text/html" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Giỏ hàng - Dolce Lemaire</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/bootstrap/bootstrap.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/common/base.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/user/user.css">
    <style>
        .summary-box {
            background-color: transparent;
            padding: 0;
        }
        .cart-thumb {
            width: 84px;
            height: 84px;
            border: 1px solid var(--line);
            background-color: var(--cream-card);
            object-fit: contain;
            padding: 6px;
        }
        .qty-btn {
            width: 28px;
            height: 28px;
            border: 1px solid var(--line);
            background: transparent;
            color: var(--ink);
            font-family: ui-monospace, SFMono-Regular, Menlo, Monaco, Consolas, monospace;
        }
        .qty-btn:hover {
            border-color: var(--ink);
        }
        .form-control-mono {
            background-color: transparent;
            border: 1px solid var(--line);
            border-radius: 0;
            font-family: ui-monospace, SFMono-Regular, Menlo, Monaco, Consolas, monospace;
            font-size: 0.85rem;
            color: var(--ink);
        }
        .form-control-mono:focus {
            background-color: transparent;
            border-color: var(--ink);
            box-shadow: none;
        }
        .summary-box {
            background-color: transparent;
            padding: 0;
        }
    </style>
</head>
<body class="d-flex flex-column min-vh-100">

    <!-- HEADER DÙNG CHUNG -->
    <jsp:include page="/views/layout/header.jsp">
        <jsp:param name="activePage" value="cart" />
    </jsp:include>

    <main class="container-fluid px-3 px-lg-5 py-5 flex-grow-1">
        <div class="row g-5">
            <!-- DANH SÁCH SẢN PHẨM TRONG GIỎ (TRÁI - giống ảnh My cart) -->
            <div class="col-lg-8">
                <div class="font-mono small pb-3 border-bottom" style="border-color: var(--line) !important;">
                    Giỏ hàng của tôi
                </div>
                <div id="cartContainer"></div>

                <!-- Thêm ghi chú giống "Add a note" -->
                <div class="pt-3 font-mono small">
                    <a href="javascript:void(0)" class="text-dark text-decoration-none"
                       onclick="document.getElementById('cartNoteWrap').classList.toggle('d-none')">
                        &#128221; Thêm ghi chú đơn hàng
                    </a>
                    <div id="cartNoteWrap" class="mt-2 d-none" style="max-width: 420px;">
                        <input type="text" id="cartNoteInput" class="form-control form-control-sm form-control-mono"
                               placeholder="VD: Giao giờ hành chính..."
                               onchange="localStorage.setItem('dolce_note', this.value)">
                    </div>
                </div>
            </div>

            <!-- TÓM TẮT ĐƠN HÀNG (PHẢI - không đóng khung nặng, chỉ kẻ ngang mảnh) -->
            <div class="col-lg-4">
                <div class="summary-box font-mono small">
                    <div class="pb-3 border-bottom" style="border-color: var(--line) !important;">
                        Tóm tắt đơn hàng
                    </div>

                    <div class="d-flex justify-content-between pt-3 mb-2">
                        <span>Tạm tính</span>
                        <span id="subtotalText">0₫</span>
                    </div>
                    <div class="d-flex justify-content-between mb-1">
                        <span>Giao hàng</span>
                        <span id="shippingText">MIỄN PHÍ</span>
                    </div>
                    <div class="pb-3 mb-3 border-bottom text-muted text-decoration-underline" style="border-color: var(--line) !important;">
                        Việt Nam
                    </div>
                    <div class="d-flex justify-content-between fw-bold fs-6 mb-4">
                        <span>Tổng cộng</span>
                        <span id="totalText">0₫</span>
                    </div>

                    <a href="${pageContext.request.contextPath}/views/user/payment.jsp"
                       class="btn-editorial-dark w-100 d-block text-center text-decoration-none">
                        Thanh toán
                    </a>
                </div>
            </div>
        </div>
    </main>

    <!-- FOOTER DÙNG CHUNG -->
    <jsp:include page="/views/layout/footer.jsp" />

    <script src="${pageContext.request.contextPath}/assets/bootstrap/bootstrap.bundle.min.js"></script>
    <script>
        const CTX = '${pageContext.request.contextPath}';
        const fmt = n => Number(n).toLocaleString('vi-VN') + '₫';

        function getCart() {
            try {
                return JSON.parse(localStorage.getItem('dolce_cart')) || [];
            } catch (e) {
                return [];
            }
        }

        function saveCart(cart) {
            localStorage.setItem('dolce_cart', JSON.stringify(cart));
            const count = cart.reduce((s, i) => s + i.qty, 0);
            const badge = document.getElementById('headerCartCount');
            if (badge) badge.textContent = count;
        }

        function changeQty(idx, delta) {
            const cart = getCart();
            if (!cart[idx]) return;
            cart[idx].qty += delta;
            if (cart[idx].qty <= 0) cart.splice(idx, 1);
            saveCart(cart);
            renderCart();
        }

        function removeItem(idx) {
            const cart = getCart();
            cart.splice(idx, 1);
            saveCart(cart);
            renderCart();
        }

        function renderCart() {
            const cart = getCart();
            const container = document.getElementById('cartContainer');

            if (cart.length === 0) {
                container.innerHTML =
                    '<div class="py-5 border-top border-bottom font-mono small" style="border-color: var(--line) !important;">' +
                        '<p class="text-muted mb-3">Giỏ hàng của bạn đang trống.</p>' +
                        '<a href="' + CTX + '/views/user/shop.jsp" class="btn-editorial text-decoration-none d-inline-block">Tiếp tục chọn bánh</a>' +
                    '</div>';
                document.getElementById('subtotalText').textContent = '0₫';
                document.getElementById('totalText').textContent = '0₫';
                return;
            }

            let subtotal = 0;
            container.innerHTML = cart.map((item, idx) => {
                const lineTotal = item.price * item.qty;
                subtotal += lineTotal;
                return '<div class="d-flex flex-wrap align-items-center justify-content-between gap-3 py-3 border-bottom" style="border-color: var(--line) !important;">' +
                    '<div class="d-flex align-items-center gap-3">' +
                        '<img src="' + item.img + '" alt="' + item.name + '" class="cart-thumb">' +
                        '<div class="font-mono small">' +
                            '<div class="fw-bold">' + item.name + '</div>' +
                            '<div class="text-muted">' + fmt(item.price) + '</div>' +
                        '</div>' +
                    '</div>' +
                    '<div class="d-flex align-items-center gap-2">' +
                        '<button type="button" class="qty-btn" onclick="changeQty(' + idx + ', -1)">-</button>' +
                        '<span class="font-mono small px-2">' + item.qty + '</span>' +
                        '<button type="button" class="qty-btn" onclick="changeQty(' + idx + ', 1)">+</button>' +
                    '</div>' +
                    '<div class="d-flex align-items-center gap-3 font-mono small">' +
                        '<span class="fw-bold">' + fmt(lineTotal) + '</span>' +
                        '<button type="button" class="btn btn-link text-muted p-0 text-decoration-none small" onclick="removeItem(' + idx + ')">Xóa</button>' +
                    '</div>' +
                '</div>';
            }).join('') +
            '<div class="pt-4">' +
                '<a href="' + CTX + '/views/user/shop.jsp" class="btn-editorial text-decoration-none d-inline-block">&larr; Tiếp tục mua thêm</a>' +
            '</div>';

            document.getElementById('subtotalText').textContent = fmt(subtotal);
            document.getElementById('totalText').textContent = fmt(subtotal);
        }

        function submitOrder(e) {
            e.preventDefault();
            const cart = getCart();
            if (cart.length === 0) {
                alert('Giỏ hàng đang trống!');
                return;
            }
            const method = document.querySelector('input[name="payMethod"]:checked').value;
            const total = cart.reduce((s, i) => s + i.price * i.qty, 0);

            if (method === 'payos') {
                alert('Đơn hàng ' + fmt(total) + ' sẽ chuyển sang cổng thanh toán QR PayOS (khi nối CheckoutServlet).');
            } else {
                alert('Đặt hàng Tiền mặt (COD) thành công! Tổng thanh toán: ' + fmt(total));
            }
            saveCart([]);
            renderCart();
        }

        renderCart();
    </script>
</body>
</html>
