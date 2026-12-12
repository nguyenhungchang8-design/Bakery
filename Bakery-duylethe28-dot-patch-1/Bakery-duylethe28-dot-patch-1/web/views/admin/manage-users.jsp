<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%-- Mở thẳng file JSP (chưa có dữ liệu) thì chuyển qua servlet để lấy dữ liệu từ DB --%>
<c:if test="${empty requestScope.adminLoaded}">
    <c:redirect url="/admin/users" />
</c:if>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Quản lý khách hàng — Dolce Lemaire Admin</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/bootstrap/bootstrap.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/common/base.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/admin/admin.css">
</head>
<body>
    <div class="container-fluid">
        <div class="row">
            <jsp:include page="/views/layout/admin-sidebar.jsp">
                <jsp:param name="activeMenu" value="users" />
            </jsp:include>

            <main class="col-md-9 col-lg-10 px-4 py-4">
                <div class="d-flex flex-wrap justify-content-between align-items-end pb-3 mb-4 border-bottom" style="border-color: var(--line) !important;">
                    <div>
                        <p class="font-mono text-uppercase mb-1" style="font-size: 0.76rem; color: var(--muted);">Quản trị hệ thống</p>
                        <h1 class="h3 fw-bold mb-0">Quản lý khách hàng</h1>
                    </div>
                    <div class="d-flex flex-wrap gap-2 mt-2 mt-md-0">
                        <input type="text" id="userSearch" class="form-control form-control-mono" style="width: 240px;" placeholder="Tìm tên / email / SĐT...">
                        <select id="roleFilter" class="form-select form-select-mono" style="width: 180px;">
                            <option value="all">Tất cả vai trò</option>
                            <option value="user">Khách hàng</option>
                            <option value="admin">Quản trị viên</option>
                        </select>
                    </div>
                </div>

                <div class="editorial-card">
                    <div class="table-responsive">
                        <table class="table table-borderless table-editorial mb-0">
                            <thead>
                                <tr>
                                    <th>ID</th>
                                    <th>Họ tên</th>
                                    <th>Email</th>
                                    <th>Số điện thoại</th>
                                    <th>Địa chỉ</th>
                                    <th>Vai trò</th>
                                    <th>Trạng thái</th>
                                    <th>Ngày tham gia</th>
                                    <th class="text-end">Thao tác</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:choose>
                                    <c:when test="${not empty requestScope.users}">
                                        <c:forEach var="u" items="${requestScope.users}">
                                            <tr class="user-row"
                                                data-search="${u.fullName} ${u.email} ${u.phone}"
                                                data-role="${u.role}">
                                                <td class="font-mono">#${u.userId}</td>
                                                <td class="fw-semibold">${u.fullName}</td>
                                                <td class="font-mono" style="font-size: 0.85rem;">${u.email}</td>
                                                <td class="font-mono" style="font-size: 0.85rem;">${empty u.phone ? '—' : u.phone}</td>
                                                <td style="max-width: 240px;">${empty u.address ? '—' : u.address}</td>
                                                <td>
                                                    <span class="role-badge ${u.role == 'admin' ? 'role-admin' : 'role-user'}">
                                                        ${u.role}
                                                    </span>
                                                </td>
                                                <td>
                                                    <span class="role-badge">Hoạt động</span>
                                                </td>
                                                <td class="font-mono" style="font-size: 0.84rem;">
                                                    <fmt:formatDate value="${u.createdAt}" pattern="dd/MM/yyyy" />
                                                </td>
                                                <td class="text-end">
                                                    <span class="font-mono text-muted" style="font-size: 0.78rem;">—</span>
                                                </td>
                                            </tr>
                                        </c:forEach>
                                    </c:when>
                                </c:choose>
                            </tbody>
                        </table>
                    </div>

                    <div id="emptyUsersMsg" class="text-center py-4 font-mono d-none" style="color: var(--muted); font-size: 0.88rem;">
                        Không tìm thấy khách hàng nào phù hợp.
                    </div>

                    <div class="d-flex flex-wrap justify-content-between align-items-center pt-3 mt-3 border-top" style="border-color: var(--line) !important;">
                        <div id="usersPaginationInfo" class="font-mono" style="font-size: 0.82rem; color: var(--muted);"></div>
                        <div id="usersPaginationControls" class="d-flex gap-1"></div>
                    </div>
                </div>
            </main>
        </div>
    </div>

    <script src="${pageContext.request.contextPath}/assets/bootstrap/bootstrap.bundle.min.js"></script>
    <script src="${pageContext.request.contextPath}/assets/js/common/utils.js"></script>
    <script src="${pageContext.request.contextPath}/assets/js/admin/admin-common.js"></script>
    <script>
        (function () {
            var searchInput = document.getElementById('userSearch');
            var roleFilter = document.getElementById('roleFilter');

            var pager = BakeryAdmin.initTablePagination({
                pageSize: 10,
                rowSelector: '.user-row',
                emptyMsgId: 'emptyUsersMsg',
                infoId: 'usersPaginationInfo',
                controlsId: 'usersPaginationControls',
                noun: 'tài khoản',
                filterFn: function (row) {
                    var q = (searchInput.value || '').trim().toLowerCase();
                    var rl = roleFilter.value;
                    var text = (row.getAttribute('data-search') || '').toLowerCase();
                    var rowRl = row.getAttribute('data-role') || '';
                    return (!q || text.indexOf(q) !== -1) && (rl === 'all' || rowRl === rl);
                }
            });

            searchInput.addEventListener('input', pager.resetAndRender);
            roleFilter.addEventListener('change', pager.resetAndRender);

            document.querySelectorAll('.toggle-lock-btn').forEach(function (btn) {
                btn.addEventListener('click', function () {
                    var row = btn.closest('tr');
                    var statusCell = row.querySelector('.user-status-cell');
                    var isLocked = btn.textContent.trim() === 'Mở khóa';
                    if (isLocked) {
                        btn.textContent = 'Khóa';
                        if (statusCell) {
                            statusCell.innerHTML = '<span class="role-badge" style="background: #e3efe6; border-color: #7dad87; color: #1f542b;">Hoạt động</span>';
                        }
                    } else {
                        btn.textContent = 'Mở khóa';
                        if (statusCell) {
                            statusCell.innerHTML = '<span class="role-badge" style="background: #f6e2e2; border-color: #c98a8a; color: #7d2323;">Đã khóa</span>';
                        }
                    }
                });
            });

            pager.render();
        })();
    </script>
</body>
</html>
