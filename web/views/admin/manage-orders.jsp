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

            <main id="adminOrdersPage" data-ctx="${pageContext.request.contextPath}" class="col-md-9 col-lg-10 px-4 py-4">
                <div class="d-flex flex-wrap justify-content-between align-items-end pb-3 mb-4 border-bottom" style="border-color: var(--line) !important;">
                    <div>
                        <p class="font-mono text-uppercase mb-1" style="font-size: 0.76rem; color: var(--muted);">Quản trị hệ thống</p>
                        <h1 class="h3 fw-bold mb-0">Quản lý đơn hàng &amp; giao nhận</h1>
                    </div>
                    <div class="d-flex flex-wrap gap-2 mt-2 mt-md-0">
                        <input type="text" id="orderSearch" class="form-control form-control-mono" style="width: 240px;" placeholder="Tìm mã đơn / khách hàng / SĐT...">
                        <button type="button" class="btn-dark-rect" data-bs-toggle="modal" data-bs-target="#inStoreOrderModal">+ Tạo đơn tại tiệm</button>
                    </div>
                </div>

                <c:if test="${not empty sessionScope.flashSuccess}">
                    <div class="alert rounded-0 font-mono mb-4" style="background: #e3efe6; border: 1px solid #7dad87; color: #1f542b; font-size: 0.85rem;">
                        <c:out value="${sessionScope.flashSuccess}" />
                    </div>
                    <c:remove var="flashSuccess" scope="session" />
                </c:if>
                <c:if test="${not empty sessionScope.flashError}">
                    <div class="alert rounded-0 font-mono mb-4" style="background: #f6e2e2; border: 1px solid #c98a8a; color: #7d2323; font-size: 0.85rem;">
                        <c:out value="${sessionScope.flashError}" />
                    </div>
                    <c:remove var="flashError" scope="session" />
                </c:if>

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
                                <c:forEach var="o" items="${requestScope.orders}">
                                    <tr class="order-row"
                                        data-search="${o.id} ${o.customerName} ${o.customerPhone} ${o.shippingAddress}"
                                        data-status="${o.status}">
                                        <td class="font-mono fw-semibold nowrap">#DL-${o.id}</td>
                                        <td class="nowrap">
                                            <div><c:out value="${o.customerName}" /></div>
                                            <div class="font-mono" style="font-size: 0.74rem; color: var(--muted);"><c:out value="${empty o.customerPhone ? '—' : o.customerPhone}" /></div>
                                        </td>
                                        <td class="addr-cell" title="${o.shippingAddress}"><c:out value="${o.shippingAddress}" /></td>
                                        <td class="font-mono nowrap" style="font-size: 0.8rem;">
                                            <fmt:formatDate value="${o.createdAt}" pattern="dd/MM/yyyy HH:mm" />
                                        </td>
                                        <td class="font-mono fw-semibold nowrap">
                                            <fmt:formatNumber value="${o.totalAmount}" type="number" maxFractionDigits="0" />đ
                                        </td>
                                        <td class="nowrap">
                                            <c:choose>
                                                <c:when test="${o.paymentMethod == 'payos'}">
                                                    <span class="status-pill ${o.paymentStatus == 'paid' ? 'status-completed' : 'status-pending'}">
                                                        QR · ${o.paymentStatus == 'paid' ? 'Đã thanh toán' : 'Chưa thanh toán'}
                                                    </span>
                                                </c:when>
                                                <c:otherwise>
                                                    <span class="status-pill ${o.paymentStatus == 'paid' ? 'status-completed' : 'status-pending'}">
                                                        Tiền mặt · ${o.paymentStatus == 'paid' ? 'Đã thanh toán' : 'Thu sau'}
                                                    </span>
                                                </c:otherwise>
                                            </c:choose>
                                        </td>
                                        <td class="nowrap">
                                            <button type="button" class="btn-outline-rect view-order-detail" data-order-id="${o.id}">Xem món</button>
                                        </td>
                                        <td class="text-end nowrap">
                                            <div class="d-inline-flex align-items-center gap-1">
                                                <c:choose>
                                                    <c:when test="${o.status == 'pending'}">
                                                        <form action="${pageContext.request.contextPath}/admin/orders" method="post" class="d-inline">
                                                            <input type="hidden" name="action" value="updateStatus">
                                                            <input type="hidden" name="orderId" value="${o.id}">
                                                            <input type="hidden" name="status" value="confirmed">
                                                            <button type="submit" class="btn-dark-rect">Xác nhận</button>
                                                        </form>
                                                        <form action="${pageContext.request.contextPath}/admin/orders" method="post" class="d-inline"
                                                              onsubmit="return confirm('Hủy đơn hàng #DL-${o.id}?');">
                                                            <input type="hidden" name="action" value="updateStatus">
                                                            <input type="hidden" name="orderId" value="${o.id}">
                                                            <input type="hidden" name="status" value="cancelled">
                                                            <button type="submit" class="btn-danger-rect">Hủy</button>
                                                        </form>
                                                    </c:when>
                                                    <c:when test="${o.status == 'confirmed'}">
                                                        <form action="${pageContext.request.contextPath}/admin/orders" method="post" class="d-inline">
                                                            <input type="hidden" name="action" value="updateStatus">
                                                            <input type="hidden" name="orderId" value="${o.id}">
                                                            <input type="hidden" name="status" value="shipping">
                                                            <button type="submit" class="btn-dark-rect">Giao hàng</button>
                                                        </form>
                                                        <form action="${pageContext.request.contextPath}/admin/orders" method="post" class="d-inline"
                                                              onsubmit="return confirm('Hủy đơn hàng #DL-${o.id}?');">
                                                            <input type="hidden" name="action" value="updateStatus">
                                                            <input type="hidden" name="orderId" value="${o.id}">
                                                            <input type="hidden" name="status" value="cancelled">
                                                            <button type="submit" class="btn-danger-rect">Hủy</button>
                                                        </form>
                                                    </c:when>
                                                    <c:when test="${o.status == 'shipping'}">
                                                        <form action="${pageContext.request.contextPath}/admin/orders" method="post" class="d-inline">
                                                            <input type="hidden" name="action" value="updateStatus">
                                                            <input type="hidden" name="orderId" value="${o.id}">
                                                            <input type="hidden" name="status" value="completed">
                                                            <button type="submit" class="btn-dark-rect">Hoàn thành</button>
                                                        </form>
                                                    </c:when>
                                                    <c:when test="${o.status == 'completed'}">
                                                        <a href="${pageContext.request.contextPath}/admin/bills?orderId=${o.id}" class="btn-outline-rect">Xem Bill</a>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <span class="font-mono" style="font-size: 0.76rem; color: var(--muted);">Đã đóng</span>
                                                    </c:otherwise>
                                                </c:choose>
                                            </div>
                                        </td>
                                    </tr>
                                </c:forEach>
                            </tbody>
                        </table>
                    </div>

                    <div id="emptyOrdersMsg" class="text-center py-4 font-mono d-none" style="color: var(--muted); font-size: 0.88rem;">
                        Không có đơn hàng nào trong trạng thái này.
                    </div>

                    <div class="d-flex flex-wrap justify-content-between align-items-center pt-3 mt-3 border-top" style="border-color: var(--line) !important;">
                        <div id="ordersPaginationInfo" class="font-mono" style="font-size: 0.82rem; color: var(--muted);"></div>
                        <div id="ordersPaginationControls" class="d-flex gap-1"></div>
                    </div>
                </div>
            </main>
        </div>
    </div>

    <!-- Modal tạo đơn mua tại tiệm (lưu trực tiếp xuống DB qua AdminOrderController) -->
    <div class="modal fade" id="inStoreOrderModal" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content rounded-0 border" style="background: #f4efe6; border-color: #cfc6b8 !important;">
                <div class="modal-header border-bottom" style="border-color: #cfc6b8 !important;">
                    <h5 class="modal-title fw-bold font-mono">Tạo đơn bán tại tiệm</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <form action="${pageContext.request.contextPath}/admin/orders" method="post">
                    <input type="hidden" name="action" value="createPos">
                    <div class="modal-body font-mono small">
                        <div class="mb-3">
                            <label class="form-label mb-1">Sản phẩm</label>
                            <select id="isProductSelect" name="productId" class="form-select form-select-sm form-control-mono" required>
                                <c:forEach var="p" items="${requestScope.posProducts}">
                                    <option value="${p.id}"
                                            data-price="${p.price}"
                                            data-stock="${p.stock}"
                                            data-options="${p.options}">
                                        ${p.name} (Kho: ${p.stock} · <fmt:formatNumber value="${p.price}" type="number" maxFractionDigits="0" />đ)
                                    </option>
                                </c:forEach>
                            </select>
                        </div>
                        <div class="row g-2 mb-3">
                            <div class="col-7">
                                <label class="form-label mb-1">Tùy chọn</label>
                                <select id="isOptionSelect" name="selectedOption" class="form-select form-select-sm form-control-mono"></select>
                            </div>
                            <div class="col-5">
                                <label class="form-label mb-1">Số lượng</label>
                                <input type="number" name="quantity" class="form-control form-control-sm form-control-mono" value="1" min="1" required>
                            </div>
                        </div>
                        <div class="row g-2 mb-3">
                            <div class="col-7">
                                <label class="form-label mb-1">Phương thức thanh toán</label>
                                <select name="paymentMethod" class="form-select form-select-sm form-control-mono">
                                    <option value="cash">Tiền mặt</option>
                                    <option value="payos">Thanh toán QR (PayOS)</option>
                                </select>
                            </div>
                            <div class="col-5 d-flex align-items-end pb-1">
                                <div class="form-check">
                                    <input class="form-check-input" type="checkbox" name="markPaidNow" value="true" id="markPaidNow" checked>
                                    <label class="form-check-label" for="markPaidNow">Đã thu tiền</label>
                                </div>
                            </div>
                        </div>
                        <div class="mb-0">
                            <label class="form-label mb-1">Ghi chú đơn tại tiệm</label>
                            <input type="text" name="note" class="form-control form-control-sm form-control-mono" placeholder="VD: Khách mua trực tiếp tại quầy...">
                        </div>
                    </div>
                    <div class="modal-footer justify-content-center gap-2 border-top" style="border-color: #cfc6b8 !important;">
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
            <div class="modal-content rounded-0 border" style="background: #f4efe6; border-color: #cfc6b8 !important;">
                <div class="modal-header border-bottom" style="border-color: #cfc6b8 !important;">
                    <h5 class="modal-title fw-bold font-mono" id="orderDetailTitle">Chi tiết đơn hàng</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <div class="modal-body font-mono small">
                    <div class="mb-3" id="orderDetailMeta"></div>
                    <div class="table-responsive border" style="border-color: #cfc6b8 !important; background: #ece5d8;">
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

    <script src="${pageContext.request.contextPath}/assets/bootstrap/bootstrap.bundle.min.js"></script>
    <script src="${pageContext.request.contextPath}/assets/js/common/utils.js"></script>
    <script src="${pageContext.request.contextPath}/assets/js/admin/admin-pages.js"></script>
</body>
</html>
