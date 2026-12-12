<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Quản lý đánh giá — Dolce Lemaire Admin</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/bootstrap/bootstrap.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/common/base.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/admin/admin.css">
</head>
<body>
    <div class="container-fluid">
        <div class="row">
            <jsp:include page="/views/layout/admin-sidebar.jsp">
                <jsp:param name="activeMenu" value="reviews" />
            </jsp:include>

            <main class="col-md-9 col-lg-10 px-4 py-4">
                <div class="d-flex flex-wrap justify-content-between align-items-end pb-3 mb-4 border-bottom" style="border-color: var(--line) !important;">
                    <div>
                        <p class="font-mono text-uppercase mb-1" style="font-size: 0.76rem; color: var(--muted);">Quản trị hệ thống</p>
                        <h1 class="h3 fw-bold mb-0">Quản lý đánh giá sản phẩm</h1>
                    </div>
                    <div class="d-flex flex-wrap gap-2 mt-2 mt-md-0">
                        <input type="text" id="reviewSearch" class="form-control form-control-mono" style="width: 230px;" placeholder="Tìm sản phẩm / khách hàng...">
                        <select id="ratingFilter" class="form-select form-select-mono" style="width: 150px;">
                            <option value="all">Tất cả sao</option>
                            <option value="5">5 sao</option>
                            <option value="4">4 sao</option>
                            <option value="3">3 sao</option>
                            <option value="2">2 sao</option>
                            <option value="1">1 sao</option>
                        </select>
                        <select id="visibilityFilter" class="form-select form-select-mono" style="width: 185px;">
                            <option value="all">Tất cả hiển thị</option>
                            <option value="true">Đang hiển thị</option>
                            <option value="false">Đang ẩn</option>
                        </select>
                    </div>
                </div>

                <c:if test="${not empty sessionScope.adminMessage}">
                    <div class="alert rounded-0 font-mono mb-4" style="background: #e3efe6; border: 1px solid #7dad87; color: #1f542b; font-size: 0.85rem;">
                        ${sessionScope.adminMessage}
                    </div>
                    <c:remove var="adminMessage" scope="session" />
                </c:if>

                <div class="editorial-card">
                    <div class="table-responsive">
                        <table class="table table-borderless table-editorial mb-0">
                            <thead>
                                <tr>
                                    <th>Sản phẩm</th>
                                    <th>Khách hàng</th>
                                    <th>Đánh giá</th>
                                    <th>Nội dung</th>
                                    <th>Ngày tạo</th>
                                    <th>Hiển thị</th>
                                    <th class="text-end">Thao tác</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:forEach var="r" items="${requestScope.reviews}">
                                    <tr class="review-row"
                                        data-search="${r.productName} ${r.userName} ${r.comment}"
                                        data-rating="${r.rating}"
                                        data-visible="${r.visible}">
                                        <td class="fw-semibold">${r.productName}</td>
                                        <td>${r.userName}</td>
                                        <td class="font-mono">${r.rating}/5 ★</td>
                                        <td style="max-width: 320px;">${r.comment}</td>
                                        <td class="font-mono" style="font-size: 0.84rem;">
                                            <fmt:formatDate value="${r.createdAt}" pattern="dd/MM/yyyy" />
                                        </td>
                                        <td>
                                            <span class="vis-badge ${r.visible ? 'vis-on' : 'vis-off'}">
                                                ${r.visible ? 'Đang hiện' : 'Đã ẩn'}
                                            </span>
                                        </td>
                                        <td class="text-end">
                                            <div class="d-inline-flex gap-1">
                                                <form action="${pageContext.request.contextPath}/admin/reviews" method="post" class="d-inline">
                                                    <input type="hidden" name="action" value="toggle">
                                                    <input type="hidden" name="reviewId" value="${r.id}">
                                                    <input type="hidden" name="visible" value="${r.visible ? '0' : '1'}">
                                                    <button type="submit" class="btn-outline-rect">
                                                        ${r.visible ? 'Ẩn' : 'Hiện'}
                                                    </button>
                                                </form>
                                                <form action="${pageContext.request.contextPath}/admin/reviews" method="post" class="d-inline"
                                                      onsubmit="return confirm('Xóa vĩnh viễn đánh giá này?');">
                                                    <input type="hidden" name="action" value="delete">
                                                    <input type="hidden" name="reviewId" value="${r.id}">
                                                    <button type="submit" class="btn-danger-rect">Xóa</button>
                                                </form>
                                            </div>
                                        </td>
                                    </tr>
                                </c:forEach>
                            </tbody>
                        </table>
                    </div>

                    <div id="emptyReviewsMsg" class="text-center py-4 font-mono d-none" style="color: var(--muted); font-size: 0.88rem;">
                        Không tìm thấy đánh giá nào phù hợp.
                    </div>

                    <div class="d-flex flex-wrap justify-content-between align-items-center pt-3 mt-3 border-top" style="border-color: var(--line) !important;">
                        <div id="reviewsPaginationInfo" class="font-mono" style="font-size: 0.82rem; color: var(--muted);"></div>
                        <div id="reviewsPaginationControls" class="d-flex gap-1"></div>
                    </div>
                </div>
            </main>
        </div>
    </div>

    <script src="${pageContext.request.contextPath}/assets/bootstrap/bootstrap.bundle.min.js"></script>
    <script src="${pageContext.request.contextPath}/assets/js/common/utils.js"></script>
    <script src="${pageContext.request.contextPath}/assets/js/admin/admin-common.js"></script>
    <script src="${pageContext.request.contextPath}/assets/js/admin/admin-pages.js"></script>
</body>
</html>
