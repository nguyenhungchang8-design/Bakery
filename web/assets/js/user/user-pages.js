(function (window, document) {
    'use strict';

    // ==================== 1. ĐĂNG KÝ (register.jsp) ====================
    window.checkMatch = function () {
        var p1 = document.getElementById('regPass');
        var p2 = document.getElementById('regConfirm');
        if (p1 && p2 && p1.value !== p2.value) {
            alert('Mật khẩu nhập lại không khớp!');
            return false;
        }
        return true;
    };

    // ==================== 2. HỒ SƠ CÁ NHÂN (profile.jsp) ====================
    var changePassForm = document.getElementById('changePassForm');
    if (changePassForm) {
        changePassForm.addEventListener('submit', function (e) {
            var newP = document.getElementById('pfNewPass').value;
            var confP = document.getElementById('pfConfirmPass').value;
            var alertEl = document.getElementById('profileAlert');
            if (newP !== confP) {
                e.preventDefault();
                if (alertEl) {
                    alertEl.textContent = 'Mật khẩu xác nhận không khớp với mật khẩu mới.';
                    alertEl.classList.remove('d-none');
                    alertEl.style.background = '#f6e2e2';
                    alertEl.style.border = '1px solid #c98a8a';
                    alertEl.style.color = '#a61b1b';
                }
            }
        });
    }

    // ==================== 3. CỬA HÀNG (shop.jsp) ====================
    var productGrid = document.getElementById('productGrid');
    if (productGrid) {
        var currentCat = 'all';
        var shopPage = 1;
        var SHOP_PAGE_SIZE = 6;

        window.filterCat = function (cat, btn) {
            currentCat = cat;
            shopPage = 1;
            document.querySelectorAll('.cat-btn').forEach(function (b) { b.classList.remove('active'); });
            if (btn) btn.classList.add('active');
            window.applyFilters();
        };

        window.applyFilters = function (resetPage) {
            if (resetPage !== false) shopPage = 1;
            var maxPrice = Number(document.getElementById('priceRange').value);
            document.getElementById('priceVal').textContent = maxPrice.toLocaleString('vi-VN') + '₫';
            var query = document.getElementById('searchInput').value.trim().toLowerCase();
            var sort = document.getElementById('sortSelect').value;

            var items = Array.prototype.slice.call(productGrid.querySelectorAll('.product-item'));
            if (sort === 'asc') items.sort(function (a, b) { return Number(a.dataset.price) - Number(b.dataset.price); });
            else if (sort === 'desc') items.sort(function (a, b) { return Number(b.dataset.price) - Number(a.dataset.price); });
            items.forEach(function (el) { productGrid.appendChild(el); });

            var matched = [];
            items.forEach(function (el) {
                var matchCat = currentCat === 'all' || el.dataset.cat === currentCat;
                var matchPrice = Number(el.dataset.price) <= maxPrice;
                var matchName = (el.dataset.name || '').toLowerCase().indexOf(query) !== -1;
                if (matchCat && matchPrice && matchName) matched.push(el);
                el.style.display = 'none';
            });

            var totalPages = Math.ceil(matched.length / SHOP_PAGE_SIZE) || 1;
            if (shopPage > totalPages) shopPage = totalPages;
            var start = (shopPage - 1) * SHOP_PAGE_SIZE;
            matched.slice(start, start + SHOP_PAGE_SIZE).forEach(function (el) { el.style.display = ''; });

            document.getElementById('countLabel').textContent = matched.length + ' sản phẩm';
            document.getElementById('shopPageInfo').textContent = 'Trang ' + shopPage + ' / ' + totalPages;

            var pagEl = document.getElementById('shopPagination');
            pagEl.innerHTML = '';
            for (var p = 1; p <= totalPages; p++) {
                (function (pageNum) {
                    var btn = document.createElement('button');
                    btn.type = 'button';
                    btn.className = 'page-btn ' + (pageNum === shopPage ? 'active' : '');
                    btn.textContent = pageNum;
                    btn.onclick = function () { shopPage = pageNum; window.applyFilters(false); };
                    pagEl.appendChild(btn);
                })(p);
            }
        };

        window.applyFilters(false);
    }

    // ==================== 4. CHI TIẾT SẢN PHẨM (product-detail.jsp) ====================
    var detailRoot = document.getElementById('productDetailPage');
    if (detailRoot) {
        var maxStock = Number(detailRoot.getAttribute('data-max-stock') || 0);
        var currentQty = 1;

        window.switchImg = function (btn, src) {
            var mainImg = document.getElementById('mainProductImg');
            if (mainImg) mainImg.src = src;
            document.querySelectorAll('#thumbList .thumb-btn').forEach(function (b) { b.classList.remove('active'); });
            if (btn) btn.classList.add('active');
        };

        window.selectOpt = function (btn, optVal) {
            var optInput = document.getElementById('selectedOptionInput');
            if (optInput) optInput.value = optVal;
            document.querySelectorAll('#optionList .opt-pill').forEach(function (b) { b.classList.remove('active'); });
            if (btn) btn.classList.add('active');
        };

        window.changeDetailQty = function (delta) {
            if (maxStock <= 0) return;
            currentQty = Math.max(1, Math.min(maxStock, currentQty + delta));
            document.getElementById('detailQty').textContent = currentQty;
            document.getElementById('detailQtyInput').value = currentQty;
        };
    }

    // ==================== 5. THANH TOÁN & PAYOS (payment.jsp) ====================
    var payRoot = document.getElementById('paymentPage');
    if (payRoot) {
        window.selectPay = function (method) {
            var cashEl = document.getElementById('optCash');
            var payosEl = document.getElementById('optPayOS');
            if (cashEl) cashEl.classList.toggle('active', method === 'cash');
            if (payosEl) payosEl.classList.toggle('active', method === 'payos');
        };

        window.copyQrField = function (elId, btn) {
            var el = document.getElementById(elId);
            if (!el || !navigator.clipboard) return;
            navigator.clipboard.writeText(el.textContent.trim()).then(function () {
                var old = btn.textContent;
                btn.textContent = 'Đã chép';
                setTimeout(function () { btn.textContent = old; }, 1500);
            });
        };

        var ctx = payRoot.getAttribute('data-ctx') || '';
        var activePayosOrder = payRoot.getAttribute('data-payos-order') || '';
        var qrOrderId = payRoot.getAttribute('data-qr-order-id') || '';
        if (activePayosOrder) {
            var pollTimer = setInterval(function () {
                fetch(ctx + '/checkout?action=checkPayosStatus&orderCode=' + encodeURIComponent(activePayosOrder))
                    .then(function (r) { return r.json(); })
                    .then(function (res) {
                        if (res && res.paid) {
                            clearInterval(pollTimer);
                            var badge = document.getElementById('payosQrStatusBadge');
                            if (badge) {
                                badge.textContent = 'Đã thanh toán';
                                badge.style.background = '#eaf6ed';
                                badge.style.borderColor = '#1f7a38';
                                badge.style.color = '#1f7a38';
                            }
                            var qrBody = document.getElementById('payosQrBody');
                            var successView = document.getElementById('payosSuccessView');
                            if (qrBody) qrBody.classList.add('d-none');
                            if (successView) successView.classList.remove('d-none');

                            setTimeout(function () {
                                window.location.href = qrOrderId ? (ctx + '/bill?orderId=' + qrOrderId) : (ctx + '/my-orders');
                            }, 1500);
                        }
                    })
                    .catch(function () {});
            }, 3000);
        }
    }

    // ==================== 6. ĐƠN HÀNG CỦA TÔI (my-orders.jsp) ====================
    var myOrdersBody = document.getElementById('ordersBody');
    if (myOrdersBody) {
        var myOrdersPage = document.getElementById('myOrdersPage');
        var ordersCtx = myOrdersPage ? (myOrdersPage.getAttribute('data-ctx') || '') : '';
        var orderRows = Array.prototype.slice.call(myOrdersBody.querySelectorAll('.my-order-row'));
        var ORDER_PAGE_SIZE = 10;
        var currentOrderPage = 1;
        var pendingCancelId = null;

        window.openCancelModal = function (btn) {
            var tr = btn.closest('tr');
            if (!tr || tr.getAttribute('data-status') !== 'pending') return;
            pendingCancelId = tr.getAttribute('data-id');
            document.getElementById('cancelOrderCodeText').textContent = tr.getAttribute('data-code');
            new bootstrap.Modal(document.getElementById('cancelConfirmModal')).show();
        };

        var confirmCancelBtn = document.getElementById('confirmCancelBtn');
        if (confirmCancelBtn) {
            confirmCancelBtn.addEventListener('click', function () {
                if (pendingCancelId) {
                    document.getElementById('cancelOrderServerId').value = pendingCancelId;
                    document.getElementById('cancelOrderServerForm').submit();
                }
            });
        }

        window.trackOrder = function (btn) {
            var tr = btn.closest('tr');
            if (!tr) return;
            var id = tr.getAttribute('data-id');
            var status = tr.getAttribute('data-status');
            var paid = tr.getAttribute('data-paid') === 'true';

            document.getElementById('trackModalTitle').textContent = 'Tiến trình đơn ' + tr.getAttribute('data-code');
            document.getElementById('trackItems').textContent = tr.getAttribute('data-items') || '';
            document.getElementById('trackMethod').textContent = tr.getAttribute('data-method') || '';
            document.getElementById('trackDate').textContent = tr.getAttribute('data-date') || '';
            document.getElementById('trackTotal').textContent = Number(tr.getAttribute('data-total') || 0).toLocaleString('vi-VN') + '₫';

            var billBtn = document.getElementById('trackBillLink');
            if (status === 'completed' || paid) {
                billBtn.href = ordersCtx + '/bill?orderId=' + id;
                billBtn.classList.remove('d-none');
            } else {
                billBtn.classList.add('d-none');
            }

            var box = document.getElementById('trackStepperBox');
            if (status === 'cancelled') {
                box.innerHTML = '<div class="fw-bold text-center py-2" style="color: #a61b1b;">Đơn hàng này đã bị hủy.</div>';
            } else {
                var steps = [
                    { key: 'pending', label: '1. Chờ xác nhận' },
                    { key: 'confirmed', label: '2. Đã xác nhận' },
                    { key: 'shipping', label: '3. Đang giao' },
                    { key: 'completed', label: '4. Hoàn thành' }
                ];
                var activeIdx = steps.findIndex(function (s) { return s.key === status; });
                box.innerHTML = '<div class="stepper">' + steps.map(function (st, idx) {
                    var cls = idx < activeIdx ? 'done' : (idx === activeIdx ? 'active' : '');
                    var icon = idx < activeIdx ? '✓' : String(idx + 1);
                    return '<div class="step-node ' + cls + '">' +
                        '<div class="step-dot">' + icon + '</div>' +
                        '<div class="step-label">' + st.label + '</div>' +
                    '</div>';
                }).join('') + '</div>';
            }
            new bootstrap.Modal(document.getElementById('trackOrderModal')).show();
        };

        function renderOrderPage() {
            var total = orderRows.length;
            var totalPages = Math.ceil(total / ORDER_PAGE_SIZE) || 1;
            if (currentOrderPage > totalPages) currentOrderPage = totalPages;

            orderRows.forEach(function (r) { r.style.display = 'none'; });
            var start = (currentOrderPage - 1) * ORDER_PAGE_SIZE;
            orderRows.slice(start, start + ORDER_PAGE_SIZE).forEach(function (r) { r.style.display = ''; });

            var infoEl = document.getElementById('orderPageInfo');
            if (infoEl) infoEl.textContent = 'Trang ' + currentOrderPage + ' / ' + totalPages + ' (Tổng ' + total + ' đơn)';

            var pagEl = document.getElementById('orderPagination');
            if (pagEl) {
                pagEl.innerHTML = '';
                for (var p = 1; p <= totalPages; p++) {
                    (function (pageNum) {
                        var b = document.createElement('button');
                        b.type = 'button';
                        b.className = 'page-btn ' + (pageNum === currentOrderPage ? 'active' : '');
                        b.textContent = pageNum;
                        b.onclick = function () { currentOrderPage = pageNum; renderOrderPage(); };
                        pagEl.appendChild(b);
                    })(p);
                }
            }
        }
        renderOrderPage();
    }
})(window, document);
