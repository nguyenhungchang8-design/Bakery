<%@ page contentType="text/html" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>403 - Không có quyền truy cập</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/bootstrap/bootstrap.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/common/base.css">
</head>
<body class="d-flex align-items-center justify-content-center min-vh-100">
    <div class="editorial-card text-center p-5" style="max-width: 480px; border-color: #1a1917 !important;">
        <div class="font-mono small text-muted mb-2">HTTP 403 FORBIDDEN</div>
        <h1 class="fw-bold mb-3">Không Có Quyền Truy Cập</h1>
        <p class="font-mono small text-muted mb-4">
            Khu vực này chỉ dành cho tài khoản Quản trị viên (Admin). Vui lòng quay lại trang cửa hàng.
        </p>
        <a href="${pageContext.request.contextPath}/index.jsp" class="btn-dark-rect">
            Quay về Trang chủ
        </a>
    </div>
</body>
</html>
