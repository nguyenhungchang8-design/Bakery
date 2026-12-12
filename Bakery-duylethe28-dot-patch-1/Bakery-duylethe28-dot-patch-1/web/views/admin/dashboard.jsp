<%@ page contentType="text/html" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin Dashboard - Dolce Lemaire</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/bootstrap/bootstrap.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/common/base.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/admin/admin.css">
</head>
<body>
    <div class="container-fluid">
        <div class="row">
            <jsp:include page="/views/layout/admin-sidebar.jsp">
                <jsp:param name="activeMenu" value="dashboard" />
            </jsp:include>

            <main class="col-lg-10 p-4 p-lg-5">
                <div class="d-flex flex-wrap justify-content-between align-items-end pb-3 mb-4 border-bottom" style="border-color: var(--line) !important;">
                    <div>
                        <p class="font-mono text-uppercase mb-1" style="font-size: 0.76rem; color: var(--muted);">Quản trị hệ thống</p>
                        <h2 class="fw-bold mb-0" style="letter-spacing: -0.02em;">Tổng Quan Hệ Thống</h2>
                    </div>
                    <div class="font-mono small text-muted mt-2 mt-md-0">
                        Dữ liệu vận hành BakeryDB
                    </div>
                </div>

                <!-- 4 KPI TỔNG QUAN -->
                <div class="row g-3 mb-4">
                    <div class="col-6 col-md-3">
                        <div class="kpi-card">
                            <div class="font-mono small text-muted">Doanh thu đã thu</div>
                            <div class="fs-4 fw-bold mt-1" id="kpiTotalRevenue">
                                <c:choose>
                                    <c:when test="${not empty requestScope.totalRevenue}">
                                        <fmt:formatNumber value="${requestScope.totalRevenue}" type="number" maxFractionDigits="0" />₫
                                    </c:when>
                                    <c:otherwise>3.460.000₫</c:otherwise>
                                </c:choose>
                            </div>
                        </div>
                    </div>
                    <div class="col-6 col-md-3">
                        <div class="kpi-card">
                            <div class="font-mono small text-muted">Đơn chờ xác nhận</div>
                            <div class="fs-4 fw-bold mt-1">
                                <c:out value="${not empty requestScope.pendingCount ? requestScope.pendingCount : 2}" />
                            </div>
                        </div>
                    </div>
                    <div class="col-6 col-md-3">
                        <div class="kpi-card">
                            <div class="font-mono small text-muted">Tổng sản phẩm</div>
                            <div class="fs-4 fw-bold mt-1">
                                <c:out value="${not empty requestScope.totalProducts ? requestScope.totalProducts : 11}" />
                            </div>
                        </div>
                    </div>
                    <div class="col-6 col-md-3">
                        <div class="kpi-card">
                            <div class="font-mono small text-muted">Khách hàng</div>
                            <div class="fs-4 fw-bold mt-1">
                                <c:out value="${not empty requestScope.totalUsers ? requestScope.totalUsers : 12}" />
                            </div>
                        </div>
                    </div>
                </div>

                <!-- BIỂU ĐỒ CUNG THU NHẬP + TIẾN ĐỘ XỬ LÝ ĐƠN -->
                <div class="row g-4 mb-4">
                    <div class="col-lg-7">
                        <div class="panel-card">
                            <div class="d-flex flex-wrap justify-content-between align-items-center mb-2 gap-2">
                                <div>
                                    <h5 class="fw-bold mb-0" id="chartTitle">Biểu Đồ Thu Nhập 6 Tháng Gần Nhất</h5>
                                    <div class="font-mono small text-muted" id="chartSubtitle">Trục ngang: 6 tháng gần nhất · Trục dọc: Thu nhập (VNĐ)</div>
                                </div>
                                <div class="d-flex gap-1" id="periodSwitcher">
                                    <button type="button" class="period-btn" data-period="day">Hôm nay</button>
                                    <button type="button" class="period-btn" data-period="week">Tuần này</button>
                                    <button type="button" class="period-btn" data-period="month">Tháng này</button>
                                    <button type="button" class="period-btn active" data-period="sixMonths">6 tháng</button>
                                </div>
                            </div>

                            <div class="spline-wrap my-2">
                                <svg id="incomeSplineSvg" viewBox="0 0 560 250" width="100%" aria-label="Biểu đồ thu nhập 6 tháng gần nhất"></svg>
                            </div>

                            <div id="chartTooltip" class="chart-tooltip mb-3 text-center">
                                Rê chuột vào các điểm tháng trên biểu đồ để xem chi tiết thu nhập.
                            </div>

                            <div class="row g-2 pt-2 border-top font-mono small" style="border-color: var(--line) !important;">
                                <div class="col-4">
                                    <div class="text-muted"><span class="legend-dot" style="background: #1a1917;"></span>Tổng thu nhập</div>
                                    <div class="fw-bold mt-1" id="legendTotal">0₫</div>
                                </div>
                                <div class="col-4">
                                    <div class="text-muted"><span class="legend-dot" style="background: #1f542b;"></span>Thanh toán QR</div>
                                    <div class="fw-bold mt-1" id="legendQr">0₫</div>
                                </div>
                                <div class="col-4 text-end">
                                    <div class="text-muted"><span class="legend-dot" style="background: #9c7426;"></span>Tiền mặt</div>
                                    <div class="fw-bold mt-1" id="legendCash">0₫</div>
                                </div>
                            </div>
                        </div>
                    </div>

                    <div class="col-lg-5">
                        <div class="panel-card d-flex flex-column justify-content-between">
                            <div>
                                <div class="d-flex justify-content-between align-items-center mb-3">
                                    <h5 class="fw-bold mb-0">Trạng Thái Đơn Hàng</h5>
                                    <a href="${pageContext.request.contextPath}/views/admin/manage-orders.jsp" class="btn-outline-rect">Xử lý đơn</a>
                                </div>
                                <div class="font-mono small">
                                    <div class="d-flex justify-content-between align-items-center py-2 border-bottom" style="border-color: var(--line) !important;">
                                        <span>Chờ xác nhận</span>
                                        <span class="status-pill status-pending"><c:out value="${not empty requestScope.pendingCount ? requestScope.pendingCount : 2}" /> đơn</span>
                                    </div>
                                    <div class="d-flex justify-content-between align-items-center py-2 border-bottom" style="border-color: var(--line) !important;">
                                        <span>Đã xác nhận (Đang làm bánh)</span>
                                        <span class="status-pill status-confirmed"><c:out value="${not empty requestScope.confirmedCount ? requestScope.confirmedCount : 1}" /> đơn</span>
                                    </div>
                                    <div class="d-flex justify-content-between align-items-center py-2 border-bottom" style="border-color: var(--line) !important;">
                                        <span>Đang giao hàng</span>
                                        <span class="status-pill status-shipping"><c:out value="${not empty requestScope.shippingCount ? requestScope.shippingCount : 1}" /> đơn</span>
                                    </div>
                                    <div class="d-flex justify-content-between align-items-center py-2">
                                        <span>Hoàn thành (Đã lưu hóa đơn)</span>
                                        <span class="status-pill status-completed"><c:out value="${not empty requestScope.completedCount ? requestScope.completedCount : 6}" /> đơn</span>
                                    </div>
                                </div>
                            </div>
                            <div class="pt-3 mt-3 border-top font-mono small text-muted" style="border-color: var(--line) !important;">
                                Đơn hoàn thành sẽ tự động lưu chứng từ sang mục <a href="${pageContext.request.contextPath}/views/admin/manage-bills.jsp" class="text-dark fw-bold">Quản lý hóa đơn</a>.
                            </div>
                        </div>
                    </div>
                </div>

                <!-- ĐƠN HÀNG MỚI NHẤT -->
                <div class="d-flex justify-content-between align-items-center mb-3">
                    <h5 class="fw-bold mb-0">Đơn hàng mới nhất</h5>
                    <a href="${pageContext.request.contextPath}/views/admin/manage-orders.jsp" class="btn-outline-rect">Xem tất cả</a>
                </div>
                <div class="table-responsive border" style="border-color: var(--line) !important; background: var(--cream-card);">
                    <table class="table table-hover align-middle mb-0 font-mono small">
                        <thead style="border-bottom: 1px solid var(--ink);">
                            <tr>
                                <th>Mã đơn</th>
                                <th>Khách hàng</th>
                                <th>Thanh toán</th>
                                <th>Tổng tiền</th>
                                <th>Trạng thái</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:choose>
                                <c:when test="${not empty requestScope.recentOrders}">
                                    <c:forEach var="o" items="${requestScope.recentOrders}">
                                        <tr>
                                            <td class="fw-bold">#DL-${o.orderId}</td>
                                            <td>${o.customerName}</td>
                                            <td>${o.paymentMethod == 'payos' ? 'QR · Đã thanh toán' : 'Tiền mặt · Thu khi giao'}</td>
                                            <td><fmt:formatNumber value="${o.totalAmount}" type="number" maxFractionDigits="0" />₫</td>
                                            <td><span class="status-pill status-${o.status}">${o.status}</span></td>
                                        </tr>
                                    </c:forEach>
                                </c:when>
                                <c:otherwise>
                                    <tr>
                                        <td class="fw-bold">#DL-1025</td>
                                        <td>Bùi Đức Huy</td>
                                        <td><span class="status-pill status-completed">QR · Đã thanh toán</span></td>
                                        <td>410.000₫</td>
                                        <td><span class="status-pill status-pending">Chờ xác nhận</span></td>
                                    </tr>
                                    <tr>
                                        <td class="fw-bold">#DL-1024</td>
                                        <td>Nguyễn Minh Anh</td>
                                        <td><span class="status-pill status-pending">Tiền mặt · Thu khi giao</span></td>
                                        <td>680.000₫</td>
                                        <td><span class="status-pill status-pending">Chờ xác nhận</span></td>
                                    </tr>
                                    <tr>
                                        <td class="fw-bold">#DL-1023</td>
                                        <td>Trần Thảo Vy</td>
                                        <td><span class="status-pill status-completed">QR · Đã thanh toán</span></td>
                                        <td>920.000₫</td>
                                        <td><span class="status-pill status-confirmed">Đã xác nhận</span></td>
                                    </tr>
                                    <tr>
                                        <td class="fw-bold">#DL-1022</td>
                                        <td>Lê Hoàng Nam</td>
                                        <td><span class="status-pill status-pending">Tiền mặt · Thu khi giao</span></td>
                                        <td>540.000₫</td>
                                        <td><span class="status-pill status-shipping">Đang giao</span></td>
                                    </tr>
                                </c:otherwise>
                            </c:choose>
                        </tbody>
                    </table>
                </div>
            </main>
        </div>
    </div>

    <script src="${pageContext.request.contextPath}/assets/bootstrap/bootstrap.bundle.min.js"></script>
    <script src="${pageContext.request.contextPath}/assets/js/common/utils.js"></script>
    <script>
        (function () {
            var PERIOD_CONFIG = {
                day: {
                    title: 'Biểu Đồ Thu Nhập Hôm Nay',
                    subtitle: 'Trục ngang: Khung giờ trong ngày · Trục dọc: Thu nhập (VNĐ)',
                    unitStep: 200000,
                    prefix: 'Khung ',
                    points: [
                        { label: '08:00', qr: 120000, cash: 65000 },
                        { label: '10:00', qr: 240000, cash: 180000 },
                        { label: '12:00', qr: 195000, cash: 110000 },
                        { label: '14:00', qr: 310000, cash: 220000 },
                        { label: '16:00', qr: 410000, cash: 290000 },
                        { label: '18:00', qr: 280000, cash: 165000 }
                    ]
                },
                week: {
                    title: 'Biểu Đồ Thu Nhập Tuần Này',
                    subtitle: 'Trục ngang: Thứ 2 → Chủ nhật · Trục dọc: Thu nhập (VNĐ)',
                    unitStep: 500000,
                    prefix: '',
                    points: [
                        { label: 'Thứ 2', qr: 420000, cash: 260000 },
                        { label: 'Thứ 3', qr: 380000, cash: 310000 },
                        { label: 'Thứ 4', qr: 540000, cash: 290000 },
                        { label: 'Thứ 5', qr: 490000, cash: 340000 },
                        { label: 'Thứ 6', qr: 680000, cash: 420000 },
                        { label: 'Thứ 7', qr: 920000, cash: 580000 },
                        { label: 'CN', qr: 850000, cash: 510000 }
                    ]
                },
                month: {
                    title: 'Biểu Đồ Thu Nhập Tháng Này',
                    subtitle: 'Trục ngang: 4 tuần trong tháng · Trục dọc: Thu nhập (VNĐ)',
                    unitStep: 1000000,
                    prefix: '',
                    points: [
                        { label: 'Tuần 1', qr: 1850000, cash: 1220000 },
                        { label: 'Tuần 2', qr: 2340000, cash: 1480000 },
                        { label: 'Tuần 3', qr: 2120000, cash: 1310000 },
                        { label: 'Tuần 4', qr: 2340000, cash: 1410000 }
                    ]
                },
                sixMonths: {
                    title: 'Biểu Đồ Thu Nhập 6 Tháng Gần Nhất',
                    subtitle: 'Trục ngang: 6 tháng gần nhất · Trục dọc: Thu nhập (VNĐ)',
                    unitStep: 4000000,
                    prefix: 'Tháng ',
                    points: [
                        { label: '07/2026', qr: 4800000, cash: 3600000 },
                        { label: '08/2026', qr: 6200000, cash: 4100000 },
                        { label: '09/2026', qr: 5400000, cash: 3900000 },
                        { label: '10/2026', qr: 7600000, cash: 4800000 },
                        { label: '11/2026', qr: 7100000, cash: 4550000 },
                        { label: '12/2026', qr: 8650000, cash: 5420000 }
                    ]
                }
            };

            var svg = document.getElementById('incomeSplineSvg');
            var tooltipEl = document.getElementById('chartTooltip');
            var titleEl = document.getElementById('chartTitle');
            var subtitleEl = document.getElementById('chartSubtitle');
            var legendQr = document.getElementById('legendQr');
            var legendCash = document.getElementById('legendCash');
            var legendTotal = document.getElementById('legendTotal');
            var kpiTotal = document.getElementById('kpiTotalRevenue');
            var periodBtns = document.querySelectorAll('.period-btn');
            var NS = 'http://www.w3.org/2000/svg';

            function formatVnd(num) {
                return Math.round(num).toLocaleString('vi-VN') + '₫';
            }

            function formatShortAxis(num) {
                if (num === 0) return '0';
                if (num >= 1000000) {
                    return (num / 1000000).toFixed(num % 1000000 === 0 ? 0 : 1) + 'tr';
                }
                return Math.round(num / 1000) + 'k';
            }

            function buildSmoothPath(points) {
                if (!points.length) return '';
                if (points.length === 1) return 'M ' + points[0].x + ' ' + points[0].y;
                var d = 'M ' + points[0].x.toFixed(1) + ' ' + points[0].y.toFixed(1);
                for (var i = 0; i < points.length - 1; i++) {
                    var p0 = points[i === 0 ? i : i - 1];
                    var p1 = points[i];
                    var p2 = points[i + 1];
                    var p3 = points[i + 2 < points.length ? i + 2 : i + 1];
                    var cp1x = p1.x + (p2.x - p0.x) / 6;
                    var cp1y = p1.y + (p2.y - p0.y) / 6;
                    var cp2x = p2.x - (p3.x - p1.x) / 6;
                    var cp2y = p2.y - (p3.y - p1.y) / 6;
                    d += ' C ' + cp1x.toFixed(1) + ' ' + cp1y.toFixed(1) + ', ' +
                         cp2x.toFixed(1) + ' ' + cp2y.toFixed(1) + ', ' +
                         p2.x.toFixed(1) + ' ' + p2.y.toFixed(1);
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
                if (titleEl) titleEl.textContent = cfg.title;
                if (subtitleEl) subtitleEl.textContent = cfg.subtitle;

                var W = 560, H = 250;
                var padL = 52, padR = 22, padT = 18, padB = 34;
                var plotW = W - padL - padR;
                var plotH = H - padT - padB;

                var totals = dataPoints.map(function (m) { return m.qr + m.cash; });
                var rawMax = Math.max.apply(null, totals);
                var unit = cfg.unitStep || 1000000;
                var yMax = Math.ceil(rawMax / unit) * unit;
                if (yMax < unit) yMax = unit;

                // Gradient cho vùng dưới đường tổng thu nhập
                var defs = addEl('defs', {});
                var grad = addEl('linearGradient', { id: 'totalAreaGrad', x1: '0', y1: '0', x2: '0', y2: '1' });
                grad.appendChild(addEl('stop', { offset: '0%', 'stop-color': '#1a1917', 'stop-opacity': '0.18' }));
                grad.appendChild(addEl('stop', { offset: '100%', 'stop-color': '#1a1917', 'stop-opacity': '0.01' }));
                defs.appendChild(grad);
                svg.appendChild(defs);

                // Lưới ngang + nhãn trục tung (thu nhập)
                var steps = 4;
                for (var s = 0; s <= steps; s++) {
                    var val = (yMax / steps) * s;
                    var y = padT + plotH - (val / yMax) * plotH;
                    svg.appendChild(addEl('line', {
                        x1: padL, y1: y.toFixed(1), x2: W - padR, y2: y.toFixed(1),
                        stroke: s === 0 ? '#1a1917' : '#d5ccbe',
                        'stroke-width': s === 0 ? '1.2' : '1',
                        'stroke-dasharray': s === 0 ? '' : '3 3'
                    }));
                    svg.appendChild(addEl('text', {
                        x: padL - 8, y: (y + 3.5).toFixed(1),
                        'text-anchor': 'end', 'font-size': '10.5',
                        'font-family': 'ui-monospace, Menlo, Consolas, monospace',
                        fill: '#6e675f'
                    }, formatShortAxis(val)));
                }

                // Trục tung
                svg.appendChild(addEl('line', {
                    x1: padL, y1: padT, x2: padL, y2: padT + plotH,
                    stroke: '#1a1917', 'stroke-width': '1.2'
                }));

                var ptsTotal = [], ptsQr = [], ptsCash = [];
                dataPoints.forEach(function (m, idx) {
                    var x = padL + (idx * plotW) / (dataPoints.length - 1);
                    var tot = m.qr + m.cash;
                    ptsTotal.push({ x: x, y: padT + plotH - (tot / yMax) * plotH, data: m, tot: tot });
                    ptsQr.push({ x: x, y: padT + plotH - (m.qr / yMax) * plotH });
                    ptsCash.push({ x: x, y: padT + plotH - (m.cash / yMax) * plotH });

                    // Nhãn trục hoành
                    svg.appendChild(addEl('text', {
                        x: x.toFixed(1), y: padT + plotH + 18,
                        'text-anchor': 'middle', 'font-size': '10.5',
                        'font-family': 'ui-monospace, Menlo, Consolas, monospace',
                        fill: '#1a1917'
                    }, m.label));
                });

                var totalCurve = buildSmoothPath(ptsTotal);
                var areaPath = totalCurve +
                    ' L ' + ptsTotal[ptsTotal.length - 1].x.toFixed(1) + ' ' + (padT + plotH) +
                    ' L ' + ptsTotal[0].x.toFixed(1) + ' ' + (padT + plotH) + ' Z';

                svg.appendChild(addEl('path', { d: areaPath, fill: 'url(#totalAreaGrad)' }));
                svg.appendChild(addEl('path', { d: buildSmoothPath(ptsQr), fill: 'none', stroke: '#1f542b', 'stroke-width': '2', 'stroke-dasharray': '5 3' }));
                svg.appendChild(addEl('path', { d: buildSmoothPath(ptsCash), fill: 'none', stroke: '#9c7426', 'stroke-width': '2', 'stroke-dasharray': '5 3' }));
                svg.appendChild(addEl('path', { d: totalCurve, fill: 'none', stroke: '#1a1917', 'stroke-width': '2.6' }));

                // Điểm tương tác theo từng mốc thời gian
                ptsTotal.forEach(function (pt) {
                    var dot = addEl('circle', {
                        cx: pt.x.toFixed(1), cy: pt.y.toFixed(1), r: '4.5',
                        fill: '#f4efe6', stroke: '#1a1917', 'stroke-width': '2.2',
                        class: 'spline-dot'
                    });
                    dot.addEventListener('mouseenter', function () {
                        tooltipEl.textContent = cfg.prefix + pt.data.label + ' · Tổng: ' + formatVnd(pt.tot) +
                            ' (QR: ' + formatVnd(pt.data.qr) + ' | Tiền mặt: ' + formatVnd(pt.data.cash) + ')';
                    });
                    dot.addEventListener('mouseleave', function () {
                        tooltipEl.textContent = 'Rê chuột vào các điểm trên biểu đồ để xem chi tiết thu nhập.';
                    });
                    svg.appendChild(dot);
                });

                var sumQr = 0, sumCash = 0;
                dataPoints.forEach(function (m) { sumQr += m.qr; sumCash += m.cash; });
                var sumAll = sumQr + sumCash;

                legendQr.textContent = formatVnd(sumQr);
                legendCash.textContent = formatVnd(sumCash);
                legendTotal.textContent = formatVnd(sumAll);
                if (kpiTotal) {
                    kpiTotal.textContent = formatVnd(sumAll);
                }
            }

            periodBtns.forEach(function (btn) {
                btn.addEventListener('click', function () {
                    periodBtns.forEach(function (b) { b.classList.remove('active'); });
                    btn.classList.add('active');
                    renderSpline(btn.getAttribute('data-period'));
                });
            });

            renderSpline('sixMonths');
        })();
    </script>
</body>
</html>
