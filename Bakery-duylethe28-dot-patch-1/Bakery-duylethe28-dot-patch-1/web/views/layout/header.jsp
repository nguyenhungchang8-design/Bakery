<%@ page contentType="text/html" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!-- Header dùng chung cho toàn bộ trang (Full-width Dolce Lemaire style) -->
<header>
    <nav class="navbar navbar-expand-lg navbar-light py-3">
        <div class="container-fluid px-3 px-lg-5">
            <a class="brand-mark fs-5" href="${pageContext.request.contextPath}/index.jsp">
                Dolce <i>L</i>emaire
            </a>

            <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#mainNav">
                <span class="navbar-toggler-icon"></span>
            </button>

            <div class="collapse navbar-collapse" id="mainNav">
                <ul class="navbar-nav mx-auto mb-2 mb-lg-0 nav-mono gap-lg-4">
                    <li class="nav-item">
                        <a class="nav-link ${param.activePage eq 'home' ? 'active' : ''}"
                           href="${pageContext.request.contextPath}${not empty sessionScope.account ? '/views/user/home.jsp' : '/index.jsp'}">Trang chủ</a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link ${param.activePage eq 'shop' ? 'active' : ''}" href="${pageContext.request.contextPath}/views/user/shop.jsp">Cửa hàng</a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link ${param.activePage eq 'about' ? 'active' : ''}" href="${pageContext.request.contextPath}/views/user/about.jsp">Về chúng tôi</a>
                    </li>
                </ul>

                <div class="d-flex align-items-center gap-4 font-mono small">
                    <c:choose>
                        <c:when test="${empty sessionScope.account}">
                            <a href="${pageContext.request.contextPath}/views/common/login.jsp" class="d-inline-flex align-items-center gap-2 text-decoration-none text-dark">
                                <svg width="20" height="20" viewBox="0 0 24 24" fill="currentColor" aria-hidden="true">
                                    <path d="M12 2C6.48 2 2 6.48 2 12s4.48 10 10 10 10-4.48 10-10S17.52 2 12 2zm0 4c1.93 0 3.5 1.57 3.5 3.5S13.93 13 12 13s-3.5-1.57-3.5-3.5S10.07 6 12 6zm0 14c-2.67 0-5.03-1.31-6.48-3.32.03-2.15 4.32-3.33 6.48-3.33 2.15 0 6.45 1.18 6.48 3.33C17.03 18.69 14.67 20 12 20z"/>
                                </svg>
                                <span>Đăng nhập</span>
                            </a>
                        </c:when>
                        <c:otherwise>
                            <a href="${pageContext.request.contextPath}/views/user/profile.jsp" class="text-decoration-none text-dark" title="Thông tin cá nhân">
                                Chào, <strong>${sessionScope.account.fullName}</strong>
                            </a>
                            <c:if test="${sessionScope.account.role eq 'admin'}">
                                <a href="${pageContext.request.contextPath}/views/admin/dashboard.jsp" class="badge bg-dark text-decoration-none">
                                    Quản trị
                                </a>
                            </c:if>
                            <a href="${pageContext.request.contextPath}/views/user/my-orders.jsp" class="text-decoration-none text-dark">Đơn hàng</a>
                            <a href="${pageContext.request.contextPath}/logout" class="text-decoration-none text-muted">Thoát</a>
                        </c:otherwise>
                    </c:choose>

                    <!-- Bấm vào mở ngăn kéo Giỏ hàng trượt từ bên phải (Offcanvas) -->
                    <a href="javascript:void(0)" data-bs-toggle="offcanvas" data-bs-target="#cartDrawer"
                       class="text-decoration-none text-dark" onclick="renderCartDrawer()">
                        Giỏ hàng (<span id="headerCartCount">${empty sessionScope.cartCount ? 0 : sessionScope.cartCount}</span>)
                    </a>
                </div>
            </div>
        </div>
    </nav>
</header>

<!-- NGĂN KÉO GIỎ HÀNG TRƯỢT BÊN PHẢI (Giống mẫu Wix Cart Drawer) -->
<div class="offcanvas offcanvas-end" tabindex="-1" id="cartDrawer"
     style="background-color: #f6f4ef; color: #1a1917; width: 400px; max-width: 100vw;">
    <div class="offcanvas-header border-bottom mx-3 px-0 py-3" style="border-color: #1a1917 !important;">
        <h6 class="offcanvas-title mb-0 font-mono">
            <strong>Giỏ hàng</strong> (<span id="drawerCountLabel">0 món</span>)
        </h6>
        <button type="button" class="btn-close text-reset" data-bs-dismiss="offcanvas" aria-label="Close"></button>
    </div>

    <div class="offcanvas-body d-flex flex-column px-3">
        <!-- Danh sách món trong drawer -->
        <div id="drawerItems" class="flex-grow-1 overflow-auto"></div>

        <!-- Phần tổng tiền & nút Thanh toán ở đáy -->
        <div class="border-top pt-3 mt-3" style="border-color: #dcd6ca !important;">
            <div class="d-flex justify-content-between align-items-center font-mono mb-1">
                <span>Tạm tính</span>
                <strong id="drawerTotal">0₫</strong>
            </div>
            <p class="font-mono text-muted mb-3" style="font-size: 0.78rem;">
                Phí giao hàng sẽ được tính khi thanh toán.
            </p>

            <a href="${pageContext.request.contextPath}/views/user/payment.jsp"
               class="btn w-100 rounded-0 font-mono small py-2 mb-2 text-decoration-none"
               style="background-color: #1a1917; color: #f6f4ef; border: 1px solid #1a1917;">
                Thanh toán
            </a>
            <a href="${pageContext.request.contextPath}/views/user/cart.jsp"
               class="btn w-100 rounded-0 font-mono small py-2 text-decoration-none"
               style="background-color: transparent; color: #1a1917; border: 1px solid #1a1917;">
                Xem giỏ hàng
            </a>
        </div>
    </div>
</div>

<script>
    // GIỎ HÀNG riêng từng tài khoản: giỏ lưu ở localStorage của TRÌNH DUYỆT nên mặc định mọi tài khoản
    // dùng chung. Mỗi lần tải trang, so tài khoản đang dùng với tài khoản đã tạo giỏ:
    //   - Khác tài khoản (vd: user A đăng xuất, user B đăng nhập) -> xóa giỏ cũ, B không thấy giỏ của A
    //   - Giỏ tạo khi chưa đăng nhập ("anon") -> giữ lại và dùng tiếp sau khi đăng nhập
    (function () {
        var owner = '${empty sessionScope.account ? "anon" : sessionScope.account.id}';
        try {
            var prev = localStorage.getItem('dolce_cart_owner');
            if (prev !== null && prev !== 'anon' && prev !== owner) {
                localStorage.removeItem('dolce_cart');
                localStorage.removeItem('dolce_note');
            }
            localStorage.setItem('dolce_cart_owner', owner);
        } catch (e) { /* trình duyệt chặn localStorage thì bỏ qua */ }
    })();

    function getLocalCart() {
        try { return JSON.parse(localStorage.getItem('dolce_cart')) || []; }
        catch (e) { return []; }
    }

    function saveLocalCart(cart) {
        localStorage.setItem('dolce_cart', JSON.stringify(cart));
        const totalQty = cart.reduce((s, i) => s + i.qty, 0);
        const el = document.getElementById('headerCartCount');
        if (el) el.textContent = totalQty;
    }

    function addToLocalCart(name, price, img) {
        const cart = getLocalCart();
        const existing = cart.find(i => i.name === name);
        if (existing) existing.qty += 1;
        else cart.push({ name: name, price: Number(price), img: img, qty: 1 });
        saveLocalCart(cart);
        renderCartDrawer();

        // Tự động mở ngăn kéo giỏ hàng khi bấm +
        const drawerEl = document.getElementById('cartDrawer');
        if (drawerEl && typeof bootstrap !== 'undefined') {
            bootstrap.Offcanvas.getOrCreateInstance(drawerEl).show();
        }
    }

    function drawerChangeQty(idx, delta) {
        const cart = getLocalCart();
        if (!cart[idx]) return;
        cart[idx].qty += delta;
        if (cart[idx].qty <= 0) cart.splice(idx, 1);
        saveLocalCart(cart);
        renderCartDrawer();
        if (typeof renderCart === 'function') renderCart();
    }

    function drawerRemoveItem(idx) {
        const cart = getLocalCart();
        cart.splice(idx, 1);
        saveLocalCart(cart);
        renderCartDrawer();
        if (typeof renderCart === 'function') renderCart();
    }

    function renderCartDrawer() {
        const cart = getLocalCart();
        const totalQty = cart.reduce((s, i) => s + i.qty, 0);
        const countLabel = document.getElementById('drawerCountLabel');
        const itemsEl = document.getElementById('drawerItems');
        const totalEl = document.getElementById('drawerTotal');
        if (!itemsEl) return;

        countLabel.textContent = totalQty + ' món';
        if (cart.length === 0) {
            itemsEl.innerHTML = '<p class="font-mono small text-muted py-4">Giỏ hàng của bạn đang trống.</p>';
            totalEl.textContent = '0₫';
            return;
        }

        let sum = 0;
        itemsEl.innerHTML = cart.map((item, idx) => {
            const line = item.price * item.qty;
            sum += line;
            return '<div class="d-flex gap-3 py-3 border-bottom" style="border-color: #e2dad0 !important;">' +
                '<img src="' + item.img + '" alt="' + item.name + '" style="width:72px; height:72px; object-fit:contain; border:1px solid #dcd6ca; background:#ece5d8; padding:4px; flex-shrink:0;">' +
                '<div class="flex-grow-1 font-mono small">' +
                    '<div class="d-flex justify-content-between align-items-start gap-2 mb-2">' +
                        '<span class="fw-semibold">' + item.name + '</span>' +
                        '<button type="button" class="btn btn-link p-0 text-muted text-decoration-none" title="Xóa" onclick="drawerRemoveItem(' + idx + ')">&#128465;</button>' +
                    '</div>' +
                    '<div class="d-flex justify-content-between align-items-center">' +
                        '<div class="d-inline-flex align-items-center border" style="border-color: #dcd6ca !important;">' +
                            '<button type="button" class="btn btn-sm px-2 py-0 border-0" onclick="drawerChangeQty(' + idx + ', -1)">-</button>' +
                            '<span class="px-2">' + item.qty + '</span>' +
                            '<button type="button" class="btn btn-sm px-2 py-0 border-0" onclick="drawerChangeQty(' + idx + ', 1)">+</button>' +
                        '</div>' +
                        '<span>' + line.toLocaleString('vi-VN') + '₫</span>' +
                    '</div>' +
                '</div>' +
            '</div>';
        }).join('');
        totalEl.textContent = sum.toLocaleString('vi-VN') + '₫';
    }

    (function () {
        const cart = getLocalCart();
        const el = document.getElementById('headerCartCount');
        if (el && cart.length > 0) {
            el.textContent = cart.reduce((s, i) => s + i.qty, 0);
        }
    })();
</script>
