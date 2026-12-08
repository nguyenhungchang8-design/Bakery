<%@ page contentType="text/html" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>404 - Không tìm thấy trang | Dolce Lemaire</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/bootstrap/bootstrap.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/common/base.css">
</head>
<body class="d-flex align-items-center justify-content-center min-vh-100">
    <div class="editorial-card mx-3 text-center" style="max-width: 480px; width: 100%; padding: 2.5rem;">
        <div class="font-mono small text-muted mb-2">HTTP 404 — NOT FOUND</div>
        <h1 class="fw-bold mb-3" style="letter-spacing: -0.02em;">Không tìm thấy trang</h1>
        <p class="font-mono small text-muted mb-4">
            Đường dẫn hoặc sản phẩm bạn đang tìm kiếm không tồn tại hoặc đã được gỡ bỏ.
        </p>
        <div class="d-flex justify-content-center gap-2 flex-wrap">
            <a href="${pageContext.request.contextPath}/index.jsp" class="btn-dark-rect">Về trang chủ</a>
            <a href="${pageContext.request.contextPath}/views/user/shop.jsp" class="btn-outline-rect">Xem cửa hàng</a>
        </div>
    </div>
</body>
</html>
