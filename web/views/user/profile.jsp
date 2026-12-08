<%@ page contentType="text/html" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Thông tin cá nhân - Dolce Lemaire</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/bootstrap/bootstrap.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/common/base.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/user/user.css">
</head>
<body class="d-flex flex-column min-vh-100">

    <jsp:include page="/views/layout/header.jsp">
        <jsp:param name="activePage" value="profile" />
    </jsp:include>

    <main class="container py-5 flex-grow-1" style="max-width: 980px;">
        <div class="pb-3 mb-4 border-bottom" style="border-color: var(--line) !important;">
            <p class="font-mono text-uppercase mb-1" style="font-size: 0.76rem; color: var(--muted);">Tài khoản khách hàng</p>
            <h1 class="fw-bold mb-0" style="letter-spacing: -0.02em;">Thông Tin Cá Nhân</h1>
        </div>

        <c:if test="${not empty sessionScope.profileMessage}">
            <div class="alert rounded-0 font-mono small mb-4" style="background: #e3efe6; border: 1px solid #7dad87; color: #1f542b;">
                ${sessionScope.profileMessage}
            </div>
            <c:remove var="profileMessage" scope="session" />
        </c:if>

        <div id="profileAlert" class="alert rounded-0 font-mono small mb-4 d-none"></div>

        <div class="row g-4">
            <!-- CỘT TRÁI: THÔNG TIN CÁ NHÂN -->
            <div class="col-lg-7">
                <div class="profile-card">
                    <h5 class="fw-bold mb-1">Hồ Sơ Tài Khoản</h5>
                    <p class="font-mono small text-muted mb-4">Thông tin dùng cho đặt bánh và giao hàng</p>

                    <form id="profileInfoForm" action="${pageContext.request.contextPath}/profile" method="post" class="font-mono small">
                        <input type="hidden" name="action" value="updateInfo">

                        <div class="row g-3">
                            <div class="col-md-6">
                                <label class="form-label fw-bold mb-1">Họ và tên</label>
                                <input type="text" name="fullName" id="pfFullName" class="form-control form-control-mono"
                                       value="${not empty sessionScope.account ? sessionScope.account.fullName : ''}"
                                       placeholder="Nhập họ và tên..." required>
                            </div>
                            <div class="col-md-6">
                                <label class="form-label fw-bold mb-1">Số điện thoại</label>
                                <input type="text" name="phone" id="pfPhone" class="form-control form-control-mono"
                                       value="${not empty sessionScope.account ? sessionScope.account.phone : ''}"
                                       placeholder="Nhập số điện thoại..." required>
                            </div>
                            <div class="col-12">
                                <label class="form-label fw-bold mb-1">Email (không đổi)</label>
                                <input type="email" class="form-control form-control-mono"
                                       value="${not empty sessionScope.account ? sessionScope.account.email : 'user@dolcelemaire.vn'}" readonly>
                            </div>
                            <div class="col-12">
                                <label class="form-label fw-bold mb-1">Địa chỉ giao hàng mặc định</label>
                                <input type="text" name="address" id="pfAddress" class="form-control form-control-mono"
                                       value="${not empty sessionScope.account ? sessionScope.account.address : ''}"
                                       placeholder="Số nhà, tên đường, phường/xã, quận/huyện, tỉnh/thành phố...">
                            </div>
                            <div class="col-md-6">
                                <label class="form-label fw-bold mb-1">Vai trò</label>
                                <input type="text" class="form-control form-control-mono"
                                       value="${not empty sessionScope.account ? sessionScope.account.role : 'user'}" readonly>
                            </div>
                            <div class="col-md-6">
                                <label class="form-label fw-bold mb-1">Ngày tham gia</label>
                                <input type="text" class="form-control form-control-mono"
                                       value="<c:choose><c:when test='${not empty sessionScope.account.createdAt}'><fmt:formatDate value='${sessionScope.account.createdAt}' pattern='dd/MM/yyyy'/></c:when><c:otherwise>01/12/2026</c:otherwise></c:choose>" readonly>
                            </div>
                        </div>

                        <div class="mt-4">
                            <button type="submit" class="btn-dark-rect">Lưu thông tin</button>
                        </div>
                    </form>
                </div>
            </div>

            <!-- CỘT PHẢI: ĐỔI MẬT KHẨU -->
            <div class="col-lg-5">
                <div class="profile-card">
                    <h5 class="fw-bold mb-1">Đổi Mật Khẩu</h5>
                    <p class="font-mono small text-muted mb-4">Cập nhật mật khẩu bảo mật cho tài khoản</p>

                    <form id="changePassForm" action="${pageContext.request.contextPath}/profile" method="post" class="font-mono small" autocomplete="off">
                        <input type="hidden" name="action" value="changePassword">

                        <div class="mb-3">
                            <label class="form-label fw-bold mb-1">Mật khẩu hiện tại</label>
                            <input type="password" name="currentPassword" id="pfCurrentPass" class="form-control form-control-mono"
                                   autocomplete="new-password" placeholder="Nhập mật khẩu hiện tại..." required>
                        </div>
                        <div class="mb-3">
                            <label class="form-label fw-bold mb-1">Mật khẩu mới</label>
                            <input type="password" name="newPassword" id="pfNewPass" class="form-control form-control-mono"
                                   autocomplete="new-password" placeholder="Tối thiểu 6 ký tự..." minlength="6" required>
                        </div>
                        <div class="mb-4">
                            <label class="form-label fw-bold mb-1">Xác nhận mật khẩu mới</label>
                            <input type="password" name="confirmPassword" id="pfConfirmPass" class="form-control form-control-mono"
                                   autocomplete="new-password" placeholder="Nhập lại mật khẩu mới..." minlength="6" required>
                        </div>

                        <button type="submit" class="btn-dark-rect w-100">Cập nhật mật khẩu</button>
                    </form>
                </div>
            </div>
        </div>
    </main>

    <jsp:include page="/views/layout/footer.jsp" />

    <script src="${pageContext.request.contextPath}/assets/bootstrap/bootstrap.bundle.min.js"></script>
    <script src="${pageContext.request.contextPath}/assets/js/common/utils.js"></script>
    <script src="${pageContext.request.contextPath}/assets/js/user/user-common.js"></script>
    <script>
        (function () {
            var alertEl = document.getElementById('profileAlert');
            var hasSessionAccount = '${not empty sessionScope.account}' === 'true';

            function showAlert(msg, isError) {
                alertEl.textContent = msg;
                alertEl.classList.remove('d-none');
                if (isError) {
                    alertEl.style.background = '#f6e2e2';
                    alertEl.style.border = '1px solid #c98a8a';
                    alertEl.style.color = '#a61b1b';
                } else {
                    alertEl.style.background = '#e3efe6';
                    alertEl.style.border = '1px solid #7dad87';
                    alertEl.style.color = '#1f542b';
                }
            }

            if (!hasSessionAccount) {
                document.getElementById('profileInfoForm').addEventListener('submit', function (e) {
                    e.preventDefault();
                    showAlert('Đã lưu thông tin cá nhân thành công.', false);
                });
            }

            document.getElementById('changePassForm').addEventListener('submit', function (e) {
                var newP = document.getElementById('pfNewPass').value;
                var confP = document.getElementById('pfConfirmPass').value;
                if (newP !== confP) {
                    e.preventDefault();
                    showAlert('Mật khẩu xác nhận không khớp với mật khẩu mới.', true);
                    return;
                }
                if (!hasSessionAccount) {
                    e.preventDefault();
                    e.target.reset();
                    showAlert('Đã cập nhật mật khẩu mới thành công.', false);
                }
            });
        })();
    </script>
</body>
</html>
