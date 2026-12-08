<%@ page contentType="text/html" pageEncoding="UTF-8" %>
<!-- Sidebar dùng chung cho khu vực Admin -->
<aside class="col-lg-2 border-end py-4 px-3 admin-sidebar-sticky d-flex flex-column" style="background: #f0ede6; border-color: #dcd6ca !important;">
    <a href="${pageContext.request.contextPath}/index.jsp" class="d-block fw-bold fs-5 text-dark text-decoration-none mb-1" style="letter-spacing: -0.04em;">
        Dolce <i>L</i>emaire
    </a>
    <div class="font-mono small text-muted pb-3 mb-3 border-bottom" style="border-color: #cfc6b8 !important;">
        ADMIN PANEL
    </div>

    <ul class="nav flex-column font-mono small gap-1">
        <li class="nav-item">
            <a class="nav-link px-2 py-2 ${param.activeMenu eq 'dashboard' ? 'bg-dark text-white fw-bold' : 'text-dark'}"
               href="${pageContext.request.contextPath}/views/admin/dashboard.jsp">Tổng quan</a>
        </li>
        <li class="nav-item">
            <a class="nav-link px-2 py-2 ${param.activeMenu eq 'products' ? 'bg-dark text-white fw-bold' : 'text-dark'}"
               href="${pageContext.request.contextPath}/views/admin/manage-products.jsp">Sản phẩm &amp; Danh mục</a>
        </li>
        <li class="nav-item">
            <a class="nav-link px-2 py-2 ${param.activeMenu eq 'orders' ? 'bg-dark text-white fw-bold' : 'text-dark'}"
               href="${pageContext.request.contextPath}/views/admin/manage-orders.jsp">Đơn hàng</a>
        </li>
        <li class="nav-item">
            <a class="nav-link px-2 py-2 ${param.activeMenu eq 'bills' ? 'bg-dark text-white fw-bold' : 'text-dark'}"
               href="${pageContext.request.contextPath}/views/admin/manage-bills.jsp">Hóa đơn</a>
        </li>
        <li class="nav-item">
            <a class="nav-link px-2 py-2 ${param.activeMenu eq 'reviews' ? 'bg-dark text-white fw-bold' : 'text-dark'}"
               href="${pageContext.request.contextPath}/views/admin/manage-reviews.jsp">Đánh giá</a>
        </li>
        <li class="nav-item">
            <a class="nav-link px-2 py-2 ${param.activeMenu eq 'users' ? 'bg-dark text-white fw-bold' : 'text-dark'}"
               href="${pageContext.request.contextPath}/views/admin/manage-users.jsp">Khách hàng</a>
        </li>
    </ul>

    <div class="border-top mt-auto pt-3 font-mono small" style="border-color: #cfc6b8 !important;">
        <a href="${pageContext.request.contextPath}/index.jsp" class="d-block text-dark text-decoration-none mb-2">&larr; Xem cửa hàng</a>
        <a href="${pageContext.request.contextPath}/logout" class="d-inline-flex align-items-center gap-2 fw-bold text-decoration-none" style="color: #b42318;">
            <svg xmlns="http://www.w3.org/2000/svg" width="15" height="15" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" viewBox="0 0 24 24" aria-hidden="true">
                <path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4"/>
                <polyline points="16 17 21 12 16 7"/>
                <line x1="21" y1="12" x2="9" y2="12"/>
            </svg>
            <span>Đăng xuất</span>
        </a>
    </div>
</aside>
