<%@ page contentType="text/html" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!-- Header dùng chung cho toàn bộ trang (Full-width Dolce Lemaire style) -->
<header>
    <nav class="navbar navbar-expand-lg navbar-light py-3">
        <div class="container-fluid px-3 px-lg-5">
            <a class="brand-mark fs-5" href="${pageContext.request.contextPath}/index.jsp">
                Dolce <i>L</i>emaire
            </a>

            <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#mainNav">
                <span class="navbar-toggler-icon"></span>
            </button>

            <div class="collapse navbar-collapse" id="mainNav">
                <ul class="navbar-nav mx-auto mb-2 mb-lg-0 nav-mono gap-lg-4">
                    <li class="nav-item">
                        <a class="nav-link ${param.activePage eq 'home' ? 'active' : ''}"
                           href="${pageContext.request.contextPath}${not empty sessionScope.account ? '/home' : '/index.jsp'}">Trang chủ</a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link ${param.activePage eq 'shop' ? 'active' : ''}"
                           href="${pageContext.request.contextPath}/${not empty sessionScope.account ? 'shop' : 'login'}">Cửa hàng</a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link ${param.activePage eq 'about' ? 'active' : ''}" href="${pageContext.request.contextPath}/views/user/about.jsp">Về chúng tôi</a>
                    </li>
                    <c:if test="${not empty sessionScope.account}">
                        <li class="nav-item">
                            <a class="nav-link ${param.activePage eq 'orders' ? 'active' : ''}" href="${pageContext.request.contextPath}/my-orders">Đơn hàng</a>
                        </li>
                    </c:if>
                </ul>

                <div class="d-flex align-items-center gap-4 font-mono small">
                    <c:choose>
                        <c:when test="${empty sessionScope.account}">
                            <a href="${pageContext.request.contextPath}/login" class="d-inline-flex align-items-center gap-2 text-decoration-none fw-semibold" style="color: #1f7a38;">
                                <svg width="20" height="20" viewBox="0 0 24 24" fill="currentColor" aria-hidden="true">
                                    <path d="M12 2C6.48 2 2 6.48 2 12s4.48 10 10 10 10-4.48 10-10S17.52 2 12 2zm0 4c1.93 0 3.5 1.57 3.5 3.5S13.93 13 12 13s-3.5-1.57-3.5-3.5S10.07 6 12 6zm0 14c-2.67 0-5.03-1.31-6.48-3.32.03-2.15 4.32-3.33 6.48-3.33 2.15 0 6.45 1.18 6.48 3.33C17.03 18.69 14.67 20 12 20z"/>
                                </svg>
                                <span>Đăng nhập</span>
                            </a>
                        </c:when>
                        <c:otherwise>
                            <a href="${pageContext.request.contextPath}/profile" class="text-decoration-none text-dark" title="Thông tin cá nhân">
                                <strong>${sessionScope.account.fullName}</strong>
                            </a>
                            <c:if test="${sessionScope.account.role eq 'admin'}">
                                <a href="${pageContext.request.contextPath}/admin/dashboard" class="badge bg-dark text-decoration-none">
                                    Quản trị
                                </a>
                            </c:if>
                            <a href="${pageContext.request.contextPath}/logout" class="d-inline-flex align-items-center gap-1 text-decoration-none" style="color: #b42318;">
                                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                                    <path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4"/>
                                    <polyline points="16 17 21 12 16 7"/>
                                    <line x1="21" y1="12" x2="9" y2="12"/>
                                </svg>
                                <span>Đăng xuất</span>
                            </a>
                        </c:otherwise>
                    </c:choose>

                    <!-- Bấm vào mở ngăn kéo Giỏ hàng trượt từ bên phải (Offcanvas) -->
                    <a href="javascript:void(0)" data-bs-toggle="offcanvas" data-bs-target="#cartDrawer"
                       class="text-decoration-none text-dark" onclick="renderCartDrawer()">
                        Giỏ hàng (<span id="headerCartCount">${empty sessionScope.cartCount ? 0 : sessionScope.cartCount}</span>)
                    </a>
                </div>
            </div>
        </div>
    </nav>
</header>

<!-- NGĂN KÉO GIỎ HÀNG TRƯỢT BÊN PHẢI (Giống mẫu Wix Cart Drawer) -->
<div class="offcanvas offcanvas-end" tabindex="-1" id="cartDrawer"
     style="background-color: #f6f4ef; color: #1a1917; width: 400px; max-width: 100vw;">
    <div class="offcanvas-header border-bottom mx-3 px-0 py-3" style="border-color: #1a1917 !important;">
        <h6 class="offcanvas-title mb-0 font-mono">
            <strong>Giỏ hàng</strong> (<span id="drawerCountLabel">0 món</span>)
        </h6>
        <button type="button" class="btn-close text-reset" data-bs-dismiss="offcanvas" aria-label="Close"></button>
    </div>

    <div class="offcanvas-body d-flex flex-column px-3">
        <!-- Danh sách món trong drawer -->
        <div id="drawerItems" class="flex-grow-1 overflow-auto pe-1"></div>

        <!-- Phần tổng tiền & nút Thanh toán ở đáy -->
        <div class="border-top pt-3 mt-3" style="border-color: #dcd6ca !important;">
            <div class="d-flex justify-content-between align-items-center font-mono mb-1">
                <span>Tạm tính</span>
                <strong id="drawerTotal">0₫</strong>
            </div>
            <p class="font-mono text-muted mb-3" style="font-size: 0.78rem;">
                Phí giao hàng sẽ được tính khi thanh toán.
            </p>

            <a href="${pageContext.request.contextPath}/${not empty sessionScope.account ? 'checkout' : 'login'}"
               class="btn w-100 rounded-0 font-mono small py-2 mb-2 text-decoration-none"
               style="background-color: #1a1917; color: #f6f4ef; border: 1px solid #1a1917;">
                Thanh toán
            </a>
            <a href="${pageContext.request.contextPath}/${not empty sessionScope.account ? 'cart' : 'login'}"
               class="btn w-100 rounded-0 font-mono small py-2 text-decoration-none"
               style="background-color: transparent; color: #1a1917; border: 1px solid #1a1917;">
                Xem giỏ hàng
            </a>
        </div>
    </div>
</div>

<div id="headerCartConfig" data-ctx="${pageContext.request.contextPath}" data-logged-in="${not empty sessionScope.account}"></div>
<script src="${pageContext.request.contextPath}/assets/js/user/header-cart.js"></script>
