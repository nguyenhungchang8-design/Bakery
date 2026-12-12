<%@ page contentType="text/html" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Đăng ký - Dolce Lemaire</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/bootstrap/bootstrap.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/common/base.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/user/user.css">
    <style>
        body { position: relative; overflow-x: hidden; }
        .auth-box { max-width: 480px; }
        .auth-divider {
            border-top: 1px dashed #6b655c;
        }
        .form-control-mono {
            background-color: var(--cream-bg);
            border: 1px solid var(--line);
            border-radius: 0;
            font-family: ui-monospace, SFMono-Regular, Menlo, Monaco, Consolas, monospace;
            font-size: 0.875rem;
            color: var(--ink);
        }
        .form-control-mono:focus {
            background-color: var(--cream-bg);
            border-color: var(--ink);
            box-shadow: none;
        }
        .btn-editorial-dark {
            border: 1px solid var(--ink);
            background: var(--ink);
            color: var(--cream-bg);
            border-radius: 0;
            padding: 0.65rem 1.5rem;
            font-family: ui-monospace, SFMono-Regular, Menlo, Monaco, Consolas, monospace;
            font-size: 0.85rem;
        }
        .btn-editorial-dark:hover {
            background: #35322e;
            color: #fff;
        }
    </style>
</head>
<body class="d-flex flex-column min-vh-100">

    <!-- ẢNH BÁNH RẢI NHẸ NHÀNG (5 MÓN, GỌN THOÁNG) -->
    <div class="bg-scatter d-none d-md-block">
        <img src="${pageContext.request.contextPath}/picture/banners/hero-baguette.png" alt="" style="width: 300px; top: 6%; left: 3%; transform: rotate(-16deg);">
        <img src="${pageContext.request.contextPath}/picture/products/almond-croissant.png" alt="" style="width: 200px; top: 8%; right: 6%; transform: rotate(18deg);">
        <img src="${pageContext.request.contextPath}/picture/banners/hero-sourdough.png" alt="" style="width: 230px; bottom: 5%; left: 4%; transform: rotate(8deg);">
        <img src="${pageContext.request.contextPath}/picture/banners/hero-seeded.png" alt="" style="width: 250px; bottom: 4%; right: 4%; transform: rotate(-12deg);">
        <!-- Bánh tròn nằm khuất 1 góc ngay dưới khung form -->
        <img src="${pageContext.request.contextPath}/picture/products/berry-danish.png" alt="" style="width: 190px; top: 50%; left: 50%; margin-top: 155px; margin-left: 145px; transform: rotate(12deg);">
    </div>

    <main class="container py-5 flex-grow-1 d-flex flex-column align-items-center justify-content-center auth-wrap">
        <a href="${pageContext.request.contextPath}/index.jsp" class="brand-mark fs-2 mb-3">
            Dolce <i>L</i>emaire
        </a>
        <div class="auth-box">
            <div class="text-center pb-3 mb-3" style="border-bottom: 1px dashed #6b655c;">
                <h2 class="fw-bold mb-1" style="letter-spacing: -0.02em;">Đăng Ký</h2>
                <p class="font-mono small text-muted mb-0">Chào mừng đến với Dolce Lemaire</p>
            </div>

            <c:if test="${not empty requestScope.error}">
                <div class="alert alert-danger rounded-0 font-mono small py-2">${requestScope.error}</div>
            </c:if>

            <form action="${pageContext.request.contextPath}/register" method="post" class="font-mono small" onsubmit="return checkMatch()">
                <div class="mb-3">
                    <label class="form-label fw-bold">Tên đăng nhập</label>
                    <input type="text" name="username" class="form-control form-control-mono"
                           placeholder="vd: nguyenvana" value="<c:out value='${param.username}'/>"
                           pattern="[a-z][a-z0-9_]{3,19}" maxlength="20"
                           title="4-20 ký tự, bắt đầu bằng chữ cái thường, chỉ dùng a-z, 0-9 và dấu _" required>
                </div>

                <div class="mb-3">
                    <label class="form-label fw-bold">Email</label>
                    <input type="email" name="email" class="form-control form-control-mono"
                           placeholder="email@example.com" value="<c:out value='${param.email}'/>" required>
                </div>

                <div class="mb-3">
                    <label class="form-label fw-bold">Số điện thoại</label>
                    <input type="text" name="phone" class="form-control form-control-mono"
                           placeholder="0901234567" value="<c:out value='${param.phone}'/>"
                           pattern="0[0-9]{9}" maxlength="10" title="Đúng 10 chữ số, bắt đầu bằng 0">
                </div>

                <div class="mb-3">
                    <label class="form-label fw-bold">Mật khẩu</label>
                    <input type="password" id="regPass" name="password" class="form-control form-control-mono"
                           placeholder="Nhập mật khẩu (tối thiểu 6 ký tự)" minlength="6" maxlength="50" required>
                </div>

                <div class="mb-4">
                    <label class="form-label fw-bold">Nhập lại mật khẩu</label>
                    <input type="password" id="regConfirm" name="confirmPassword" class="form-control form-control-mono"
                           placeholder="Xác nhận lại mật khẩu" required>
                </div>

                <button type="submit" class="btn-editorial-dark w-100 mb-3">
                    Đăng ký
                </button>

                <div class="text-center text-muted">
                    Đã có tài khoản?
                    <a href="${pageContext.request.contextPath}/views/common/login.jsp" class="text-dark fw-bold text-decoration-underline">
                        Đăng nhập
                    </a>
                </div>
            </form>
        </div>
    </main>

    <script src="${pageContext.request.contextPath}/assets/bootstrap/bootstrap.bundle.min.js"></script>
    <script>
        function checkMatch() {
            const p1 = document.getElementById('regPass').value;
            const p2 = document.getElementById('regConfirm').value;
            if (p1 !== p2) {
                alert('Mật khẩu nhập lại không khớp!');
                return false;
            }
            return true;
        }
    </script>
</body>
</html>
