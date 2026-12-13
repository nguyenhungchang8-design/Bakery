<%@ page contentType="text/html" pageEncoding="UTF-8" %>
    <%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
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

                        <main id="adminOrdersPage" data-ctx="${pageContext.request.contextPath}"
                            class="col-md-9 col-lg-10 px-4 py-4">
                            <div class="d-flex flex-wrap justify-content-between align-items-end pb-3 mb-4 border-bottom"
                                style="border-color: var(--line) !important;">
                                <div>
                                    <p class="font-mono text-uppercase mb-1"
                                        style="font-size: 0.76rem; color: var(--muted);">Quản trị hệ thống</p>
                                    <h1 class="h3 fw-bold mb-0">Quản lý đơn hàng &amp; giao nhận</h1>
                                </div>
                                <div class="d-flex flex-wrap gap-2 mt-2 mt-md-0">
                                    <%-- // <input type="text" id="orderSearch" class="form-control form-control-mono"
                                        style="width: 240px;" placeholder="Tìm mã đơn / khách hàng / SĐT..."> --%>
                                        <input type="text" id="orderSearch" name="q"
                                            value="<c:out value='${requestScope.keyword}' />"
                                            class="form-control form-control-mono" style="width: 240px;"
                                            placeholder="Tìm mã đơn / khách hàng / SĐT...">
                                        <button type="button" class="btn-dark-rect" data-bs-toggle="modal"
                                            data-bs-target="#inStoreOrderModal">+ Tạo đơn tại tiệm</button>
                                </div>
                            </div>

                            <c:if test="${not empty sessionScope.flashSuccess}">
                                <div class="alert rounded-0 font-mono mb-4"
                                    style="background: #e3efe6; border: 1px solid #7dad87; color: #1f542b; font-size: 0.85rem;">
                                    <c:out value="${sessionScope.flashSuccess}" />
                                </div>
                                <c:remove var="flashSuccess" scope="session" />
                            </c:if>
                            <c:if test="${not empty sessionScope.flashError}">
                                <div class="alert rounded-0 font-mono mb-4"
                                    style="background: #f6e2e2; border: 1px solid #c98a8a; color: #7d2323; font-size: 0.85rem;">
                                    <c:out value="${sessionScope.flashError}" />
                                </div>
                                <c:remove var="flashError" scope="session" />
                            </c:if>
                            <%-- // <c:if test="${not empty sessionScope.flashSuccess}">
                                <div class="alert rounded-0 font-mono mb-4"
                                    style="background: #e3efe6; border: 1px solid #7dad87; color: #1f542b; font-size: 0.85rem;">
                                    ${sessionScope.flashSuccess}
                                </div>
                                <c:remove var="flashSuccess" scope="session" />
                            </c:if>
                            <c:if test="${not empty sessionScope.flashError}">
                                <div class="alert rounded-0 font-mono mb-4"
                                    style="background: #f6e2e2; border: 1px solid #c98a8a; color: #a61b1b; font-size: 0.85rem;">
                                    ${sessionScope.flashError}
                                </div>
                                <c:remove var="flashError" scope="session" />
                            </c:if> --%>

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
                                                        <%-- // <tr class="order-row"
                                                            data-search="${o.orderId} ${o.customerName} ${o.receiverPhone} ${o.shippingAddress}"
                                                            data-status="${o.status}"> --%>
                                                            <tr class="order-row"
                                                                data-search="${o.id} ${o.customerName} ${o.customerPhone} ${o.shippingAddress} ${o.billCode}"
                                                                data-status="${o.status}">
                                                                <%-- // <td
                                                                    class="font-mono fw-semibold nowrap">#DL-${o.orderId}
                                                                    </td> --%>
                                                                    <td class="font-mono fw-semibold nowrap">#DL-${o.id}
                                                                    </td>
                                                                    <td class="nowrap">
                                                                        <div>${o.customerName}</div>
                                                                        <%-- // <div class="font-mono"
                                                                            style="font-size: 0.74rem; color: var(--muted);">${o.receiverPhone}
                                </div> --%>
                                <div class="font-mono" style="font-size: 0.74rem; color: var(--muted);">${empty
                                    o.customerPhone ? '—' : o.customerPhone}</div>
                                </td>
                                <td class="addr-cell" title="${o.shippingAddress}">${o.shippingAddress}</td>
                                <td class="font-mono nowrap" style="font-size: 0.8rem;">
                                    <fmt:formatDate value="${o.createdAt}" pattern="dd/MM/yyyy HH:mm" />
                                </td>
                                <td class="font-mono fw-semibold nowrap">
                                    <fmt:formatNumber value="${o.totalAmount}" type="number" maxFractionDigits="0" />đ
                                </td>
                                <td class="nowrap">
                                    <c:choose>
                                        <c:when test="${o.paymentMethod == 'payos' and o.paymentStatus == 'unpaid'}">
                                            <span class="status-pill status-pending">QR · Chưa thanh toán</span>
                                        </c:when>
                                        <c:when
                                            test="${o.paymentMethod == 'payos' and (o.paymentStatus == 'refunded' or o.paymentStatus == 'failed')}">
                                            <span class="status-pill status-cancelled">QR · ${o.paymentStatus ==
                                                'refunded' ? 'Đã hoàn tiền' : 'Thất bại'}</span>
                                        </c:when>
                                        <c:when test="${o.paymentMethod == 'payos'}">
                                            <span class="status-pill status-completed">QR · Đã thanh toán</span>
                                        </c:when>
                                        <c:when test="${o.paymentStatus == 'paid'}">
                                            <span class="status-pill status-completed">Tiền mặt · Đã thanh toán</span>
                                        </c:when>
                                        <c:when test="${o.paymentStatus == 'refunded' or o.paymentStatus == 'failed'}">
                                            <span class="status-pill status-cancelled">Tiền mặt · ${o.paymentStatus ==
                                                'refunded' ? 'Đã hoàn tiền' : 'Thất bại'}</span>
                                        </c:when>
                                        <c:otherwise>
                                            <span class="status-pill status-pending">Tiền mặt · Thu sau</span>
                                        </c:otherwise>
                                    </c:choose>
                                </td>
                                <td class="nowrap">
                                    <%-- // <button type="button" class="btn-outline-rect view-order-detail"
                                        data-order-id="${o.orderId}">Xem món</button> --%>
                                    <%-- // <a href="${pageContext.request.contextPath}/admin/bills?orderId=${o.id}"
                                        class="btn-outline-rect">Xem món</a> --%>
                                    <button type="button" class="btn-outline-rect view-order-detail"
                                        data-order-id="${o.id}">Xem món</button>
                                </td>
                                <td class="text-end nowrap">
                                    <div class="d-inline-flex align-items-center gap-1">
                                        <c:choose>
                                            <c:when test="${o.status == 'pending'}">
                                                <%-- // <form
                                                    action="${pageContext.request.contextPath}/admin/orders/update-status"
                                                    method="post" class="d-inline"> --%>
                                                    <form action="${pageContext.request.contextPath}/admin/orders"
                                                        method="post" class="d-inline">
                                                        <input type="hidden" name="action" value="updateStatus">
                                                        <%-- // <input type="hidden" name="orderId"
                                                            value="${o.orderId}"> --%>
                                                            <input type="hidden" name="orderId" value="${o.id}">
                                                            <input type="hidden" name="status" value="confirmed">
                                                            <button type="submit" class="btn-dark-rect">Xác
                                                                nhận</button>
                                                    </form>
                                                    <%-- // <form
                                                        action="${pageContext.request.contextPath}/admin/orders/update-status"
                                                        method="post" class="d-inline"
                                                        onsubmit="return confirm('Hủy đơn hàng #DL-${o.orderId}?');">
                                                        --%>
                                                        <form action="${pageContext.request.contextPath}/admin/orders"
                                                            method="post" class="d-inline"
                                                            onsubmit="return confirm('Hủy đơn hàng #DL-${o.id}?');">
                                                            <input type="hidden" name="action" value="updateStatus">
                                                            <%-- // <input type="hidden" name="orderId"
                                                                value="${o.orderId}"> --%>
                                                                <input type="hidden" name="orderId" value="${o.id}">
                                                                <input type="hidden" name="status" value="cancelled">
                                                                <button type="submit"
                                                                    class="btn-danger-rect">Hủy</button>
                                                        </form>
                                            </c:when>
                                            <c:when test="${o.status == 'confirmed'}">
                                                <%-- // <form
                                                    action="${pageContext.request.contextPath}/admin/orders/update-status"
                                                    method="post" class="d-inline"> --%>
                                                    <form action="${pageContext.request.contextPath}/admin/orders"
                                                        method="post" class="d-inline">
                                                        <input type="hidden" name="action" value="updateStatus">
                                                        <%-- // <input type="hidden" name="orderId"
                                                            value="${o.orderId}"> --%>
                                                            <input type="hidden" name="orderId" value="${o.id}">
                                                            <input type="hidden" name="status" value="shipping">
                                                            <button type="submit" class="btn-dark-rect">Giao
                                                                hàng</button>
                                                    </form>
                                                    <form action="${pageContext.request.contextPath}/admin/orders"
                                                        method="post" class="d-inline"
                                                        onsubmit="return confirm('Hủy đơn hàng #DL-${o.id} và hoàn tồn kho?');">
                                                        <input type="hidden" name="action" value="updateStatus">
                                                        <input type="hidden" name="orderId" value="${o.id}">
                                                        <input type="hidden" name="status" value="cancelled">
                                                        <button type="submit" class="btn-danger-rect">Hủy</button>
                                                    </form>
                                            </c:when>
                                            <c:when test="${o.status == 'shipping'}">
                                                <%-- // <form
                                                    action="${pageContext.request.contextPath}/admin/orders/update-status"
                                                    method="post" class="d-inline"> --%>
                                                    <form action="${pageContext.request.contextPath}/admin/orders"
                                                        method="post" class="d-inline">
                                                        <input type="hidden" name="action" value="updateStatus">
                                                        <%-- // <input type="hidden" name="orderId"
                                                            value="${o.orderId}"> --%>
                                                            <input type="hidden" name="orderId" value="${o.id}">
                                                            <input type="hidden" name="status" value="completed">
                                                            <button type="submit" class="btn-dark-rect">Hoàn
                                                                thành</button>
                                                    </form>
                                            </c:when>
                                            <c:when test="${o.status == 'completed'}">
                                                <a href="${pageContext.request.contextPath}/admin/bills?orderId=${o.id}"
                                                    class="btn-outline-rect">Xem Bill</a>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="font-mono"
                                                    style="font-size: 0.76rem; color: var(--muted);">Đã đóng</span>
                                            </c:otherwise>
                                        </c:choose>
                                    </div>
                                </td>
                                </tr>
                                </c:forEach>
                                </c:when>
                                <c:when test="${requestScope.orders != null}">
                                </c:when>
                                <c:otherwise>
                                    <tr class="order-row" data-mode="demo"
                                        data-search="1024 Nguyễn Minh Anh 0901234567 45 Lê Lợi Q.1"
                                        data-status="pending">
                                        <td class="font-mono fw-semibold nowrap">#DL-1024</td>
                                        <td class="nowrap">
                                            <div>Nguyễn Minh Anh</div>
                                            <div class="font-mono" style="font-size: 0.74rem; color: var(--muted);">
                                                0901234567</div>
                                        </td>
                                        <td class="addr-cell" title="45 Lê Lợi, P. Bến Nghé, Q.1, TP.HCM">45 Lê Lợi, P.
                                            Bến Nghé, Q.1, TP.HCM</td>
                                        <td class="font-mono nowrap" style="font-size: 0.8rem;">07/12/2026 09:40</td>
                                        <td class="font-mono fw-semibold nowrap">680.000đ</td>
                                        <td class="nowrap"><span class="status-pill status-pending">Tiền mặt · Thu
                                                sau</span></td>
                                        <td class="nowrap"><button type="button"
                                                class="btn-outline-rect view-order-detail" data-order-id="1024">Xem
                                                món</button></td>
                                        <td class="text-end nowrap"><span
                                                class="action-cell d-inline-flex gap-1"></span></td>
                                    </tr>
                                    <tr class="order-row" data-mode="demo"
                                        data-search="1025 Bùi Đức Huy 0905112233 120 Cách Mạng Tháng 8"
                                        data-status="pending">
                                        <td class="font-mono fw-semibold nowrap">#DL-1025</td>
                                        <td class="nowrap">
                                            <div>Bùi Đức Huy</div>
                                            <div class="font-mono" style="font-size: 0.74rem; color: var(--muted);">
                                                0905112233</div>
                                        </td>
                                        <td class="addr-cell" title="120 Cách Mạng Tháng 8, Q.3, TP.HCM">120 Cách Mạng
                                            Tháng 8, Q.3, TP.HCM</td>
                                        <td class="font-mono nowrap" style="font-size: 0.8rem;">07/12/2026 10:05</td>
                                        <td class="font-mono fw-semibold nowrap">410.000đ</td>
                                        <td class="nowrap"><span class="status-pill status-completed">QR · Đã thanh
                                                toán</span></td>
                                        <td class="nowrap"><button type="button"
                                                class="btn-outline-rect view-order-detail" data-order-id="1025">Xem
                                                món</button></td>
                                        <td class="text-end nowrap"><span
                                                class="action-cell d-inline-flex gap-1"></span></td>
                                    </tr>
                                    <tr class="order-row" data-mode="demo"
                                        data-search="1023 Trần Thảo Vy 0912345678 88 Pasteur Q.3"
                                        data-status="confirmed">
                                        <td class="font-mono fw-semibold nowrap">#DL-1023</td>
                                        <td class="nowrap">
                                            <div>Trần Thảo Vy</div>
                                            <div class="font-mono" style="font-size: 0.74rem; color: var(--muted);">
                                                0912345678</div>
                                        </td>
                                        <td class="addr-cell" title="88 Pasteur, P. Võ Thị Sáu, Q.3, TP.HCM">88 Pasteur,
                                            P. Võ Thị Sáu, Q.3, TP.HCM</td>
                                        <td class="font-mono nowrap" style="font-size: 0.8rem;">07/12/2026 08:15</td>
                                        <td class="font-mono fw-semibold nowrap">920.000đ</td>
                                        <td class="nowrap"><span class="status-pill status-completed">QR · Đã thanh
                                                toán</span></td>
                                        <td class="nowrap"><button type="button"
                                                class="btn-outline-rect view-order-detail" data-order-id="1023">Xem
                                                món</button></td>
                                        <td class="text-end nowrap"><span
                                                class="action-cell d-inline-flex gap-1"></span></td>
                                    </tr>
                                    <tr class="order-row" data-mode="demo"
                                        data-search="1022 Lê Hoàng Nam 0933456789 102 Hai Bà Trưng Q.1"
                                        data-status="shipping">
                                        <td class="font-mono fw-semibold nowrap">#DL-1022</td>
                                        <td class="nowrap">
                                            <div>Lê Hoàng Nam</div>
                                            <div class="font-mono" style="font-size: 0.74rem; color: var(--muted);">
                                                0933456789</div>
                                        </td>
                                        <td class="addr-cell" title="102 Hai Bà Trưng, Q.1, TP.HCM">102 Hai Bà Trưng,
                                            Q.1, TP.HCM</td>
                                        <td class="font-mono nowrap" style="font-size: 0.8rem;">06/12/2026 16:20</td>
                                        <td class="font-mono fw-semibold nowrap">540.000đ</td>
                                        <td class="nowrap"><span class="status-pill status-pending">Tiền mặt · Thu
                                                sau</span></td>
                                        <td class="nowrap"><button type="button"
                                                class="btn-outline-rect view-order-detail" data-order-id="1022">Xem
                                                món</button></td>
                                        <td class="text-end nowrap"><span
                                                class="action-cell d-inline-flex gap-1"></span></td>
                                    </tr>
                                    <tr class="order-row" data-mode="demo"
                                        data-search="1021 Phạm Gia Hân 0944567890 19 Thảo Điền Thủ Đức"
                                        data-status="completed">
                                        <td class="font-mono fw-semibold nowrap">#DL-1021</td>
                                        <td class="nowrap">
                                            <div>Phạm Gia Hân</div>
                                            <div class="font-mono" style="font-size: 0.74rem; color: var(--muted);">
                                                0944567890</div>
                                        </td>
                                        <td class="addr-cell" title="19 Thảo Điền, TP. Thủ Đức">19 Thảo Điền, TP. Thủ
                                            Đức</td>
                                        <td class="font-mono nowrap" style="font-size: 0.8rem;">06/12/2026 11:05</td>
                                        <td class="font-mono fw-semibold nowrap">1.250.000đ</td>
                                        <td class="nowrap"><span class="status-pill status-pending">Tiền mặt · Đã thanh
                                                toán</span></td>
                                        <td class="nowrap"><button type="button"
                                                class="btn-outline-rect view-order-detail" data-order-id="1021">Xem
                                                món</button></td>
                                        <td class="text-end nowrap"><span
                                                class="action-cell d-inline-flex gap-1"></span></td>
                                    </tr>
                                    <tr class="order-row" data-mode="demo"
                                        data-search="1019 Võ Khánh Linh 0977665544 77 Nguyễn Thị Minh Khai"
                                        data-status="completed">
                                        <td class="font-mono fw-semibold nowrap">#DL-1019</td>
                                        <td class="nowrap">
                                            <div>Võ Khánh Linh</div>
                                            <div class="font-mono" style="font-size: 0.74rem; color: var(--muted);">
                                                0977665544</div>
                                        </td>
                                        <td class="addr-cell" title="77 Nguyễn Thị Minh Khai, Q.3, TP.HCM">77 Nguyễn Thị
                                            Minh Khai, Q.3, TP.HCM</td>
                                        <td class="font-mono nowrap" style="font-size: 0.8rem;">05/12/2026 10:12</td>
                                        <td class="font-mono fw-semibold nowrap">790.000đ</td>
                                        <td class="nowrap"><span class="status-pill status-completed">QR · Đã thanh
                                                toán</span></td>
                                        <td class="nowrap"><button type="button"
                                                class="btn-outline-rect view-order-detail" data-order-id="1019">Xem
                                                món</button></td>
                                        <td class="text-end nowrap"><span
                                                class="action-cell d-inline-flex gap-1"></span></td>
                                    </tr>
                                    <tr class="order-row" data-mode="demo"
                                        data-search="1020 Đặng Quốc Bảo 0988776655 15 Điện Biên Phủ"
                                        data-status="cancelled">
                                        <td class="font-mono fw-semibold nowrap">#DL-1020</td>
                                        <td class="nowrap">
                                            <div>Đặng Quốc Bảo</div>
                                            <div class="font-mono" style="font-size: 0.74rem; color: var(--muted);">
                                                0988776655</div>
                                        </td>
                                        <td class="addr-cell" title="15 Điện Biên Phủ, Bình Thạnh, TP.HCM">15 Điện Biên
                                            Phủ, Bình Thạnh, TP.HCM</td>
                                        <td class="font-mono nowrap" style="font-size: 0.8rem;">05/12/2026 19:50</td>
                                        <td class="font-mono fw-semibold nowrap">450.000đ</td>
                                        <td class="nowrap"><span class="status-pill status-cancelled">QR · Đã hủy</span>
                                        </td>
                                        <td class="nowrap"><button type="button"
                                                class="btn-outline-rect view-order-detail" data-order-id="1020">Xem
                                                món</button></td>
                                        <td class="text-end nowrap"><span
                                                class="action-cell d-inline-flex gap-1"></span></td>
                                    </tr>
                                </c:otherwise>
                                </c:choose>
                                </tbody>
                                </table>
                            </div>

                            <div id="emptyOrdersMsg" class="text-center py-4 font-mono d-none"
                                style="color: var(--muted); font-size: 0.88rem;">
                                Không có đơn hàng nào trong trạng thái này.
                            </div>

                            <div class="d-flex flex-wrap justify-content-between align-items-center pt-3 mt-3 border-top"
                                style="border-color: var(--line) !important;">
                                <div id="ordersPaginationInfo" class="font-mono"
                                    style="font-size: 0.82rem; color: var(--muted);"></div>
                                <div id="ordersPaginationControls" class="d-flex gap-1"></div>
                            </div>
                    </div>
                    </main>
                </div>
                </div>

                <!-- Modal tạo đơn mua tại tiệm (lưu trực tiếp xuống DB qua AdminOrderController) -->
                <div class="modal fade" id="inStoreOrderModal" tabindex="-1" aria-hidden="true">
                    <div class="modal-dialog modal-dialog-centered">
                        <div class="modal-content rounded-0 border"
                            style="background: #f4efe6; border-color: #cfc6b8 !important;">
                            <div class="modal-header border-bottom" style="border-color: #cfc6b8 !important;">
                                <h5 class="modal-title fw-bold font-mono">Tạo đơn bán tại tiệm</h5>
                                <button type="button" class="btn-close" data-bs-dismiss="modal"
                                    aria-label="Close"></button>
                            </div>
                            <form action="${pageContext.request.contextPath}/admin/orders" method="post">
                                <input type="hidden" name="action" value="createPos">
                                <div class="modal-body font-mono small">
                                    <div class="mb-3">
                                        <label class="form-label mb-1">Sản phẩm</label>
                                        <select id="isProductSelect" name="productId"
                                            class="form-select form-select-sm form-control-mono" required>
                                            <c:forEach var="p" items="${requestScope.posProducts}">
                                                <option value="${p.id}" data-price="${p.price}" data-stock="${p.stock}"
                                                    data-options="${p.options}">
                                                    ${p.name} (Kho: ${p.stock} ·
                                                    <fmt:formatNumber value="${p.price}" type="number"
                                                        maxFractionDigits="0" />đ)
                                                </option>
                                            </c:forEach>
                                        </select>
                                    </div>
                                    <div class="row g-2 mb-3">
                                        <div class="col-7">
                                            <label class="form-label mb-1">Tùy chọn</label>
                                            <select id="isOptionSelect" name="selectedOption"
                                                class="form-select form-select-sm form-control-mono"></select>
                                        </div>
                                        <div class="col-5">
                                            <label class="form-label mb-1">Số lượng</label>
                                            <input type="number" name="quantity"
                                                class="form-control form-control-sm form-control-mono" value="1" min="1"
                                                required>
                                        </div>
                                    </div>
                                    <div class="row g-2 mb-3">
                                        <div class="col-7">
                                            <label class="form-label mb-1">Phương thức thanh toán</label>
                                            <select name="paymentMethod"
                                                class="form-select form-select-sm form-control-mono">
                                                <option value="cash">Tiền mặt</option>
                                                <option value="payos">Thanh toán QR (PayOS)</option>
                                            </select>
                                        </div>
                                    </div>
                                    <%-- // <div class="row g-2 mb-3 align-items-end">
                                        <div class="col-md-3">
                                            <label class="form-label mb-1">ID Khách hàng (nếu có)</label>
                                            <input type="number" id="isCustomerUserId"
                                                class="form-control form-control-sm form-control-mono" min="1"
                                                placeholder="Để trống = vãng lai">
                                        </div>
                                        <div class="col-md-6">
                                            <label class="form-label mb-1">Ghi chú đơn tại tiệm</label>
                                            <input type="text" id="isOrderNote"
                                                class="form-control form-control-sm form-control-mono"
                                                placeholder="Ghi chú thêm (tùy chọn)...">
                                        </div>
                                        <div class="col-md-3">
                                            <div class="form-check mb-1">
                                                <input class="form-check-input" type="checkbox" id="isMarkPaidNow"
                                                    value="true" checked>
                                                <label class="form-check-label" for="isMarkPaidNow">Đã thu tiền
                                                    ngay</label>
                                            </div>
                                        </div>
                                    </div>

                                    <div class="p-3 border mb-3"
                                        style="background: #ece5d8; border-color: #cfc6b8 !important;">
                                        <div class="fw-bold mb-2">Chọn bánh</div>
                                        <div class="row g-2 align-items-end">
                                            <div class="col-md-4">
                                                <label class="form-label mb-1">Sản phẩm</label>
                                                <select id="isProductSelect"
                                                    class="form-select form-select-sm form-control-mono"></select>
                                            </div>
                                            <div class="col-md-3">
                                                <label class="form-label mb-1">Tùy chọn</label>
                                                <select id="isOptionSelect"
                                                    class="form-select form-select-sm form-control-mono"></select>
                                            </div>
                                            <div class="col-md-2">
                                                <label class="form-label mb-1">Đơn giá (<span id="isStockAvail"
                                                        class="text-muted">Kho: -</span>)</label>
                                                <input type="text" id="isUnitPrice"
                                                    class="form-control form-control-sm form-control-mono" readonly>
                                            </div>
                                            <div class="col-md-1">
                                                <label class="form-label mb-1">SL</label>
                                                <input type="number" id="isQtyInput"
                                                    class="form-control form-control-sm form-control-mono" value="1"
                                                    min="1">
                                            </div>
                                            <div class="col-md-2">
                                                <button type="button" id="isAddItemBtn" class="btn-outline-rect w-100">+
                                                    Thêm món</button>
                                            </div>
                                        </div>
                                    </div> --%>
                                    <div class="row g-2 mb-3 align-items-end">
                                        <div class="col-6">
                                            <label class="form-label mb-1">ID Khách hàng (tùy chọn)</label>
                                            <input type="number" name="customerUserId"
                                                class="form-control form-control-sm form-control-mono" min="1"
                                                placeholder="Để trống = vãng lai">
                                        </div>
                                        <div class="col-6">
                                            <div class="form-check mb-1">
                                                <input class="form-check-input" type="checkbox" id="posMarkPaidNow"
                                                    name="markPaidNow" value="true" checked>
                                                <label class="form-check-label" for="posMarkPaidNow">Đã thu tiền ngay</label>
                                            </div>
                                        </div>
                                    </div>
                                    <div class="mb-0">
                                        <label class="form-label mb-1">Ghi chú đơn tại tiệm</label>
                                        <input type="text" name="note"
                                            class="form-control form-control-sm form-control-mono"
                                            placeholder="VD: Khách mua trực tiếp tại quầy...">
                                    </div>
                                </div>
                                <div class="modal-footer justify-content-center gap-2 border-top"
                                    style="border-color: #cfc6b8 !important;">
                                    <button type="button" class="btn-outline-rect" data-bs-dismiss="modal">Đóng</button>
                                    <button type="submit" class="btn-dark-rect">Tạo đơn &amp; Trừ kho</button>
                                </div>
                            </form>
                        </div>
                    </div>
                </div>

                <!-- Modal chi tiết món bánh trong đơn (lấy từ DB qua /admin/orders?action=items) -->
                <div class="modal fade" id="orderDetailModal" tabindex="-1" aria-hidden="true">
                    <div class="modal-dialog modal-dialog-centered modal-lg">
                        <div class="modal-content rounded-0 border"
                            style="background: #f4efe6; border-color: #cfc6b8 !important;">
                            <div class="modal-header border-bottom" style="border-color: #cfc6b8 !important;">
                                <h5 class="modal-title fw-bold font-mono" id="orderDetailTitle">Chi tiết đơn hàng</h5>
                                <button type="button" class="btn-close" data-bs-dismiss="modal"
                                    aria-label="Close"></button>
                            </div>
                            <div class="modal-body font-mono small">
                                <div class="mb-3" id="orderDetailMeta"></div>
                                <div class="table-responsive border"
                                    style="border-color: #cfc6b8 !important; background: #ece5d8;">
                                    <table class="table table-borderless align-middle mb-0">
                                        <thead style="border-bottom: 1px solid #1a1917;">
                                            <tr>
                                                <th>Tên bánh</th>
                                                <th>Mã SP</th>
                                                <th>Tùy chọn</th>
                                                <th class="text-center">SL</th>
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

                <%-- // <select id="serverPosProductsData" class="d-none" aria-hidden="true">
                    <c:forEach var="p" items="${requestScope.posProducts}">
                        <option value="${p.id}" data-name="<c:out value='${p.name}' />" data-price="${p.price}"
                            data-stock="${p.stock}" data-options="<c:out value='${p.options}' />"></option>
                    </c:forEach>
                </select>
                <form id="posServerSubmitForm" action="${pageContext.request.contextPath}/admin/orders" method="post"
                    class="d-none">
                    <input type="hidden" name="action" value="createPos">
                    <input type="hidden" name="productId" id="posHiddenProductId">
                    <input type="hidden" name="selectedOption" id="posHiddenSelectedOption">
                    <input type="hidden" name="quantity" id="posHiddenQuantity">
                    <input type="hidden" name="paymentMethod" id="posHiddenPaymentMethod">
                    <input type="hidden" name="markPaidNow" id="posHiddenMarkPaidNow">
                    <input type="hidden" name="customerUserId" id="posHiddenCustomerUserId">
                    <input type="hidden" name="note" id="posHiddenNote">
                </form> --%>

                <script src="${pageContext.request.contextPath}/assets/bootstrap/bootstrap.bundle.min.js"></script>
                <script src="${pageContext.request.contextPath}/assets/js/common/utils.js"></script>
                <script src="${pageContext.request.contextPath}/assets/js/admin/admin-common.js"></script>
                <script src="${pageContext.request.contextPath}/assets/js/admin/admin-pages.js"></script>
                <script>
                    (function () {
                        var selectedSt = '${requestScope.selectedStatus}';
                        if (selectedSt && selectedSt !== 'all') {
                            var tabBtn = document.querySelector('#orderStatusTabs .status-tab-btn[data-tab="' + selectedSt + '"]');
                            if (tabBtn) tabBtn.click();
                        }
                    })();
                </script>
                <%-- // <script>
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

                        // ==================== SERVER MODE (THEO AdminOrderServlet & OrderDAO) ====================
                        var IS_SERVER_ORDERS_MODE = '${requestScope.orders != null}' === 'true';
                        if (IS_SERVER_ORDERS_MODE) {
                            var selectedSt = '${requestScope.selectedStatus}';
                            if (selectedSt && STATUS_META.hasOwnProperty(selectedSt)) {
                                currentTab = selectedSt;
                                tabButtons.forEach(function (b) {
                                    b.classList.toggle('active', b.getAttribute('data-tab') === currentTab);
                                });
                                render();
                            }

                            var posOpts = Array.prototype.slice.call(document.querySelectorAll('#serverPosProductsData option'));
                            var SERVER_POS_PRODUCTS = posOpts.map(function (opt) {
                                var rawOpts = (opt.getAttribute('data-options') || '').split(',')
                                    .map(function (s) { return s.trim(); })
                                    .filter(function (s) { return s.length > 0; });
                                if (rawOpts.length === 0) rawOpts = ['Tiêu chuẩn'];
                                return {
                                    id: opt.value,
                                    name: opt.getAttribute('data-name') || '',
                                    price: Number(opt.getAttribute('data-price')) || 0,
                                    stock: Number(opt.getAttribute('data-stock')) || 0,
                                    opts: rawOpts
                                };
                            });

                            var srvProdSel = document.getElementById('isProductSelect');
                            var srvOptSel = document.getElementById('isOptionSelect');
                            var srvPriceEl = document.getElementById('isUnitPrice');
                            var srvCartBody = document.getElementById('isCartBody');
                            var srvTotalEl = document.getElementById('isTotalAmount');
                            var srvCart = [];
                            var srvPendingQrOrder = null;

                            function escHtml(s) {
                                return String(s == null ? '' : s)
                                    .replace(/&/g, '&amp;').replace(/</g, '&lt;')
                                    .replace(/>/g, '&gt;').replace(/"/g, '&quot;');
                            }

                            function syncSrvPosOptions() {
                                if (SERVER_POS_PRODUCTS.length === 0) {
                                    srvOptSel.innerHTML = '<option value="">Không có sản phẩm</option>';
                                    if (srvPriceEl) srvPriceEl.value = '0đ';
                                    return;
                                }
                                var idx = Number(srvProdSel.value) || 0;
                                var p = SERVER_POS_PRODUCTS[idx] || SERVER_POS_PRODUCTS[0];
                                srvOptSel.innerHTML = p.opts.map(function (o) {
                                    return '<option value="' + escHtml(o) + '">' + escHtml(o) + '</option>';
                                }).join('');
                                if (srvPriceEl) srvPriceEl.value = p.price.toLocaleString('vi-VN') + 'đ';
                                var stockEl = document.getElementById('isStockAvail');
                                if (stockEl) {
                                    stockEl.textContent = 'Kho: ' + p.stock;
                                    stockEl.style.color = p.stock <= 0 ? '#a61b1b' : (p.stock <= 14 ? '#7a5813' : '#1f542b');
                                }
                            }

                            srvProdSel.innerHTML = SERVER_POS_PRODUCTS.length > 0
                                ? SERVER_POS_PRODUCTS.map(function (p, i) {
                                    return '<option value="' + i + '">' + escHtml(p.name) + '</option>';
                                }).join('')
                                : '<option value="">Chưa có sản phẩm đang bán</option>';
                            syncSrvPosOptions();
                            srvProdSel.addEventListener('change', syncSrvPosOptions);

                            function renderSrvCart() {
                                if (srvCart.length === 0) {
                                    srvCartBody.innerHTML = '';
                                    srvTotalEl.textContent = '0đ';
                                    return;
                                }
                                var sum = 0;
                                srvCartBody.innerHTML = srvCart.map(function (it, idx) {
                                    var sub = it.qty * it.price;
                                    sum += sub;
                                    return '<tr>' +
                                        '<td class="fw-semibold">' + escHtml(it.name) + '</td>' +
                                        '<td class="text-muted">' + escHtml(it.opt) + '</td>' +
                                        '<td class="text-center">' + it.qty + '</td>' +
                                        '<td class="text-end">' + sub.toLocaleString('vi-VN') + 'đ</td>' +
                                        '<td class="text-end"><button type="button" class="btn-danger-rect" data-srv-rm="' + idx + '">Xóa</button></td>' +
                                        '</tr>';
                                }).join('');
                                srvTotalEl.textContent = sum.toLocaleString('vi-VN') + 'đ';

                                srvCartBody.querySelectorAll('[data-srv-rm]').forEach(function (rmBtn) {
                                    rmBtn.addEventListener('click', function () {
                                        srvCart.splice(Number(rmBtn.getAttribute('data-srv-rm')), 1);
                                        renderSrvCart();
                                    });
                                });
                            }
                            renderSrvCart();

                            document.getElementById('isAddItemBtn').addEventListener('click', function () {
                                if (SERVER_POS_PRODUCTS.length === 0) return;
                                var p = SERVER_POS_PRODUCTS[Number(srvProdSel.value) || 0];
                                var opt = srvOptSel.value || '';
                                var qty = Math.max(1, Number(document.getElementById('isQtyInput').value) || 1);
                                if (p.stock <= 0) {
                                    alert('Sản phẩm "' + p.name + '" đã hết hàng trong kho.');
                                    return;
                                }
                                if (qty > p.stock) {
                                    alert('Trong kho chỉ còn ' + p.stock + ' "' + p.name + '".');
                                    return;
                                }
                                // AdminOrderServlet (action=createPos) xử lý 1 sản phẩm/đơn -> cập nhật sản phẩm hiện tại
                                if (srvCart.length > 0 && String(srvCart[0].id) === String(p.id) && srvCart[0].opt === opt) {
                                    if (srvCart[0].qty + qty > p.stock) {
                                        alert('Tổng số lượng vượt quá tồn kho (' + p.stock + ').');
                                        return;
                                    }
                                    srvCart[0].qty += qty;
                                } else {
                                    srvCart = [{ id: p.id, name: p.name, opt: opt, qty: qty, price: p.price }];
                                }
                                document.getElementById('isQtyInput').value = '1';
                                renderSrvCart();
                            });

                            function submitCreatePos(orderData) {
                                document.getElementById('posHiddenProductId').value = orderData.item.id;
                                document.getElementById('posHiddenSelectedOption').value = orderData.item.opt;
                                document.getElementById('posHiddenQuantity').value = orderData.item.qty;
                                document.getElementById('posHiddenPaymentMethod').value = orderData.method;
                                document.getElementById('posHiddenMarkPaidNow').value = orderData.markPaidNow ? 'true' : 'false';
                                document.getElementById('posHiddenCustomerUserId').value = orderData.customerUserId || '';
                                document.getElementById('posHiddenNote').value = orderData.note || '';
                                document.getElementById('posServerSubmitForm').submit();
                            }

                            document.getElementById('inStoreOrderForm').addEventListener('submit', function (e) {
                                e.preventDefault();
                                if (srvCart.length === 0) {
                                    alert('Vui lòng thêm ít nhất 1 món bánh vào đơn.');
                                    return;
                                }
                                var cname = document.getElementById('isCustomerName').value.trim();
                                var cphone = document.getElementById('isCustomerPhone').value.trim();
                                var pm = document.getElementById('isPaymentMethod').value;
                                var cid = (document.getElementById('isCustomerUserId').value || '').trim();
                                var rawNote = (document.getElementById('isOrderNote').value || '').trim();
                                var markPaid = document.getElementById('isMarkPaidNow').checked;
                                var combinedNote = 'Khách: ' + cname + (cphone ? (' | SĐT: ' + cphone) : '') + (rawNote ? (' | ' + rawNote) : '');
                                var item = srvCart[0];
                                var total = item.qty * item.price;

                                var orderData = {
                                    customer: cname,
                                    method: pm,
                                    markPaidNow: markPaid,
                                    customerUserId: cid,
                                    note: combinedNote,
                                    item: item,
                                    total: total
                                };

                                var mInst = bootstrap.Modal.getInstance(document.getElementById('inStoreOrderModal'));
                                if (mInst) mInst.hide();

                                if (pm === 'payos') {
                                    srvPendingQrOrder = orderData;
                                    var nowQr = new Date();
                                    var p2 = function (n) { return n < 10 ? '0' + n : String(n); };
                                    var dStr = nowQr.getFullYear() + p2(nowQr.getMonth() + 1) + p2(nowQr.getDate());
                                    document.getElementById('qrModalOrderCode').textContent = 'BILL-' + dStr + '-POS';
                                    document.getElementById('qrModalCustomer').textContent = cname;
                                    document.getElementById('qrModalAmount').textContent = total.toLocaleString('vi-VN') + 'đ';
                                    document.getElementById('qrModalNote').textContent = 'DLPOS' + dStr;
                                    new bootstrap.Modal(document.getElementById('posQrModal')).show();
                                } else {
                                    submitCreatePos(orderData);
                                }
                            });

                            document.getElementById('confirmQrPaidBtn').addEventListener('click', function () {
                                if (!srvPendingQrOrder) return;
                                var data = srvPendingQrOrder;
                                data.markPaidNow = true;
                                srvPendingQrOrder = null;
                                var qrInst = bootstrap.Modal.getInstance(document.getElementById('posQrModal'));
                                if (qrInst) qrInst.hide();
                                submitCreatePos(data);
                            });

                            return;
                        }
                        // ==================== END SERVER MODE ====================

                        var ORDER_ITEMS_MAP = {
                            '1024': [
                                { name: 'Bánh Kem Hạt Dẻ Sô-cô-la', opt: 'Ganache truyền thống', qty: 1, price: 450000 },
                                { name: 'Bánh Mì Hạt Dinh Dưỡng', opt: 'Cắt lát sẵn', qty: 2, price: 115000 }
                            ],
                            '1025': [
                                { name: 'Bánh Vani Cổ Điển', opt: 'Kem hạt vani', qty: 1, price: 380000 },
                                { name: 'Bánh Su Dài Sô-cô-la', opt: 'Sô-cô-la đắng', qty: 1, price: 30000 }
                            ],
                            '1023': [
                                { name: 'Bánh Kem Hạt Dẻ Sô-cô-la', opt: 'Hạt dẻ rang', qty: 2, price: 460000 }
                            ],
                            '1022': [
                                { name: 'Bánh Bông Lan Chanh Vàng', opt: 'Cỡ 8-inch', qty: 2, price: 270000 }
                            ],
                            '1021': [
                                { name: 'Bánh Kem Hạt Dẻ Sô-cô-la', opt: 'Ganache truyền thống', qty: 2, price: 450000 },
                                { name: 'Bánh Sừng Bò Hạnh Nhân', opt: 'Hạnh nhân lát', qty: 5, price: 70000 }
                            ],
                            '1019': [
                                { name: 'Bánh Vani Cổ Điển', opt: 'Kem bơ trắng', qty: 1, price: 380000 },
                                { name: 'Bánh Ngàn Lớp Berry Danish', opt: 'Dâu tây', qty: 4, price: 65000 },
                                { name: 'Bánh Mì Men Chua Sourdough', opt: 'Cắt lát sẵn', qty: 1, price: 150000 }
                            ],
                            '1020': [
                                { name: 'Bánh Kem Hạt Dẻ Sô-cô-la', opt: 'Ganache truyền thống', qty: 1, price: 450000 }
                            ]
                        };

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
                            } catch (e) { }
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
                                var items = ORDER_ITEMS_MAP[oid] || [{ name: 'Bánh Vani Cổ Điển', opt: 'Kem bơ trắng', qty: 1, price: 380000 }];
                                var stockMap = getStockMap();
                                document.getElementById('orderDetailTitle').textContent = 'Chi tiết đơn ' + row.cells[0].textContent.trim();
                                document.getElementById('orderDetailMeta').innerHTML =
                                    '<div><strong>Khách hàng:</strong> ' + row.cells[1].innerText.replace(/\n/g, ' — ') + '</div>' +
                                    '<div><strong>Địa chỉ:</strong> ' + row.cells[2].textContent.trim() + '</div>' +
                                    '<div><strong>Thanh toán:</strong> ' + row.cells[5].textContent.trim() + '</div>';
                                document.getElementById('orderDetailItems').innerHTML = items.map(function (it) {
                                    var avail = stockMap.hasOwnProperty(it.name) ? stockMap[it.name] : 20;
                                    var stockHtml = avail < it.qty
                                        ? '<span class="fw-bold" style="color:#a61b1b;">' + avail + ' (Thiếu)</span>'
                                        : '<span>' + avail + '</span>';
                                    return '<tr>' +
                                        '<td class="fw-semibold">' + it.name + '</td>' +
                                        '<td class="text-muted">' + it.opt + '</td>' +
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

                        function getSavedBills() {
                            try { return JSON.parse(localStorage.getItem('dolce_admin_bills') || '[]'); }
                            catch (err) { return []; }
                        }

                        function getNextOrderId() {
                            var saved = getSavedBills();
                            var maxId = 1025;
                            saved.forEach(function (b) {
                                var n = Number(b.orderId);
                                if (n > maxId) maxId = n;
                            });
                            return maxId + 1;
                        }

                        // Khôi phục các đơn tại tiệm đã lưu để không bị mất khi chuyển trang
                        getSavedBills().slice().reverse().forEach(function (sb) {
                            var oid = String(sb.orderId);
                            ORDER_ITEMS_MAP[oid] = sb.items || [];
                            var payPill = sb.methodKey === 'payos'
                                ? '<span class="status-pill status-completed">QR · Đã thanh toán</span>'
                                : '<span class="status-pill status-pending">Tiền mặt · Đã thanh toán</span>';
                            var tr = document.createElement('tr');
                            tr.className = 'order-row';
                            tr.setAttribute('data-mode', 'demo');
                            tr.setAttribute('data-search', oid + ' ' + sb.customer + ' ' + sb.phone + ' Mua tại tiệm');
                            tr.setAttribute('data-status', 'completed');
                            tr.innerHTML =
                                '<td class="font-mono fw-semibold nowrap">#DL-' + oid + '</td>' +
                                '<td class="nowrap"><div>' + sb.customer + '</div><div class="font-mono" style="font-size: 0.74rem; color: var(--muted);">' + sb.phone + '</div></td>' +
                                '<td class="addr-cell" title="Mua tại tiệm">Mua tại tiệm</td>' +
                                '<td class="font-mono nowrap" style="font-size: 0.8rem;">' + sb.date + '</td>' +
                                '<td class="font-mono fw-semibold nowrap">' + Number(sb.amount).toLocaleString('vi-VN') + 'đ</td>' +
                                '<td class="nowrap">' + payPill + '</td>' +
                                '<td class="nowrap"><button type="button" class="btn-outline-rect view-order-detail" data-order-id="' + oid + '">Xem món</button></td>' +
                                '<td class="text-end nowrap"><span class="action-cell d-inline-flex gap-1"></span></td>';
                            var tbody = document.getElementById('ordersTableBody');
                            tbody.insertBefore(tr, tbody.firstChild);
                            allRows.unshift(tr);
                            syncDemoRow(tr);
                            bindOrderDetailBtn(tr.querySelector('.view-order-detail'));
                        });
                        updateTabCounts();
                        render();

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

                        function finalizeInStoreOrder(orderData) {
                            deductStockItems(orderData.items);
                            var now = new Date();
                            var pad2 = function (n) { return n < 10 ? '0' + n : String(n); };
                            var datePart = now.getFullYear() + pad2(now.getMonth() + 1) + pad2(now.getDate());
                            var dateStr = pad2(now.getDate()) + '/' + pad2(now.getMonth() + 1) + '/' + now.getFullYear() + ' ' + pad2(now.getHours()) + ':' + pad2(now.getMinutes());
                            var billCode = 'BILL-' + datePart + '-' + orderData.orderId;

                            var saved = getSavedBills();
                            saved.unshift({
                                orderId: orderData.orderId,
                                bill: billCode,
                                date: dateStr,
                                customer: orderData.customer,
                                phone: orderData.phone,
                                address: 'Mua tại tiệm',
                                method: orderData.method === 'payos' ? 'Thanh toán QR' : 'Tiền mặt',
                                methodKey: orderData.method,
                                payStatus: 'Đã thanh toán',
                                amount: orderData.total,
                                items: orderData.items
                            });
                            localStorage.setItem('dolce_admin_bills', JSON.stringify(saved));

                            inStoreCart = [];
                            renderInStoreCart();
                            document.getElementById('isCustomerName').value = '';
                            document.getElementById('isCustomerPhone').value = '';

                            window.location.href = CTX + '/views/admin/bill-detail.jsp?orderId=' + orderData.orderId;
                        }

                        document.getElementById('inStoreOrderForm').addEventListener('submit', function (e) {
                            e.preventDefault();
                            if (inStoreCart.length === 0) {
                                alert('Vui lòng thêm ít nhất 1 món bánh vào đơn.');
                                return;
                            }
                            var oid = String(getNextOrderId());
                            var cname = document.getElementById('isCustomerName').value.trim();
                            var cphone = document.getElementById('isCustomerPhone').value.trim() || '—';
                            var pm = document.getElementById('isPaymentMethod').value;
                            var total = 0;
                            var itemsCopy = inStoreCart.map(function (it) {
                                total += it.qty * it.price;
                                return { name: it.name, opt: it.opt, qty: it.qty, price: it.price };
                            });

                            var orderData = {
                                orderId: oid,
                                customer: cname,
                                phone: cphone,
                                method: pm,
                                total: total,
                                items: itemsCopy
                            };

                            bootstrap.Modal.getInstance(document.getElementById('inStoreOrderModal')).hide();

                            if (pm === 'payos') {
                                pendingQrOrder = orderData;
                                var nowQr = new Date();
                                var p2 = function (n) { return n < 10 ? '0' + n : String(n); };
                                var billPreview = 'BILL-' + nowQr.getFullYear() + p2(nowQr.getMonth() + 1) + p2(nowQr.getDate()) + '-' + oid;
                                document.getElementById('qrModalOrderCode').textContent = billPreview;
                                document.getElementById('qrModalCustomer').textContent = cname;
                                document.getElementById('qrModalAmount').textContent = total.toLocaleString('vi-VN') + 'đ';
                                document.getElementById('qrModalNote').textContent = 'DL' + oid;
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
                </script> --%>
            </body>

            </html>