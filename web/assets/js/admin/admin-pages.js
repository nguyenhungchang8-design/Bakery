(function (window, document) {
    'use strict';

    function byId(id) { return document.getElementById(id); }

    // ==================== 1. DASHBOARD BIỂU ĐỒ THU NHẬP (dashboard.jsp) ====================
    var svg = byId('incomeSplineSvg');
    if (svg) {
        var SERVER_DATA = {};
        try { SERVER_DATA = JSON.parse(svg.getAttribute('data-chart') || '{}'); } catch (e) {}

        var PERIOD_CONFIG = {
            day: { title: 'Biểu Đồ Thu Nhập Hôm Nay', subtitle: 'Trục ngang: Khung giờ trong ngày · Trục dọc: Thu nhập (VNĐ)', unitStep: 200000, prefix: 'Khung ', points: SERVER_DATA.day || [] },
            week: { title: 'Biểu Đồ Thu Nhập Tuần Này', subtitle: 'Trục ngang: Thứ 2 → Chủ nhật · Trục dọc: Thu nhập (VNĐ)', unitStep: 500000, prefix: '', points: SERVER_DATA.week || [] },
            month: { title: 'Biểu Đồ Thu Nhập Tháng Này', subtitle: 'Trục ngang: 4 tuần trong tháng · Trục dọc: Thu nhập (VNĐ)', unitStep: 1000000, prefix: '', points: SERVER_DATA.month || [] },
            sixMonths: { title: 'Biểu Đồ Thu Nhập 6 Tháng Gần Nhất', subtitle: 'Trục ngang: 6 tháng gần nhất · Trục dọc: Thu nhập (VNĐ)', unitStep: 4000000, prefix: 'Tháng ', points: SERVER_DATA.sixMonths || [] }
        };

        var tooltipEl = byId('chartTooltip');
        var titleEl = byId('chartTitle');
        var subtitleEl = byId('chartSubtitle');
        var legendQr = byId('legendQr');
        var legendCash = byId('legendCash');
        var legendTotal = byId('legendTotal');
        var periodBtns = document.querySelectorAll('.period-btn');
        var NS = 'http://www.w3.org/2000/svg';

        function formatVnd(num) { return Math.round(num).toLocaleString('vi-VN') + '₫'; }
        function formatShortAxis(num) {
            if (num === 0) return '0';
            if (num >= 1000000) return (num / 1000000).toFixed(num % 1000000 === 0 ? 0 : 1) + 'tr';
            return Math.round(num / 1000) + 'k';
        }
        function buildSmoothPath(points, yTop, yBottom) {
            if (!points.length) return '';
            if (points.length === 1) return 'M ' + points[0].x + ' ' + points[0].y;
            var d = 'M ' + points[0].x.toFixed(1) + ' ' + points[0].y.toFixed(1);
            for (var i = 0; i < points.length - 1; i++) {
                var p0 = points[i === 0 ? i : i - 1];
                var p1 = points[i];
                var p2 = points[i + 1];
                var p3 = points[i + 2 < points.length ? i + 2 : i + 1];
                var cp1x = p1.x + (p2.x - p0.x) / 6;
                var cp1y = Math.min(yBottom, Math.max(yTop, p1.y + (p2.y - p0.y) / 6));
                var cp2x = p2.x - (p3.x - p1.x) / 6;
                var cp2y = Math.min(yBottom, Math.max(yTop, p2.y - (p3.y - p1.y) / 6));
                d += ' C ' + cp1x.toFixed(1) + ' ' + cp1y.toFixed(1) + ', ' + cp2x.toFixed(1) + ' ' + cp2y.toFixed(1) + ', ' + p2.x.toFixed(1) + ' ' + p2.y.toFixed(1);
            }
            return d;
        }
        function addEl(tag, attrs, text) {
            var el = document.createElementNS(NS, tag);
            Object.keys(attrs).forEach(function (k) { el.setAttribute(k, attrs[k]); });
            if (text !== undefined) el.textContent = text;
            return el;
        }
        function renderSpline(periodKey) {
            while (svg.firstChild) svg.removeChild(svg.firstChild);
            var cfg = PERIOD_CONFIG[periodKey] || PERIOD_CONFIG.sixMonths;
            var dataPoints = cfg.points;
            if (!dataPoints.length) return;
            if (titleEl) titleEl.textContent = cfg.title;
            if (subtitleEl) subtitleEl.textContent = cfg.subtitle;

            var W = 560, H = 250, padL = 52, padR = 22, padT = 18, padB = 34;
            var plotW = W - padL - padR, plotH = H - padT - padB;
            var totals = dataPoints.map(function (m) { return m.qr + m.cash; });
            var rawMax = Math.max.apply(null, totals);
            var unit = cfg.unitStep || 1000000;
            var yMax = Math.max(unit, Math.ceil(rawMax / unit) * unit);

            var defs = addEl('defs', {});
            var grad = addEl('linearGradient', { id: 'totalAreaGrad', x1: '0', y1: '0', x2: '0', y2: '1' });
            grad.appendChild(addEl('stop', { offset: '0%', 'stop-color': '#1a1917', 'stop-opacity': '0.18' }));
            grad.appendChild(addEl('stop', { offset: '100%', 'stop-color': '#1a1917', 'stop-opacity': '0.01' }));
            defs.appendChild(grad);
            svg.appendChild(defs);

            for (var s = 0; s <= 4; s++) {
                var val = (yMax / 4) * s;
                var y = padT + plotH - (val / yMax) * plotH;
                svg.appendChild(addEl('line', {
                    x1: padL, y1: y.toFixed(1), x2: W - padR, y2: y.toFixed(1),
                    stroke: s === 0 ? '#1a1917' : '#d5ccbe', 'stroke-width': s === 0 ? '1.2' : '1', 'stroke-dasharray': s === 0 ? '' : '3 3'
                }));
                svg.appendChild(addEl('text', {
                    x: padL - 8, y: (y + 3.5).toFixed(1), 'text-anchor': 'end', 'font-size': '10.5',
                    'font-family': 'ui-monospace, Menlo, Consolas, monospace', fill: '#6e675f'
                }, formatShortAxis(val)));
            }
            svg.appendChild(addEl('line', { x1: padL, y1: padT, x2: padL, y2: padT + plotH, stroke: '#1a1917', 'stroke-width': '1.2' }));

            var ptsTotal = [], ptsQr = [], ptsCash = [];
            dataPoints.forEach(function (m, idx) {
                var x = padL + (dataPoints.length > 1 ? (idx * plotW) / (dataPoints.length - 1) : plotW / 2);
                var tot = m.qr + m.cash;
                ptsTotal.push({ x: x, y: padT + plotH - (tot / yMax) * plotH, data: m, tot: tot });
                ptsQr.push({ x: x, y: padT + plotH - (m.qr / yMax) * plotH });
                ptsCash.push({ x: x, y: padT + plotH - (m.cash / yMax) * plotH });
                svg.appendChild(addEl('text', {
                    x: x.toFixed(1), y: padT + plotH + 18, 'text-anchor': 'middle', 'font-size': '10.5',
                    'font-family': 'ui-monospace, Menlo, Consolas, monospace', fill: '#1a1917'
                }, m.label));
            });

            var totalCurve = buildSmoothPath(ptsTotal, padT, padT + plotH);
            var areaPath = totalCurve + ' L ' + ptsTotal[ptsTotal.length - 1].x.toFixed(1) + ' ' + (padT + plotH) + ' L ' + ptsTotal[0].x.toFixed(1) + ' ' + (padT + plotH) + ' Z';
            svg.appendChild(addEl('path', { d: areaPath, fill: 'url(#totalAreaGrad)' }));
            svg.appendChild(addEl('path', { d: buildSmoothPath(ptsQr, padT, padT + plotH), fill: 'none', stroke: '#1f542b', 'stroke-width': '2', 'stroke-dasharray': '5 3' }));
            svg.appendChild(addEl('path', { d: buildSmoothPath(ptsCash, padT, padT + plotH), fill: 'none', stroke: '#9c7426', 'stroke-width': '2', 'stroke-dasharray': '5 3' }));
            svg.appendChild(addEl('path', { d: totalCurve, fill: 'none', stroke: '#1a1917', 'stroke-width': '2.6' }));

            ptsTotal.forEach(function (pt) {
                var dot = addEl('circle', { cx: pt.x.toFixed(1), cy: pt.y.toFixed(1), r: '4.5', fill: '#f4efe6', stroke: '#1a1917', 'stroke-width': '2.2', class: 'spline-dot' });
                dot.addEventListener('mouseenter', function () {
                    tooltipEl.textContent = cfg.prefix + pt.data.label + ' · Tổng: ' + formatVnd(pt.tot) + ' (QR: ' + formatVnd(pt.data.qr) + ' | Tiền mặt: ' + formatVnd(pt.data.cash) + ')';
                });
                dot.addEventListener('mouseleave', function () {
                    tooltipEl.textContent = 'Rê chuột vào các điểm trên biểu đồ để xem chi tiết thu nhập.';
                });
                svg.appendChild(dot);
            });

            var sumQr = 0, sumCash = 0;
            dataPoints.forEach(function (m) { sumQr += m.qr; sumCash += m.cash; });
            legendQr.textContent = formatVnd(sumQr);
            legendCash.textContent = formatVnd(sumCash);
            legendTotal.textContent = formatVnd(sumQr + sumCash);
        }

        periodBtns.forEach(function (btn) {
            btn.addEventListener('click', function () {
                periodBtns.forEach(function (b) { b.classList.remove('active'); });
                btn.classList.add('active');
                renderSpline(btn.getAttribute('data-period'));
            });
        });
        renderSpline('sixMonths');
    }

    // ==================== 2. SẢN PHẨM & DANH MỤC (manage-products.jsp) ====================
    if (byId('panelProducts')) {
        window.switchPanel = function (panel) {
            var isProd = panel === 'products';
            byId('panelProducts').classList.toggle('d-none', !isProd);
            byId('panelCategories').classList.toggle('d-none', isProd);
            byId('tabBtnProducts').classList.toggle('active', isProd);
            byId('tabBtnCategories').classList.toggle('active', !isProd);
        };
        function showNotice(msg) {
            byId('noticeModalBody').textContent = msg;
            new bootstrap.Modal(byId('noticeModal')).show();
        }
        function openModal(id) {
            bootstrap.Modal.getOrCreateInstance(byId(id)).show();
        }
        var prodPager = window.BakeryAdmin.initTablePagination({
            rowSelector: '.prod-row', pageSize: 10, noun: 'sản phẩm',
            emptyMsgId: 'prodEmpty', infoId: 'prodPageInfo', controlsId: 'prodPagination',
            filterFn: function (row) {
                var q = byId('prodSearch').value.trim().toLowerCase();
                var cat = byId('prodCatFilter').value;
                var stockF = byId('prodStockFilter').value;
                var stock = Number(row.getAttribute('data-stock'));
                return row.getAttribute('data-name').toLowerCase().indexOf(q) !== -1 &&
                       (cat === 'all' || row.getAttribute('data-cat') === cat) &&
                       (stockF === 'all' || (stockF === 'low' && stock > 0 && stock <= 14) || (stockF === 'out' && stock <= 0));
            }
        });
        byId('prodSearch').addEventListener('input', prodPager.resetAndRender);
        byId('prodCatFilter').addEventListener('change', prodPager.resetAndRender);
        byId('prodStockFilter').addEventListener('change', prodPager.resetAndRender);
        prodPager.render();

        var catPager = window.BakeryAdmin.initTablePagination({
            rowSelector: '.cat-row', pageSize: 10, noun: 'danh mục',
            emptyMsgId: 'catEmpty', infoId: 'catPageInfo', controlsId: 'catPagination',
            filterFn: function (row) {
                return row.getAttribute('data-search').toLowerCase().indexOf(byId('catSearch').value.trim().toLowerCase()) !== -1;
            }
        });
        byId('catSearch').addEventListener('input', catPager.resetAndRender);
        catPager.render();

        document.querySelectorAll('.js-restock').forEach(function (btn) {
            btn.addEventListener('click', function () {
                byId('restockProdId').value = btn.dataset.id;
                byId('restockProdName').textContent = btn.dataset.name;
                byId('restockCurrentStock').textContent = btn.dataset.stock;
                byId('restockQtyInput').value = '10';
                openModal('restockModal');
            });
        });
        document.querySelectorAll('.js-edit-prod').forEach(function (btn) {
            btn.addEventListener('click', function () {
                byId('editProdId').value = btn.dataset.id;
                byId('editProdName').value = btn.dataset.name;
                byId('editProdCat').value = btn.dataset.cat;
                byId('editProdPrice').value = btn.dataset.price;
                byId('editProdStock').value = btn.dataset.stock;
                byId('editProdOpts').value = btn.dataset.options;
                byId('editProdDesc').value = btn.dataset.desc;
                openModal('editProdModal');
            });
        });
        document.querySelectorAll('.js-edit-cat').forEach(function (btn) {
            btn.addEventListener('click', function () {
                byId('editCatId').value = btn.dataset.id;
                byId('editCatName').value = btn.dataset.name;
                openModal('editCatModal');
            });
        });
        document.querySelectorAll('.js-delete-cat').forEach(function (btn) {
            btn.addEventListener('click', function () {
                if (Number(btn.dataset.count) > 0) {
                    showNotice('Không thể xóa danh mục đang có ' + btn.dataset.count + ' sản phẩm.');
                    return;
                }
                byId('deleteCatId').value = btn.dataset.id;
                byId('deleteCatName').textContent = '"' + btn.dataset.name + '"';
                openModal('confirmDeleteCatModal');
            });
        });
    }

    // ==================== 3. ĐƠN HÀNG (manage-orders.jsp) ====================
    var ordersTableBody = byId('ordersTableBody');
    if (ordersTableBody) {
        var ordersMain = byId('adminOrdersPage');
        var CTX = ordersMain ? (ordersMain.getAttribute('data-ctx') || '') : '';
        var PAGE_SIZE = 10, currentTab = 'pending', currentPage = 1;
        var searchInput = byId('orderSearch');
        var tabButtons = Array.prototype.slice.call(document.querySelectorAll('#orderStatusTabs .status-tab-btn'));
        var allRows = Array.prototype.slice.call(document.querySelectorAll('.order-row'));
        var emptyMsg = byId('emptyOrdersMsg'), infoEl = byId('ordersPaginationInfo'), controlsEl = byId('ordersPaginationControls');

        function updateTabCounts() {
            var counts = { pending: 0, confirmed: 0, shipping: 0, completed: 0, cancelled: 0 };
            allRows.forEach(function (row) {
                var st = row.getAttribute('data-status') || '';
                if (counts.hasOwnProperty(st)) counts[st]++;
            });
            Object.keys(counts).forEach(function (st) {
                var el = document.querySelector('[data-count-for="' + st + '"]');
                if (el) el.textContent = counts[st];
            });
        }
        function renderOrders() {
            var q = (searchInput.value || '').trim().toLowerCase();
            var filtered = allRows.filter(function (row) {
                return (row.getAttribute('data-status') || '') === currentTab &&
                       (!q || (row.getAttribute('data-search') || '').toLowerCase().indexOf(q) !== -1);
            });
            var total = filtered.length, totalPages = Math.max(1, Math.ceil(total / PAGE_SIZE));
            if (currentPage > totalPages) currentPage = totalPages;
            allRows.forEach(function (r) { r.style.display = 'none'; });
            if (total === 0) {
                emptyMsg.classList.remove('d-none');
                infoEl.textContent = 'Hiển thị 0 đơn hàng';
                controlsEl.innerHTML = '';
                return;
            }
            emptyMsg.classList.add('d-none');
            var start = (currentPage - 1) * PAGE_SIZE, end = Math.min(start + PAGE_SIZE, total);
            for (var i = start; i < end; i++) filtered[i].style.display = '';
            infoEl.textContent = 'Hiển thị ' + (start + 1) + '-' + end + ' / ' + total + ' đơn hàng';
            window.BakeryUtils.renderPaginationControls(controlsEl, currentPage, totalPages, function (nextPage) {
                currentPage = nextPage; renderOrders();
            });
        }
        tabButtons.forEach(function (btn) {
            btn.addEventListener('click', function () {
                tabButtons.forEach(function (b) { b.classList.remove('active'); });
                btn.classList.add('active');
                currentTab = btn.getAttribute('data-tab');
                currentPage = 1;
                renderOrders();
            });
        });
        searchInput.addEventListener('input', function () { currentPage = 1; renderOrders(); });
        updateTabCounts();
        renderOrders();

        var prodSel = byId('isProductSelect'), optSel = byId('isOptionSelect');
        function syncPosOptions() {
            if (!prodSel || !optSel || prodSel.selectedIndex < 0) return;
            var raw = prodSel.options[prodSel.selectedIndex].getAttribute('data-options') || '';
            var opts = raw.split(',').map(function (s) { return s.trim(); }).filter(Boolean);
            optSel.innerHTML = opts.length === 0 ? '<option value="">Mặc định</option>' : opts.map(function (o) {
                return '<option value="' + o + '">' + o + '</option>';
            }).join('');
        }
        if (prodSel) { prodSel.addEventListener('change', syncPosOptions); syncPosOptions(); }

        document.querySelectorAll('.view-order-detail').forEach(function (btn) {
            btn.addEventListener('click', function () {
                var row = btn.closest('tr'), oid = btn.getAttribute('data-order-id');
                byId('orderDetailTitle').textContent = 'Chi tiết đơn ' + row.cells[0].textContent.trim();
                byId('orderDetailMeta').innerHTML =
                    '<div><strong>Khách hàng:</strong> ' + row.cells[1].innerText.replace(/\n/g, ' — ') + '</div>' +
                    '<div><strong>Địa chỉ:</strong> ' + row.cells[2].textContent.trim() + '</div>' +
                    '<div><strong>Thanh toán:</strong> ' + row.cells[5].textContent.trim() + '</div>';
                var itemsBody = byId('orderDetailItems');
                itemsBody.innerHTML = '<tr><td colspan="6" class="text-center text-muted py-3">Đang tải từ cơ sở dữ liệu...</td></tr>';
                new bootstrap.Modal(byId('orderDetailModal')).show();
                fetch(CTX + '/admin/orders?action=items&orderId=' + encodeURIComponent(oid))
                    .then(function (r) { return r.json(); })
                    .then(function (items) {
                        if (!items || !items.length) {
                            itemsBody.innerHTML = '<tr><td colspan="6" class="text-center text-muted py-3">Đơn hàng không có dữ liệu món.</td></tr>';
                            return;
                        }
                        itemsBody.innerHTML = items.map(function (it) {
                            return '<tr><td class="fw-semibold">' + (it.productName || '') + '</td><td class="text-muted">' + (it.sku || '—') +
                                '</td><td class="text-muted">' + (it.selectedOption || '—') + '</td><td class="text-center">' + it.quantity +
                                '</td><td class="text-end">' + Number(it.unitPrice).toLocaleString('vi-VN') + 'đ</td><td class="text-end fw-semibold">' +
                                Number(it.lineTotal).toLocaleString('vi-VN') + 'đ</td></tr>';
                        }).join('');
                    })
                    .catch(function () {
                        itemsBody.innerHTML = '<tr><td colspan="6" class="text-center text-danger py-3">Không tải được chi tiết đơn hàng.</td></tr>';
                    });
            });
        });
    }

    // ==================== 4. HÓA ĐƠN (manage-bills.jsp) ====================
    if (byId('billSearch')) {
        var billSearch = byId('billSearch'), methodFilter = byId('methodFilter');
        var billPager = window.BakeryAdmin.initTablePagination({
            pageSize: 10, rowSelector: '.bill-row', emptyMsgId: 'emptyBillsMsg',
            infoId: 'billsPaginationInfo', controlsId: 'billsPaginationControls', noun: 'hóa đơn',
            filterFn: function (row) {
                var q = (billSearch.value || '').trim().toLowerCase(), mt = methodFilter.value;
                return (!q || (row.getAttribute('data-search') || '').toLowerCase().indexOf(q) !== -1) &&
                       (mt === 'all' || (row.getAttribute('data-method') || '') === mt);
            }
        });
        billSearch.addEventListener('input', billPager.resetAndRender);
        methodFilter.addEventListener('change', billPager.resetAndRender);
        billPager.render();
    }

    // ==================== 5. ĐÁNH GIÁ (manage-reviews.jsp) ====================
    if (byId('reviewSearch')) {
        var revSearch = byId('reviewSearch'), ratingFilter = byId('ratingFilter'), visFilter = byId('visibilityFilter');
        var revPager = window.BakeryAdmin.initTablePagination({
            pageSize: 10, rowSelector: '.review-row', emptyMsgId: 'emptyReviewsMsg',
            infoId: 'reviewsPaginationInfo', controlsId: 'reviewsPaginationControls', noun: 'đánh giá',
            filterFn: function (row) {
                var q = (revSearch.value || '').trim().toLowerCase(), rt = ratingFilter.value, vs = visFilter.value;
                return (!q || (row.getAttribute('data-search') || '').toLowerCase().indexOf(q) !== -1) &&
                       (rt === 'all' || (row.getAttribute('data-rating') || '') === rt) &&
                       (vs === 'all' || (row.getAttribute('data-visible') || '') === vs);
            }
        });
        revSearch.addEventListener('input', revPager.resetAndRender);
        ratingFilter.addEventListener('change', revPager.resetAndRender);
        visFilter.addEventListener('change', revPager.resetAndRender);
        revPager.render();
    }

    // ==================== 6. KHÁCH HÀNG (manage-users.jsp) ====================
    if (byId('userSearch')) {
        var userSearch = byId('userSearch'), roleFilter = byId('roleFilter');
        var userPager = window.BakeryAdmin.initTablePagination({
            pageSize: 10, rowSelector: '.user-row', emptyMsgId: 'emptyUsersMsg',
            infoId: 'usersPaginationInfo', controlsId: 'usersPaginationControls', noun: 'tài khoản',
            filterFn: function (row) {
                var q = (userSearch.value || '').trim().toLowerCase(), rl = roleFilter.value;
                return (!q || (row.getAttribute('data-search') || '').toLowerCase().indexOf(q) !== -1) &&
                       (rl === 'all' || (row.getAttribute('data-role') || '') === rl);
            }
        });
        userSearch.addEventListener('input', userPager.resetAndRender);
        roleFilter.addEventListener('change', userPager.resetAndRender);
        userPager.render();
    }
})(window, document);
