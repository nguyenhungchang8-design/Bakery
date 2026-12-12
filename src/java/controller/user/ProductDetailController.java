package controller.user;

import dal.*;
import jakarta.servlet.*;
import jakarta.servlet.http.*;
import java.io.*;
import java.util.*;
import model.*;
import util.*;

/**
 * Thành viên phụ trách: TV2 - Bach
 * Controller chi tiết sản phẩm (/product-detail): hiển thị thông tin bánh, album ảnh, đánh giá và nhận review mới.
 */
public class ProductDetailController extends HttpServlet {

    /** Tải chi tiết sản phẩm, album ảnh và danh sách đánh giá hiển thị từ BakeryDB. */
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        long id = parseLong(req.getParameter("id"), -1);
        if (id <= 0) {
            resp.sendRedirect(req.getContextPath() + "/shop");
            return;
        }

        try (ProductDAO productDAO = new ProductDAO()) {
            Product product = productDAO.getActiveProductByIdForUser(id);
            if (product == null) {
                resp.sendRedirect(req.getContextPath() + "/shop");
                return;
            }

            List<ProductImage> images = new ProductImageDAO().getImagesByProductId(id);
            List<Map<String, Object>> reviews = new ReviewDAO().getVisibleReviewsByProductId(id);

            List<String> optionsList = new ArrayList<>();
            if (product.getOptions() != null && !product.getOptions().isBlank()) {
                for (String opt : product.getOptions().split(",")) {
                    String trimmed = opt.trim();
                    if (!trimmed.isEmpty()) {
                        optionsList.add(trimmed);
                    }
                }
            }

            req.setAttribute("product", product);
            req.setAttribute("images", images);
            req.setAttribute("optionsList", optionsList);
            req.setAttribute("reviews", reviews);
            req.setAttribute("detailLoaded", Boolean.TRUE);
            req.getRequestDispatcher("/views/user/product-detail.jsp").forward(req, resp);
        } catch (Exception e) {
            throw new ServletException("Lỗi tải chi tiết sản phẩm", e);
        }
    }

    /** Nhận đánh giá sản phẩm từ khách hàng đã đăng nhập và lưu vào bảng `reviews`. */
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        Long userId = SessionUtil.resolveUserId(req);
        if (userId == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        long productId = parseLong(req.getParameter("productId"), -1);
        if (productId <= 0) {
            resp.sendRedirect(req.getContextPath() + "/shop");
            return;
        }

        int rating = (int) parseLong(req.getParameter("rating"), 5);
        String comment = req.getParameter("comment");
        if (comment == null || comment.trim().isEmpty()) {
            req.getSession().setAttribute("reviewError", "Vui lòng nhập nội dung nhận xét.");
            resp.sendRedirect(req.getContextPath() + "/product-detail?id=" + productId);
            return;
        }
        String trimmedComment = comment.trim();
        if (trimmedComment.length() > 1000) {
            req.getSession().setAttribute("reviewError", "Nội dung nhận xét tối đa 1000 ký tự.");
            resp.sendRedirect(req.getContextPath() + "/product-detail?id=" + productId);
            return;
        }

        try (ProductDAO productDAO = new ProductDAO()) {
            if (productDAO.getActiveProductByIdForUser(productId) == null) {
                resp.sendRedirect(req.getContextPath() + "/shop");
                return;
            }
            new ReviewDAO().addReview(userId, productId, rating, trimmedComment);
            req.getSession().setAttribute("reviewSuccess", "Cảm ơn bạn đã gửi đánh giá cho sản phẩm!");
            resp.sendRedirect(req.getContextPath() + "/product-detail?id=" + productId);
        } catch (Exception e) {
            throw new ServletException("Lỗi lưu đánh giá sản phẩm", e);
        }
    }

    /** Chuyển chuỗi sang số long an toàn, trả về fallback nếu không hợp lệ. */
    private long parseLong(String val, long fallback) {
        try {
            return Long.parseLong(val);
        } catch (Exception e) {
            return fallback;
        }
    }
}
