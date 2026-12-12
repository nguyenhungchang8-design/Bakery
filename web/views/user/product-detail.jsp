<%@ page contentType="text/html" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:if test="${empty requestScope.detailLoaded}">
    <c:redirect url="/product-detail?id=${param.id}" />
</c:if>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><c:out value="${product.name}" /> - Dolce Lemaire</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/bootstrap/bootstrap.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/common/base.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/user/user.css">
</head>
<body class="d-flex flex-column min-vh-100">

    <jsp:include page="/views/layout/header.jsp">
        <jsp:param name="activePage" value="shop" />
    </jsp:include>

    <c:set var="ctx" value="${pageContext.request.contextPath}" />
    <c:set var="fallbackImg" value="${ctx}/picture/products/classic-vanilla-cake.png" />

    <main id="productDetailPage" data-max-stock="${product.stock > 0 ? product.stock : 0}" class="container-fluid px-3 px-lg-5 py-5 flex-grow-1">
        <nav class="font-mono small text-muted mb-4">
            <a href="${ctx}/home" class="text-muted text-decoration-none">Trang chủ</a>
            <span class="mx-2">&gt;</span>
            <a href="${ctx}/shop" class="text-muted text-decoration-none">Cửa hàng</a>
            <span class="mx-2">&gt;</span>
            <span class="text-dark"><c:out value="${product.name}" /></span>
        </nav>

        <div class="row g-5 align-items-start">
            <!-- BÊN TRÁI: ALBUM ẢNH TỪ DB (`product_images`) -->
            <div class="col-lg-6">
                <div class="d-flex gap-3 align-items-start">
                    <div class="d-flex flex-column gap-2" id="thumbList">
                        <c:choose>
                            <c:when test="${not empty requestScope.images}">
                                <c:forEach var="img" items="${requestScope.images}" varStatus="st">
                                    <c:set var="resolvedUrl" value="${img.imageUrl.startsWith('http') ? img.imageUrl : ctx.concat(img.imageUrl)}" />
                                    <button type="button" class="thumb-btn ${st.first ? 'active' : ''}" onclick="switchImg(this, '${resolvedUrl}')">
                                        <img src="${resolvedUrl}" alt="${product.name}">
                                    </button>
                                </c:forEach>
                            </c:when>
                            <c:otherwise>
                                <button type="button" class="thumb-btn active" onclick="switchImg(this, '${fallbackImg}')">
                                    <img src="${fallbackImg}" alt="${product.name}">
                                </button>
                            </c:otherwise>
                        </c:choose>
                    </div>
                    <div class="main-stage flex-grow-1">
                        <c:choose>
                            <c:when test="${not empty requestScope.images}">
                                <c:set var="firstUrl" value="${requestScope.images[0].imageUrl.startsWith('http') ? requestScope.images[0].imageUrl : ctx.concat(requestScope.images[0].imageUrl)}" />
                                <img id="mainProductImg" src="${firstUrl}" alt="${product.name}">
                            </c:when>
                            <c:otherwise>
                                <img id="mainProductImg" src="${fallbackImg}" alt="${product.name}">
                            </c:otherwise>
                        </c:choose>
                    </div>
                </div>
            </div>

            <!-- BÊN PHẢI: THÔNG TIN TỪ DB + FORM THÊM GIỎ / MUA NGAY -->
            <div class="col-lg-6" style="max-width: 540px;">
                <h1 class="fw-bold mb-2" style="letter-spacing: -0.02em;"><c:out value="${product.name}" /></h1>
                <div class="font-mono fs-5 mb-2"><fmt:formatNumber value="${product.price}" type="number" maxFractionDigits="0" />₫</div>
                <div class="font-mono small text-muted mb-4">
                    Tồn kho: <strong>${product.stock}</strong> sản phẩm
                    <c:if test="${not empty product.sku}"> · Mã sản phẩm: <c:out value="${product.sku}" /></c:if>
                </div>

                <form id="addToCartForm" method="post" action="${ctx}/cart">
                    <input type="hidden" name="action" value="add">
                    <input type="hidden" name="productId" value="${product.id}">
                    <input type="hidden" name="selectedOption" id="selectedOptionInput" value="${not empty optionsList ? optionsList[0] : ''}">
                    <input type="hidden" name="quantity" id="detailQtyInput" value="1">
                    <input type="hidden" name="buyNow" id="buyNowInput" value="0">

                    <c:if test="${not empty optionsList}">
                        <div class="mb-4">
                            <div class="font-mono small mb-2">Tùy chọn bánh</div>
                            <div class="d-flex flex-wrap gap-2" id="optionList">
                                <c:forEach var="opt" items="${optionsList}" varStatus="st">
                                    <button type="button" class="opt-pill ${st.first ? 'active' : ''}" onclick="selectOpt(this, '${opt}')">
                                        <c:out value="${opt}" />
                                    </button>
                                </c:forEach>
                            </div>
                        </div>
                    </c:if>

                    <div class="mb-4">
                        <div class="font-mono small mb-2">Số lượng</div>
                        <div class="qty-box">
                            <button type="button" onclick="changeDetailQty(-1)">-</button>
                            <span id="detailQty">1</span>
                            <button type="button" onclick="changeDetailQty(1)">+</button>
                        </div>
                    </div>

                    <div class="d-flex flex-column gap-2 mb-4">
                        <c:choose>
                            <c:when test="${product.stock > 0}">
                                <button type="submit" class="btn-editorial w-100" onclick="document.getElementById('buyNowInput').value='0'">
                                    Thêm vào giỏ hàng
                                </button>
                                <button type="submit" class="btn-editorial-dark w-100" onclick="document.getElementById('buyNowInput').value='1'">
                                    Mua ngay
                                </button>
                            </c:when>
                            <c:otherwise>
                                <button type="button" class="btn-editorial w-100 opacity-50" disabled>
                                    Tạm hết hàng
                                </button>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </form>

                <p class="font-mono small text-muted mb-0" style="line-height: 1.75;">
                    <c:out value="${empty product.description ? 'Bánh thủ công nướng mới mỗi ngày từ nguyên liệu chọn lọc.' : product.description}" />
                </p>
            </div>
        </div>

        <!-- PHẦN ĐÁNH GIÁ SẢN PHẨM TỪ DB (`reviews`) -->
        <section class="pt-5 mt-5 border-top" style="border-color: var(--line) !important;">
            <div class="row g-5">
                <div class="col-md-5">
                    <h4 class="fw-bold mb-2">Đánh Giá Khách Hàng</h4>
                    <p class="font-mono small text-muted mb-4">Nhận xét từ những khách hàng đã thưởng thức món bánh này.</p>

                    <c:if test="${not empty sessionScope.reviewSuccess}">
                        <div class="alert alert-success rounded-0 font-mono small py-2"><c:out value="${sessionScope.reviewSuccess}" /></div>
                        <c:remove var="reviewSuccess" scope="session" />
                    </c:if>
                    <c:if test="${not empty sessionScope.reviewError}">
                        <div class="alert alert-danger rounded-0 font-mono small py-2"><c:out value="${sessionScope.reviewError}" /></div>
                        <c:remove var="reviewError" scope="session" />
                    </c:if>

                    <form method="post" action="${ctx}/product-detail" class="font-mono small">
                        <input type="hidden" name="productId" value="${product.id}">
                        <div class="mb-2">
                            <label class="form-label fw-bold">Chấm sao</label>
                            <select name="rating" class="form-select form-select-sm form-control-mono" style="width: auto;">
                                <option value="5">5 sao - Rất ngon</option>
                                <option value="4">4 sao - Ngon</option>
                                <option value="3">3 sao - Bình thường</option>
                                <option value="2">2 sao - Chưa ưng ý</option>
                                <option value="1">1 sao - Không hài lòng</option>
                            </select>
                        </div>
                        <div class="mb-3">
                            <label class="form-label fw-bold">Bình luận</label>
                            <textarea name="comment" rows="3" class="form-control form-control-mono"
                                      placeholder="Chia sẻ cảm nhận của bạn..." required></textarea>
                        </div>
                        <button type="submit" class="btn-editorial">Gửi đánh giá</button>
                    </form>
                </div>

                <div class="col-md-7 font-mono small" id="reviewList">
                    <c:choose>
                        <c:when test="${not empty requestScope.reviews}">
                            <c:forEach var="r" items="${requestScope.reviews}">
                                <div class="pb-3 mb-3 border-bottom" style="border-color: var(--line) !important;">
                                    <div class="d-flex justify-content-between align-items-center mb-1">
                                        <span class="fw-bold"><c:out value="${r.userName}" /> &bull; ${r.rating}/5 ★</span>
                                        <span class="text-muted" style="font-size: 0.78rem;">
                                            <fmt:formatDate value="${r.createdAt}" pattern="dd/MM/yyyy" />
                                        </span>
                                    </div>
                                    <p class="text-muted mb-0"><c:out value="${r.comment}" /></p>
                                </div>
                            </c:forEach>
                        </c:when>
                        <c:otherwise>
                            <div class="text-muted">Chưa có đánh giá nào cho sản phẩm này. Hãy là người đầu tiên chia sẻ cảm nhận!</div>
                        </c:otherwise>
                    </c:choose>
                </div>
            </div>
        </section>
    </main>

    <jsp:include page="/views/layout/footer.jsp" />

    <script src="${ctx}/assets/bootstrap/bootstrap.bundle.min.js"></script>
    <script src="${ctx}/assets/js/user/user-pages.js"></script>
</body>
</html>
