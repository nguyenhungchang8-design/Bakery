(function (window, document) {
    'use strict';

    var cfg = document.getElementById('headerCartConfig');
    var HEADER_CTX = cfg ? (cfg.getAttribute('data-ctx') || '') : '';
    var IS_USER_LOGGED_IN = cfg && cfg.getAttribute('data-logged-in') === 'true';

    function addToDbCart(productId) {
        if (!IS_USER_LOGGED_IN) {
            window.location.href = HEADER_CTX + '/login';
            return;
        }
        fetch(HEADER_CTX + '/cart', {
            method: 'POST',
            headers: { 'Content-Type': 'application/x-www-form-urlencoded;charset=UTF-8' },
            body: 'action=add&ajax=1&quantity=1&productId=' + encodeURIComponent(productId)
        })
        .then(function (r) { return r.json(); })
        .then(function (res) {
            if (res && res.ok) {
                var el = document.getElementById('headerCartCount');
                if (el) el.textContent = res.cartCount;
                renderCartDrawer();
                var drawerEl = document.getElementById('cartDrawer');
                if (drawerEl && typeof bootstrap !== 'undefined') {
                    bootstrap.Offcanvas.getOrCreateInstance(drawerEl).show();
                }
            } else {
                alert('Số lượng sản phẩm vượt quá tồn kho hoặc sản phẩm đã ngừng bán.');
            }
        });
    }

    function drawerChangeQty(cartItemId, newQty) {
        if (!IS_USER_LOGGED_IN) return;
        fetch(HEADER_CTX + '/cart', {
            method: 'POST',
            headers: { 'Content-Type': 'application/x-www-form-urlencoded;charset=UTF-8' },
            body: 'action=update&ajax=1&cartItemId=' + encodeURIComponent(cartItemId) + '&quantity=' + encodeURIComponent(newQty)
        })
        .then(function (r) { return r.json(); })
        .then(function (res) {
            if (res && !res.ok) {
                alert('Số lượng sản phẩm vượt quá tồn kho.');
            }
            renderCartDrawer();
        });
    }

    function drawerRemoveItem(cartItemId) {
        if (!IS_USER_LOGGED_IN) return;
        fetch(HEADER_CTX + '/cart', {
            method: 'POST',
            headers: { 'Content-Type': 'application/x-www-form-urlencoded;charset=UTF-8' },
            body: 'action=remove&ajax=1&cartItemId=' + encodeURIComponent(cartItemId)
        }).then(function () { renderCartDrawer(); });
    }

    function renderCartDrawer() {
        var countLabel = document.getElementById('drawerCountLabel');
        var itemsEl = document.getElementById('drawerItems');
        var totalEl = document.getElementById('drawerTotal');
        if (!itemsEl) return;

        if (!IS_USER_LOGGED_IN) {
            countLabel.textContent = '0 món';
            itemsEl.innerHTML = '<p class="font-mono small text-muted py-4">Vui lòng đăng nhập để xem giỏ hàng.</p>';
            totalEl.textContent = '0₫';
            return;
        }

        fetch(HEADER_CTX + '/cart?format=json')
            .then(function (r) { return r.json(); })
            .then(function (data) {
                var items = (data && data.items) ? data.items : [];
                var totalQty = data ? (data.count || 0) : 0;
                var headerEl = document.getElementById('headerCartCount');
                if (headerEl) headerEl.textContent = totalQty;
                countLabel.textContent = totalQty + ' món';
                if (items.length === 0) {
                    itemsEl.innerHTML = '<p class="font-mono small text-muted py-4">Giỏ hàng của bạn đang trống.</p>';
                    totalEl.textContent = '0₫';
                    return;
                }
                itemsEl.innerHTML = items.map(function (item) {
                    var price = Number(item.productPrice || 0);
                    var qty = Number(item.quantity || 1);
                    var line = price * qty;
                    var fb = ['/picture/products/chocolate-hazelnut-cake.png','/picture/products/classic-vanilla-cake.png','/picture/products/lemon-loaf-cake.png','/picture/products/chocolate-eclair.png'][item.productId % 4];
                    var img = item.productImage ? (item.productImage.startsWith('http') ? item.productImage : HEADER_CTX + (item.productImage.startsWith('/') ? '' : '/') + item.productImage) : (HEADER_CTX + fb);
                    return '<div class="d-flex gap-3 py-3 border-bottom" style="border-color: #e2dad0 !important;">' +
                        '<img src="' + img + '" onerror="this.onerror=null;this.src=\'' + HEADER_CTX + fb + '\';" alt="' + item.productName + '" style="width:72px; height:72px; object-fit:contain; border:1px solid #dcd6ca; background:#ece5d8; padding:4px; flex-shrink:0;">' +
                        '<div class="flex-grow-1 font-mono small" style="min-width:0;">' +
                            '<div class="d-flex justify-content-between align-items-start gap-2 mb-2">' +
                                '<span class="fw-semibold">' + item.productName + '</span>' +
                                '<button type="button" class="btn btn-link btn-sm p-1 shadow-none text-muted text-decoration-none flex-shrink-0" title="Xóa" onclick="drawerRemoveItem(' + item.id + ')">&#128465;</button>' +
                            '</div>' +
                            '<div class="d-flex justify-content-between align-items-center">' +
                                '<div class="d-inline-flex align-items-center border" style="border-color: #dcd6ca !important;">' +
                                    '<button type="button" class="btn btn-sm px-2 py-0 border-0" onclick="drawerChangeQty(' + item.id + ', ' + (qty - 1) + ')">-</button>' +
                                    '<span class="px-2">' + qty + '</span>' +
                                    '<button type="button" class="btn btn-sm px-2 py-0 border-0" onclick="drawerChangeQty(' + item.id + ', ' + (qty + 1) + ')">+</button>' +
                                '</div>' +
                                '<span>' + line.toLocaleString('vi-VN') + '₫</span>' +
                            '</div>' +
                        '</div>' +
                    '</div>';
                }).join('');
                totalEl.textContent = Number(data.total || 0).toLocaleString('vi-VN') + '₫';
            })
            .catch(function () {});
    }

    window.addToDbCart = addToDbCart;
    window.drawerChangeQty = drawerChangeQty;
    window.drawerRemoveItem = drawerRemoveItem;
    window.renderCartDrawer = renderCartDrawer;

    (function initHeaderCount() {
        var el = document.getElementById('headerCartCount');
        if (IS_USER_LOGGED_IN) {
            localStorage.removeItem('dolce_cart');
            fetch(HEADER_CTX + '/cart?format=json')
                .then(function (r) { return r.json(); })
                .then(function (data) {
                    if (el && data) el.textContent = data.count || 0;
                })
                .catch(function () {});
        } else if (el) {
            el.textContent = '0';
        }
    })();
})(window, document);
