<%@ page contentType="text/html" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%-- Trang này lấy dữ liệu từ AdminDashboardServlet (/admin/dashboard). Mở trực tiếp file JSP thì chuyển sang servlet. --%>
<c:if test="${empty requestScope.dashboardLoaded}">
    <c:redirect url="/admin/dashboard" />
</c:if>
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
                        Dữ liệu vận hành hệ thống · Thu nhập tính theo thanh toán đã thu
                    </div>
                </div>

                <!-- 4 KPI TỔNG QUAN -->
                <div class="row g-3 mb-4">
                    <div class="col-6 col-md-3">
                        <div class="kpi-card">
                            <div class="font-mono small text-muted">Doanh thu đã thu</div>
                            <div class="fs-4 fw-bold mt-1" id="kpiTotalRevenue">
                                <fmt:formatNumber value="${requestScope.totalRevenue}" type="number" maxFractionDigits="0" />₫
                            </div>
                        </div>
                    </div>
                    <div class="col-6 col-md-3">
                        <div class="kpi-card">
                            <div class="font-mono small text-muted">Đơn chờ xác nhận</div>
                            <div class="fs-4 fw-bold mt-1">
                                <c:out value="${requestScope.pendingCount}" />
                            </div>
                        </div>
                    </div>
                    <div class="col-6 col-md-3">
                        <div class="kpi-card">
                            <div class="font-mono small text-muted">Tổng sản phẩm</div>
                            <div class="fs-4 fw-bold mt-1">
                                <c:out value="${requestScope.totalProducts}" />
                            </div>
                        </div>
                    </div>
                    <div class="col-6 col-md-3">
                        <div class="kpi-card">
                            <div class="font-mono small text-muted">Khách hàng</div>
                            <div class="fs-4 fw-bold mt-1">
                                <c:out value="${requestScope.totalUsers}" />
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
                                <svg id="incomeSplineSvg" data-chart='${requestScope.chartJson}' viewBox="0 0 560 250" width="100%" aria-label="Biểu đồ thu nhập 6 tháng gần nhất"></svg>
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
                                        <span class="status-pill status-pending"><c:out value="${requestScope.pendingCount}" /> đơn</span>
                                    </div>
                                    <div class="d-flex justify-content-between align-items-center py-2 border-bottom" style="border-color: var(--line) !important;">
                                        <span>Đã xác nhận (Đang làm bánh)</span>
                                        <span class="status-pill status-confirmed"><c:out value="${requestScope.confirmedCount}" /> đơn</span>
                                    </div>
                                    <div class="d-flex justify-content-between align-items-center py-2 border-bottom" style="border-color: var(--line) !important;">
                                        <span>Đang giao hàng</span>
                                        <span class="status-pill status-shipping"><c:out value="${requestScope.shippingCount}" /> đơn</span>
                                    </div>
                                    <div class="d-flex justify-content-between align-items-center py-2">
                                        <span>Hoàn thành (Đã lưu hóa đơn)</span>
                                        <span class="status-pill status-completed"><c:out value="${requestScope.completedCount}" /> đơn</span>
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
                            <c:forEach var="o" items="${requestScope.recentOrders}">
                                <tr>
                                    <td class="fw-bold">#DL-${o.id}</td>
                                    <td><c:out value="${o.customerName}" /></td>
                                    <td>
                                        <c:choose>
                                            <c:when test="${o.paymentMethod == 'payos'}">QR</c:when>
                                            <c:when test="${o.paymentMethod == 'cash'}">Tiền mặt</c:when>
                                            <c:otherwise>-</c:otherwise>
                                        </c:choose>
                                        · <c:out value="${o.paymentStatus == 'paid' ? 'Đã thanh toán' : 'Chưa thanh toán'}" />
                                    </td>
                                    <td><fmt:formatNumber value="${o.totalAmount}" type="number" maxFractionDigits="0" />₫</td>
                                    <td>
                                        <span class="status-pill status-${o.status}">
                                            <c:choose>
                                                <c:when test="${o.status == 'pending'}">Chờ xác nhận</c:when>
                                                <c:when test="${o.status == 'confirmed'}">Đã xác nhận</c:when>
                                                <c:when test="${o.status == 'shipping'}">Đang giao</c:when>
                                                <c:when test="${o.status == 'completed'}">Hoàn thành</c:when>
                                                <c:when test="${o.status == 'cancelled'}">Đã hủy</c:when>
                                                <c:otherwise><c:out value="${o.status}" /></c:otherwise>
                                            </c:choose>
                                        </span>
                                    </td>
                                </tr>
                            </c:forEach>
                            <c:if test="${empty requestScope.recentOrders}">
                                <tr><td colspan="5" class="text-center text-muted py-4">Chưa có đơn hàng nào.</td></tr>
                            </c:if>
                        </tbody>
                    </table>
                </div>
            </main>
        </div>
    </div>

    <script src="${pageContext.request.contextPath}/assets/bootstrap/bootstrap.bundle.min.js"></script>
    <script src="${pageContext.request.contextPath}/assets/js/common/utils.js"></script>
    <script src="${pageContext.request.contextPath}/assets/js/admin/admin-pages.js"></script>
</body>
</html>
