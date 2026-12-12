<%@ page contentType="text/html" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Đăng nhập - Dolce Lemaire</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/bootstrap/bootstrap.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/common/base.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/user/user.css">
    <style>
        body { position: relative; overflow-x: hidden; }
        .auth-box { max-width: 440px; }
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
        <img src="${pageContext.request.contextPath}/picture/products/berry-danish.png" alt="" style="width: 190px; top: 50%; left: 50%; margin-top: 100px; margin-left: 125px; transform: rotate(12deg);">
    </div>

    <main class="container py-5 flex-grow-1 d-flex flex-column align-items-center justify-content-center auth-wrap">
        <a href="${pageContext.request.contextPath}/index.jsp" class="brand-mark fs-2 mb-3">
            Dolce <i>L</i>emaire
        </a>
        <div class="auth-box">
            <div class="text-center pb-3 mb-3" style="border-bottom: 1px dashed #6b655c;">
                <h2 class="fw-bold mb-1" style="letter-spacing: -0.02em;">Đăng Nhập</h2>
                <p class="font-mono small text-muted mb-0">Chào mừng đến với Dolce Lemaire</p>
            </div>

            <c:if test="${not empty requestScope.error}">
                <div class="alert alert-danger rounded-0 font-mono small py-2">${requestScope.error}</div>
            </c:if>
            <c:if test="${not empty requestScope.success}">
                <div class="alert alert-success rounded-0 font-mono small py-2">${requestScope.success}</div>
            </c:if>

            <form action="${pageContext.request.contextPath}/login" method="post" class="font-mono small">
                <div class="mb-3">
                    <label class="form-label fw-bold">Email hoặc tên đăng nhập</label>
                    <input type="text" name="loginId" class="form-control form-control-mono"
                           placeholder="user@demo.vn hoặc tên đăng nhập" value="<c:out value='${param.loginId}'/>" required>
                </div>

                <div class="mb-4">
                    <label class="form-label fw-bold">Mật khẩu</label>
                    <input type="password" name="password" class="form-control form-control-mono"
                           placeholder="••••••" required>
                </div>

                <button type="submit" class="btn-editorial-dark w-100 mb-3">
                    Đăng nhập
                </button>

                <!-- Đăng nhập với tư cách khách: gọi LoginServlet (GET /login?action=guest) -->
                <a href="${pageContext.request.contextPath}/login?action=guest"
                   class="btn-editorial w-100 d-block text-center text-decoration-none mb-3"
                   style="border-radius: 0; padding: 0.65rem 1.5rem; font-size: 0.85rem;">
                    Tiếp tục với tư cách khách
                </a>

                <div class="text-center text-muted">
                    Chưa có tài khoản?
                    <a href="${pageContext.request.contextPath}/views/common/register.jsp" class="text-dark fw-bold text-decoration-underline">
                        Đăng ký ngay
                    </a>
                </div>
            </form>
        </div>
    </main>

    <script src="${pageContext.request.contextPath}/assets/bootstrap/bootstrap.bundle.min.js"></script>
</body>
</html>
