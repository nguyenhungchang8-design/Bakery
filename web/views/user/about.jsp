<%@ page contentType="text/html" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Về chúng tôi - Dolce Lemaire</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/bootstrap/bootstrap.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/common/base.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/user/user.css">
    <style>
        .storefront-photo {
            width: 100%;
            height: auto;
            display: block;
        }
        .kneading-photo {
            width: 100%;
            height: 100%;
            min-height: 360px;
            object-fit: cover;
            display: block;
        }
    </style>
</head>
<body class="d-flex flex-column min-vh-100">

    <!-- HEADER DÙNG CHUNG -->
    <jsp:include page="/views/layout/header.jsp">
        <jsp:param name="activePage" value="about" />
    </jsp:include>

    <!-- 1. KHỐI MỞ ĐẦU (Ảnh 1: Tiêu đề trái - Nội dung monospace phải) -->
    <section class="container-fluid px-3 px-lg-5 py-5">
        <div class="row g-4 align-items-start">
            <div class="col-md-6">
                <h1 class="fw-bold mb-0" style="letter-spacing: -0.03em;">Bột Mì, Nước &amp; Trái Tim</h1>
            </div>
            <div class="col-md-6">
                <p class="font-mono small mb-3" style="line-height: 1.75; max-width: 560px;">
                    Dolce Lemaire bắt đầu chỉ với một chiếc lò nướng và căn bếp nhỏ vừa đủ hai người đứng. Đến nay chúng tôi vẫn giữ nguyên cách làm ấy: nướng từng mẻ nhỏ, ủ men chậm và chọn lọc kỹ từng loại bột mì.
                </p>
                <p class="font-mono small mb-0" style="line-height: 1.75; max-width: 560px;">
                    Từ một thói quen làm bánh mỗi sáng, tiệm bánh nhỏ đã trở thành điểm hẹn quen thuộc của khu phố — nơi bạn ghé lấy ổ bánh mì nóng trên đường đi làm, chia sẻ chiếc bánh ngọt bên bàn trà, hay đặt chiếc bánh kem cho những dịp thật sự đặc biệt.
                </p>
            </div>
        </div>
    </section>

    <!-- 2. ẢNH MẶT TIỀN CỬA KÍNH TIỆM BÁNH FULL MÀN HÌNH (chữ đã có sẵn trong ảnh) -->
    <section class="container-fluid px-0 pb-5">
        <img src="${pageContext.request.contextPath}/picture/banners/storefront-window.jpg" alt="Mặt tiền tiệm bánh Dolce Lemaire" class="storefront-photo">
    </section>

    <!-- 3. TRIẾT LÝ NGUYÊN LIỆU & ẢNH NHÀO BỘT (Ảnh 3) -->
    <section class="container-fluid px-3 px-lg-5 py-4">
        <div class="row g-4 align-items-start mb-5">
            <div class="col-md-6">
                <h4 class="fw-bold mb-1" style="letter-spacing: -0.02em;">Hương Vị Đậm Đà</h4>
                <div class="font-mono small text-muted">Triết lý chọn nguyên liệu</div>
            </div>
            <div class="col-md-6">
                <p class="font-mono small mb-0" style="line-height: 1.75; max-width: 560px;">
                    Mọi ổ bánh đều bắt đầu từ hạt lúa mì hữu cơ xay cối đá, bơ lên men tự nhiên và trái cây tươi đúng mùa. Không trang trí cầu kỳ giả tạo — mỗi chiếc bánh có mặt trong tủ kính đều xứng đáng bởi hương vị thật của nó.
                </p>
            </div>
        </div>

        <div class="row g-4 align-items-stretch pb-5">
            <div class="col-md-6">
                <img src="${pageContext.request.contextPath}/picture/banners/kneading-dough.jpg" alt="Nhào bột thủ công tại Dolce Lemaire" class="kneading-photo">
            </div>
            <div class="col-md-6 d-flex flex-column justify-content-between">
                <p class="font-mono small mb-4" style="line-height: 1.75; max-width: 560px;">
                    Bánh mì men chua cần thời gian để nở tự nhiên. Bánh croissant được cán lớp, ủ lạnh và nướng đến khi từng lớp bơ giòn tan lên tiếng. Hương vị đến từ quá trình lên men, bơ lạt và nhiệt độ lò — không phải từ danh sách phụ gia dài dằng dặc.
                </p>
                <p class="font-mono small text-muted mb-0">
                    Bột mì, nước, bơ và thời gian.<br>
                    Đó là tất cả bí quyết của chúng tôi.
                </p>
            </div>
        </div>
    </section>

    <!-- FOOTER DÙNG CHUNG -->
    <jsp:include page="/views/layout/footer.jsp" />

    <script src="${pageContext.request.contextPath}/assets/bootstrap/bootstrap.bundle.min.js"></script>
</body>
</html>
