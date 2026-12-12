<%@ page contentType="text/html" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Chi tiết sản phẩm - Dolce Lemaire</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/bootstrap/bootstrap.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/common/base.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/user/user.css">
    <style>
        .thumb-btn {
            width: 58px;
            height: 58px;
            border: 1px solid var(--line);
            background: var(--cream-bg);
            padding: 3px;
            cursor: pointer;
            display: block;
        }
        .thumb-btn.active {
            border-color: var(--ink);
        }
        .thumb-btn img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        .main-stage {
            background-color: var(--cream-bg);
            min-height: 400px;
            display: flex;
            align-items: center;
            justify-content: center;
        }
        .main-stage img {
            max-width: 100%;
            max-height: 420px;
            object-fit: contain;
        }
        .opt-btn {
            border: 1px solid var(--line);
            background: transparent;
            color: var(--ink);
            border-radius: 0;
            padding: 0.45rem 0.9rem;
            font-family: ui-monospace, SFMono-Regular, Menlo, Monaco, Consolas, monospace;
            font-size: 0.82rem;
            cursor: pointer;
        }
        .opt-btn.active {
            background: var(--ink);
            border-color: var(--ink);
            color: var(--cream-bg);
        }
        .qty-box {
            display: inline-flex;
            align-items: center;
            border: 1px solid var(--line);
        }
        .qty-box button {
            width: 34px;
            height: 36px;
            border: none;
            background: transparent;
            color: var(--ink);
            font-family: ui-monospace, SFMono-Regular, Menlo, Monaco, Consolas, monospace;
        }
        .qty-box span {
            min-width: 36px;
            text-align: center;
            font-family: ui-monospace, SFMono-Regular, Menlo, Monaco, Consolas, monospace;
            font-size: 0.9rem;
        }
        .btn-editorial {
            border: 1px solid var(--ink);
            background: transparent;
            color: var(--ink);
            border-radius: 0;
            padding: 0.65rem 1.4rem;
            font-family: ui-monospace, SFMono-Regular, Menlo, Monaco, Consolas, monospace;
            font-size: 0.85rem;
        }
        .btn-editorial:hover {
            background: var(--ink);
            color: var(--cream-bg);
        }
        .btn-editorial-dark {
            border: 1px solid var(--ink);
            background: var(--ink);
            color: var(--cream-bg);
            border-radius: 0;
            padding: 0.65rem 1.4rem;
            font-family: ui-monospace, SFMono-Regular, Menlo, Monaco, Consolas, monospace;
            font-size: 0.85rem;
        }
        .btn-editorial-dark:hover {
            background: #35322e;
            color: #fff;
        }
        .form-control-mono {
            background-color: transparent;
            border: 1px solid var(--line);
            border-radius: 0;
            font-family: ui-monospace, SFMono-Regular, Menlo, Monaco, Consolas, monospace;
            font-size: 0.85rem;
            color: var(--ink);
        }
    </style>
</head>
<body class="d-flex flex-column min-vh-100">

    <!-- HEADER DÙNG CHUNG -->
    <jsp:include page="/views/layout/header.jsp">
        <jsp:param name="activePage" value="shop" />
    </jsp:include>

    <main class="container-fluid px-3 px-lg-5 py-5 flex-grow-1">
        <nav class="font-mono small text-muted mb-4">
            <a href="${pageContext.request.contextPath}/index.jsp" class="text-muted text-decoration-none">Trang chủ</a>
            <span class="mx-2">&gt;</span>
            <a href="${pageContext.request.contextPath}/views/user/shop.jsp" class="text-muted text-decoration-none">Cửa hàng</a>
            <span class="mx-2">&gt;</span>
            <span id="crumbName" class="text-dark">Chi tiết sản phẩm</span>
        </nav>

        <div class="row g-5 align-items-start">
            <!-- BÊN TRÁI: CỘT ẢNH NHỎ + ẢNH LỚN (Giống mẫu Wix Product Detail) -->
            <div class="col-lg-6">
                <div class="d-flex gap-3 align-items-start">
                    <div class="d-flex flex-column gap-2" id="thumbList"></div>
                    <div class="main-stage flex-grow-1">
                        <img id="mainProductImg" src="" alt="Sản phẩm">
                    </div>
                </div>
            </div>

            <!-- BÊN PHẢI: THÔNG TIN, SỐ LƯỢNG, THÊM GIỎ / MUA NGAY -->
            <div class="col-lg-6" style="max-width: 540px;">
                <h1 id="prodTitle" class="fw-bold mb-2" style="letter-spacing: -0.02em;"></h1>
                <div id="prodPrice" class="font-mono fs-5 mb-4"></div>

                <!-- Tùy chọn lớp phủ / kích cỡ giống mẫu Wix -->
                <div class="mb-4" id="optionWrap">
                    <div class="font-mono small mb-2" id="optionLabel">Lớp phủ / Tùy chọn</div>
                    <div class="d-flex flex-wrap gap-2" id="optionList"></div>
                </div>

                <div class="mb-4">
                    <div class="font-mono small mb-2">Số lượng</div>
                    <div class="qty-box">
                        <button type="button" onclick="changeDetailQty(-1)">-</button>
                        <span id="detailQty">1</span>
                        <button type="button" onclick="changeDetailQty(1)">+</button>
                    </div>
                </div>

                <div class="d-flex flex-column gap-2 mb-4">
                    <button type="button" class="btn-editorial w-100" onclick="detailAddToCart(false)">
                        Thêm vào giỏ hàng
                    </button>
                    <button type="button" class="btn-editorial-dark w-100" onclick="detailAddToCart(true)">
                        Mua ngay
                    </button>
                </div>

                <p id="prodDesc" class="font-mono small text-muted mb-0" style="line-height: 1.75;"></p>
            </div>
        </div>

        <!-- PHẦN ĐÁNH GIÁ SẢN PHẨM (Khớp bảng reviews) -->
        <section class="pt-5 mt-5 border-top" style="border-color: var(--line) !important;">
            <div class="row g-5">
                <div class="col-md-5">
                    <h4 class="fw-bold mb-2">Đánh Giá Khách Hàng</h4>
                    <p class="font-mono small text-muted mb-4">Nhận xét từ những khách hàng đã thưởng thức món bánh này.</p>

                    <form onsubmit="submitReview(event)" class="font-mono small">
                        <div class="mb-2">
                            <label class="form-label fw-bold">Chấm sao</label>
                            <select id="revRating" class="form-select form-select-sm form-control-mono" style="width: auto;">
                                <option value="5">5 sao - Rất ngon</option>
                                <option value="4">4 sao - Ngon</option>
                                <option value="3">3 sao - Bình thường</option>
                                <option value="2">2 sao - Chưa ưng ý</option>
                                <option value="1">1 sao - Không hài lòng</option>
                            </select>
                        </div>
                        <div class="mb-3">
                            <label class="form-label fw-bold">Bình luận</label>
                            <textarea id="revComment" rows="3" class="form-control form-control-mono"
                                      placeholder="Chia sẻ cảm nhận của bạn..." required></textarea>
                        </div>
                        <button type="submit" class="btn-editorial">Gửi đánh giá</button>
                    </form>
                </div>

                <div class="col-md-7 font-mono small" id="reviewList">
                    <div class="pb-3 mb-3 border-bottom" style="border-color: var(--line) !important;">
                        <div class="fw-bold mb-1">Minh Anh &bull; &#9733;&#9733;&#9733;&#9733;&#9733;</div>
                        <p class="text-muted mb-0">Bánh thơm, độ ngọt vừa phải, giao hàng còn nguyên vẹn và rất chỉn chu.</p>
                    </div>
                    <div class="pb-3 mb-3 border-bottom" style="border-color: var(--line) !important;">
                        <div class="fw-bold mb-1">Gia Bảo &bull; &#9733;&#9733;&#9733;&#9733;&#9734;</div>
                        <p class="text-muted mb-0">Rất hợp ăn kèm cà phê sáng, sẽ đặt lại thêm.</p>
                    </div>
                </div>
            </div>
        </section>
    </main>

    <!-- FOOTER DÙNG CHUNG -->
    <jsp:include page="/views/layout/footer.jsp" />

    <script src="${pageContext.request.contextPath}/assets/bootstrap/bootstrap.bundle.min.js"></script>
    <script>
        const CTX = '${pageContext.request.contextPath}';
        const SAMPLE_PRODUCTS = {
            '1': {
                name: 'Bánh Kem Hạt Dẻ Sô-cô-la',
                price: 450000,
                optLabel: 'Lớp phủ sô-cô-la',
                options: ['Ganache truyền thống', 'Hạt dẻ rang giòn'],
                desc: 'Cốt bánh bông lan sô-cô-la đậm vị kết hợp cùng kem bơ hạt dẻ rang bùi béo, phủ lớp ganache mịn mượt.',
                imgs: [
                    CTX + '/picture/products/chocolate-hazelnut-cake.png',
                    CTX + '/picture/products/chocolate-hazelnut-cake-hover.jpg'
                ]
            },
            '2': {
                name: 'Bánh Vani Cổ Điển',
                price: 380000,
                optLabel: 'Lớp kem phủ',
                options: ['Kem bơ trắng', 'Kem hạt vani'],
                desc: 'Bánh vani truyền thống làm từ tinh chất vani nguyên chất và hạt vani thật, xen kẽ lớp kem bơ vani nhẹ mịn thanh tao.',
                imgs: [
                    CTX + '/picture/products/classic-vanilla-cake.png',
                    CTX + '/picture/products/classic-vanilla-cake-hover.png'
                ]
            },
            '3': {
                name: 'Bánh Bông Lan Chanh Vàng',
                price: 220000,
                optLabel: 'Kích cỡ',
                options: ['Cỡ vừa (6-inch)', 'Cỡ lớn (8-inch)'],
                desc: 'Cốt bánh mềm ẩm thơm mùi vỏ chanh vàng tươi và lớp đường phủ chua ngọt dịu nhẹ.',
                imgs: [
                    CTX + '/picture/products/lemon-loaf-cake.png',
                    CTX + '/picture/products/lemon-loaf-cake-hover.jpg'
                ]
            },
            '4': {
                name: 'Bánh Su Dài Sô-cô-la',
                price: 55000,
                optLabel: 'Nhân kem',
                options: ['Sô-cô-la đắng', 'Sô-cô-la sữa'],
                desc: 'Vỏ bánh choux mềm nhẹ nhân kem custard sô-cô-la mát lạnh, phủ sô-cô-la đen bóng bẩy.',
                imgs: [
                    CTX + '/picture/products/chocolate-eclair.png',
                    CTX + '/picture/products/chocolate-eclair-hover.png'
                ]
            },
            '5': {
                name: 'Bánh Ngàn Lớp Berry Danish',
                price: 65000,
                optLabel: 'Loại quả mọng',
                options: ['Dâu tây & Việt quất', 'Phúc bồn tử'],
                desc: 'Vỏ ngàn lớp bơ Pháp giòn tan ôm trọn nhân kem phô mai và mứt dâu tây, việt quất tươi.',
                imgs: [
                    CTX + '/picture/products/berry-danish.png',
                    CTX + '/picture/products/berry-danish-hover.jpg'
                ]
            },
            '6': {
                name: 'Bánh Sừng Bò Hạnh Nhân',
                price: 65000,
                optLabel: 'Kiểu nướng',
                options: ['Hạnh nhân lát', 'Nhân kem hạnh nhân'],
                desc: 'Croissant cán nhiều lớp bơ lạt nướng vàng giòn, thơm bùi hương hạnh nhân.',
                imgs: [
                    CTX + '/picture/products/almond-croissant.png',
                    CTX + '/picture/products/almond-croissant-hover.jpg'
                ]
            },
            '7': {
                name: 'Bánh Mì Baguette Pháp',
                price: 65000,
                optLabel: 'Độ giòn vỏ',
                options: ['Vỏ vàng giòn vừa', 'Vỏ nướng giòn đậm'],
                desc: 'Bánh mì vỏ giòn rụm truyền thống, ruột xốp nhẹ thơm mùi lúa mì.',
                imgs: [
                    CTX + '/picture/banners/hero-baguette.png',
                    CTX + '/picture/products/baguette-hover.jpg'
                ]
            },
            '8': {
                name: 'Bánh Mì Hạt Dinh Dưỡng',
                price: 110000,
                optLabel: 'Cắt lát',
                options: ['Nguyên ổ', 'Cắt lát sẵn'],
                desc: 'Bột nguyên cám ủ chậm kết hợp hạt hướng dương, hạt bí, mè rang giàu dinh dưỡng.',
                imgs: [
                    CTX + '/picture/banners/hero-seeded.png',
                    CTX + '/picture/products/seeded-hover.jpg'
                ]
            },
            '9': {
                name: 'Bánh Mì Men Chua Sourdough',
                price: 95000,
                optLabel: 'Cắt lát',
                options: ['Nguyên ổ', 'Cắt lát sẵn'],
                desc: 'Men tự nhiên ủ 24 giờ cho vị chua thanh đặc trưng và kết cấu ruột đàn hồi.',
                imgs: [
                    CTX + '/picture/banners/hero-sourdough.png',
                    CTX + '/picture/products/sourdough-hover.jpg'
                ]
            }
        };

        const params = new URLSearchParams(window.location.search);
        const prodId = params.get('id') || '2';
        const prod = SAMPLE_PRODUCTS[prodId] || SAMPLE_PRODUCTS['2'];
        let qty = 1;
        let selectedOption = prod.options ? prod.options[0] : '';

        document.getElementById('crumbName').textContent = prod.name;
        document.getElementById('prodTitle').textContent = prod.name;
        document.getElementById('prodPrice').textContent = prod.price.toLocaleString('vi-VN') + '₫';
        document.getElementById('prodDesc').textContent = prod.desc;
        document.getElementById('mainProductImg').src = prod.imgs[0];

        if (prod.options && prod.options.length > 0) {
            document.getElementById('optionLabel').textContent = prod.optLabel || 'Tùy chọn';
            document.getElementById('optionList').innerHTML = prod.options.map((opt, idx) =>
                '<button type="button" class="opt-btn ' + (idx === 0 ? 'active' : '') + '" onclick="selectOption(\'' + opt + '\', this)">' + opt + '</button>'
            ).join('');
        }

        function selectOption(opt, btn) {
            selectedOption = opt;
            document.querySelectorAll('.opt-btn').forEach(b => b.classList.remove('active'));
            btn.classList.add('active');
        }

        const thumbList = document.getElementById('thumbList');
        thumbList.innerHTML = prod.imgs.map((src, i) =>
            '<button type="button" class="thumb-btn ' + (i === 0 ? 'active' : '') + '" onclick="switchMainImg(\'' + src + '\', this)">' +
                '<img src="' + src + '" alt="Ảnh ' + (i + 1) + '">' +
            '</button>'
        ).join('');

        function switchMainImg(src, btn) {
            document.getElementById('mainProductImg').src = src;
            document.querySelectorAll('.thumb-btn').forEach(b => b.classList.remove('active'));
            btn.classList.add('active');
        }

        function changeDetailQty(delta) {
            qty = Math.max(1, qty + delta);
            document.getElementById('detailQty').textContent = qty;
        }

        function detailAddToCart(buyNow) {
            const itemName = selectedOption ? (prod.name + ' (' + selectedOption + ')') : prod.name;
            for (let i = 0; i < qty; i++) {
                if (typeof addToLocalCart === 'function' && i === qty - 1 && !buyNow) {
                    addToLocalCart(itemName, prod.price, prod.imgs[0]);
                } else {
                    const cart = getLocalCart();
                    const ex = cart.find(x => x.name === itemName);
                    if (ex) ex.qty += 1;
                    else cart.push({ name: itemName, price: prod.price, img: prod.imgs[0], qty: 1 });
                    saveLocalCart(cart);
                }
            }
            if (buyNow) {
                window.location.href = CTX + '/views/user/payment.jsp';
            }
        }

        function submitReview(e) {
            e.preventDefault();
            const stars = Number(document.getElementById('revRating').value);
            const text = document.getElementById('revComment').value.trim();
            if (!text) return;
            const starStr = '&#9733;'.repeat(stars) + '&#9734;'.repeat(5 - stars);
            const list = document.getElementById('reviewList');
            list.insertAdjacentHTML('afterbegin',
                '<div class="pb-3 mb-3 border-bottom" style="border-color: var(--line) !important;">' +
                    '<div class="fw-bold mb-1">Bạn &bull; ' + starStr + '</div>' +
                    '<p class="text-muted mb-0">' + text + '</p>' +
                '</div>'
            );
            document.getElementById('revComment').value = '';
        }
    </script>
</body>
</html>
