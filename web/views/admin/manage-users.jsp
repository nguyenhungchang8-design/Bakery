<%@page contentType="text/html" pageEncoding="UTF-8" %>
    <%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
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
                            <div class="d-flex flex-wrap justify-content-between align-items-end pb-3 mb-4 border-bottom"
                                style="border-color: var(--line) !important;">
                                <div>
                                    <p class="font-mono text-uppercase mb-1"
                                        style="font-size: 0.76rem; color: var(--muted);">Quản trị hệ thống</p>
                                    <h1 class="h3 fw-bold mb-0">Quản lý khách hàng</h1>
                                </div>
                                <div class="d-flex flex-wrap gap-2 mt-2 mt-md-0">
                                    <%-- // <input type="text" id="userSearch" class="form-control form-control-mono"
                                        style="width: 240px;" placeholder="Tìm tên / email / SĐT..."> --%>
                                        <input type="text" id="userSearch" name="q"
                                            value="<c:out value='${requestScope.keyword}' />"
                                            class="form-control form-control-mono" style="width: 240px;"
                                            placeholder="Tìm tên / email / SĐT...">
                                        <select id="roleFilter" class="form-select form-select-mono"
                                            style="width: 180px;">
                                            <option value="all">Tất cả vai trò</option>
                                            <option value="user">Khách hàng</option>
                                            <option value="admin">Quản trị viên</option>
                                        </select>
                                </div>
                            </div>

                            <c:if test="${not empty sessionScope.flashSuccess}">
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
                            </c:if>

                            <div class="editorial-card">
                                <div class="table-responsive">
                                    <table class="table table-borderless table-editorial mb-0">
                                        <thead>
                                            <tr>
                                                <th>ID</th>
                                                <th>Họ tên</th>
                                                <th>Email</th>
                                                <th>Số điện thoại</th>
                                                <%-- // <th>Địa chỉ</th> --%>
                                                    <th>Số đơn hàng</th>
                                                    <th>Vai trò</th>
                                                    <th>Trạng thái</th>
                                                    <%-- // <th>Số đơn hàng</th> --%>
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
                                                            <%-- // <td class="font-mono">#${u.userId}</td> --%>
                                                                <td class="font-mono">#${u.id}</td>
                                                                <td class="fw-semibold">${u.fullName}</td>
                                                                <td class="font-mono" style="font-size: 0.85rem;">
                                                                    ${u.email}</td>
                                                                <td class="font-mono" style="font-size: 0.85rem;">
                                                                    ${empty u.phone ? '—' : u.phone}</td>
                                                                <%-- // <td style="max-width: 240px;">${empty u.address
                                                                    ? '—' : u.address}</td> --%>
                                                                    <td class="font-mono" style="max-width: 240px;">
                                                                        ${u.orderCount} đơn</td>
                                                                    <td>
                                                                        <span
                                                                            class="role-badge ${u.role == 'admin' ? 'role-admin' : 'role-user'}">
                                                                            ${u.role}
                                                                        </span>
                                                                    </td>
                                                                    <td class="user-status-cell">
                                                                        <%-- // <span class="role-badge"
                                                                            style="background: #e3efe6; border-color: #7dad87; color: #1f542b;">Hoạt
                                                                            động</span> --%>
                                                                        <c:choose>
                                                                            <c:when test="${u.active}">
                                                                                <span class="role-badge"
                                                                                    style="background: #e3efe6; border-color: #7dad87; color: #1f542b;">Hoạt động</span>
                                                                            </c:when>
                                                                            <c:otherwise>
                                                                                <span class="role-badge"
                                                                                    style="background: #f6e2e2; border-color: #c98a8a; color: #7d2323;">Đã khóa</span>
                                                                            </c:otherwise>
                                                                        </c:choose>
                                                                    </td>
                                                                    <td class="font-mono" style="font-size: 0.84rem;">
                                                                        <fmt:formatDate value="${u.createdAt}"
                                                                            pattern="dd/MM/yyyy" />
                                                                    </td>
                                                                    <td class="text-end">
                                                                        <c:choose>
                                                                            <c:when test="${u.role != 'admin'}">
                                                                                <%-- // <button type="button"
                                                                                    class="btn btn-sm btn-outline-dark rounded-0 font-mono toggle-lock-btn"
                                                                                    style="font-size: 0.76rem;">Khóa</button>
                                                                                    --%>
                                                                                    <form
                                                                                        action="${pageContext.request.contextPath}/admin/users"
                                                                                        method="post" class="d-inline">
                                                                                        <input type="hidden"
                                                                                            name="userId"
                                                                                            value="${u.id}">
                                                                                        <%-- // <button type="submit"
                                                                                            class="btn btn-sm btn-outline-dark rounded-0 font-mono"
                                                                                            style="font-size: 0.76rem;">Khóa</button> --%>
                                                                                        <button type="submit"
                                                                                            class="btn btn-sm btn-outline-dark rounded-0 font-mono"
                                                                                            style="font-size: 0.76rem;">${u.active ? 'Khóa' : 'Mở khóa'}</button>
                                                                                    </form>
                                                                            </c:when>
                                                                            <c:otherwise>
                                                                                <span class="font-mono text-muted"
                                                                                    style="font-size: 0.78rem;">Mặc
                                                                                    định</span>
                                                                            </c:otherwise>
                                                                        </c:choose>
                                                                    </td>
                                                        </tr>
                                                    </c:forEach>
                                                </c:when>
                                                <c:when test="${requestScope.users != null}">
                                                </c:when>
                                                <c:otherwise>
                                                    <tr class="user-row"
                                                        data-search="Quản trị Dolce Lemaire admin@dolcelemaire.vn 0909000111"
                                                        data-role="admin">
                                                        <td class="font-mono">#1</td>
                                                        <td class="fw-semibold">Quản trị Dolce Lemaire</td>
                                                        <td class="font-mono" style="font-size: 0.85rem;">
                                                            admin@dolcelemaire.vn</td>
                                                        <td class="font-mono" style="font-size: 0.85rem;">0909000111
                                                        </td>
                                                        <td>12 Nguyễn Huệ, Q.1, TP.HCM</td>
                                                        <td><span class="role-badge role-admin">admin</span></td>
                                                        <td><span class="role-badge"
                                                                style="background: #e3efe6; border-color: #7dad87; color: #1f542b;">Hoạt
                                                                động</span></td>
                                                        <td class="font-mono" style="font-size: 0.84rem;">01/11/2026
                                                        </td>
                                                        <td class="text-end font-mono text-muted"
                                                            style="font-size: 0.78rem;">Mặc định</td>
                                                    </tr>
                                                    <tr class="user-row"
                                                        data-search="Nguyễn Minh Anh minhanh@gmail.com 0901234567"
                                                        data-role="user">
                                                        <td class="font-mono">#2</td>
                                                        <td class="fw-semibold">Nguyễn Minh Anh</td>
                                                        <td class="font-mono" style="font-size: 0.85rem;">
                                                            minhanh@gmail.com</td>
                                                        <td class="font-mono" style="font-size: 0.85rem;">0901234567
                                                        </td>
                                                        <td>45 Lê Lợi, Q.1, TP.HCM</td>
                                                        <td><span class="role-badge role-user">user</span></td>
                                                        <td class="user-status-cell"><span class="role-badge"
                                                                style="background: #e3efe6; border-color: #7dad87; color: #1f542b;">Hoạt
                                                                động</span></td>
                                                        <td class="font-mono" style="font-size: 0.84rem;">15/11/2026
                                                        </td>
                                                        <td class="text-end"><button type="button"
                                                                class="btn btn-sm btn-outline-dark rounded-0 font-mono toggle-lock-btn"
                                                                style="font-size: 0.76rem;">Khóa</button></td>
                                                    </tr>
                                                    <tr class="user-row"
                                                        data-search="Trần Thảo Vy thaovy@gmail.com 0912345678"
                                                        data-role="user">
                                                        <td class="font-mono">#3</td>
                                                        <td class="fw-semibold">Trần Thảo Vy</td>
                                                        <td class="font-mono" style="font-size: 0.85rem;">
                                                            thaovy@gmail.com</td>
                                                        <td class="font-mono" style="font-size: 0.85rem;">0912345678
                                                        </td>
                                                        <td>88 Pasteur, Q.3, TP.HCM</td>
                                                        <td><span class="role-badge role-user">user</span></td>
                                                        <td class="user-status-cell"><span class="role-badge"
                                                                style="background: #e3efe6; border-color: #7dad87; color: #1f542b;">Hoạt
                                                                động</span></td>
                                                        <td class="font-mono" style="font-size: 0.84rem;">20/11/2026
                                                        </td>
                                                        <td class="text-end"><button type="button"
                                                                class="btn btn-sm btn-outline-dark rounded-0 font-mono toggle-lock-btn"
                                                                style="font-size: 0.76rem;">Khóa</button></td>
                                                    </tr>
                                                    <tr class="user-row"
                                                        data-search="Lê Hoàng Nam hoangnam@gmail.com 0933456789"
                                                        data-role="user">
                                                        <td class="font-mono">#4</td>
                                                        <td class="fw-semibold">Lê Hoàng Nam</td>
                                                        <td class="font-mono" style="font-size: 0.85rem;">
                                                            hoangnam@gmail.com</td>
                                                        <td class="font-mono" style="font-size: 0.85rem;">0933456789
                                                        </td>
                                                        <td>102 Hai Bà Trưng, Q.1, TP.HCM</td>
                                                        <td><span class="role-badge role-user">user</span></td>
                                                        <td class="user-status-cell"><span class="role-badge"
                                                                style="background: #e3efe6; border-color: #7dad87; color: #1f542b;">Hoạt
                                                                động</span></td>
                                                        <td class="font-mono" style="font-size: 0.84rem;">25/11/2026
                                                        </td>
                                                        <td class="text-end"><button type="button"
                                                                class="btn btn-sm btn-outline-dark rounded-0 font-mono toggle-lock-btn"
                                                                style="font-size: 0.76rem;">Khóa</button></td>
                                                    </tr>
                                                    <tr class="user-row"
                                                        data-search="Phạm Gia Hân giahan@gmail.com 0944567890"
                                                        data-role="user">
                                                        <td class="font-mono">#5</td>
                                                        <td class="fw-semibold">Phạm Gia Hân</td>
                                                        <td class="font-mono" style="font-size: 0.85rem;">
                                                            giahan@gmail.com</td>
                                                        <td class="font-mono" style="font-size: 0.85rem;">0944567890
                                                        </td>
                                                        <td>19 Thảo Điền, TP. Thủ Đức</td>
                                                        <td><span class="role-badge role-user">user</span></td>
                                                        <td class="user-status-cell"><span class="role-badge"
                                                                style="background: #e3efe6; border-color: #7dad87; color: #1f542b;">Hoạt
                                                                động</span></td>
                                                        <td class="font-mono" style="font-size: 0.84rem;">01/12/2026
                                                        </td>
                                                        <td class="text-end"><button type="button"
                                                                class="btn btn-sm btn-outline-dark rounded-0 font-mono toggle-lock-btn"
                                                                style="font-size: 0.76rem;">Khóa</button></td>
                                                    </tr>
                                                    <tr class="user-row"
                                                        data-search="Võ Khánh Linh khanhlinh@gmail.com 0977665544"
                                                        data-role="user">
                                                        <td class="font-mono">#6</td>
                                                        <td class="fw-semibold">Võ Khánh Linh</td>
                                                        <td class="font-mono" style="font-size: 0.85rem;">
                                                            khanhlinh@gmail.com</td>
                                                        <td class="font-mono" style="font-size: 0.85rem;">0977665544
                                                        </td>
                                                        <td>77 Nguyễn Thị Minh Khai, Q.3, TP.HCM</td>
                                                        <td><span class="role-badge role-user">user</span></td>
                                                        <td class="user-status-cell"><span class="role-badge"
                                                                style="background: #e3efe6; border-color: #7dad87; color: #1f542b;">Hoạt
                                                                động</span></td>
                                                        <td class="font-mono" style="font-size: 0.84rem;">05/12/2026
                                                        </td>
                                                        <td class="text-end"><button type="button"
                                                                class="btn btn-sm btn-outline-dark rounded-0 font-mono toggle-lock-btn"
                                                                style="font-size: 0.76rem;">Khóa</button></td>
                                                    </tr>
                                                </c:otherwise>
                                            </c:choose>
                                        </tbody>
                                    </table>
                                </div>

                                <div id="emptyUsersMsg" class="text-center py-4 font-mono d-none"
                                    style="color: var(--muted); font-size: 0.88rem;">
                                    Không tìm thấy khách hàng nào phù hợp.
                                </div>

                                <div class="d-flex flex-wrap justify-content-between align-items-center pt-3 mt-3 border-top"
                                    style="border-color: var(--line) !important;">
                                    <div id="usersPaginationInfo" class="font-mono"
                                        style="font-size: 0.82rem; color: var(--muted);"></div>
                                    <div id="usersPaginationControls" class="d-flex gap-1"></div>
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