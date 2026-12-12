package controller.admin;

import dal.*;
import jakarta.servlet.*;
import jakarta.servlet.http.*;
import java.io.*;
import java.util.*;
import util.*;

/**
 * Thành viên phụ trách: TV5 - Ngoc Anh
 * Controller kiểm duyệt đánh giá sản phẩm Admin (/admin/reviews): xem, ẩn/hiện hoặc xóa đánh giá.
 */
public class AdminReviewController extends HttpServlet {

    private final ReviewDAO reviewDAO = new ReviewDAO();

    /** Tải toàn bộ danh sách đánh giá sản phẩm cho màn quản trị. */
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        if (!SessionUtil.isAdmin(req)) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Chỉ Admin mới có quyền quản lý đánh giá.");
            return;
        }
        try {
            List<Map<String, Object>> reviews = reviewDAO.getAllReviewsForAdmin();
            req.setAttribute("reviews", reviews);
            req.getRequestDispatcher("/views/admin/manage-reviews.jsp").forward(req, resp);
        } catch (Exception e) {
            throw new ServletException("Lỗi tải danh sách đánh giá", e);
        }
    }

    /** Xử lý ẩn/hiện (toggle) hoặc xóa (delete) đánh giá theo reviewId. */
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        if (!SessionUtil.isAdmin(req)) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Chỉ Admin mới có quyền kiểm duyệt đánh giá.");
            return;
        }
        String action = req.getParameter("action");
        HttpSession session = req.getSession();

        try {
            long reviewId = Long.parseLong(req.getParameter("reviewId"));
            if ("toggle".equals(action)) {
                boolean visible = "1".equals(req.getParameter("visible")) || "true".equalsIgnoreCase(req.getParameter("visible"));
                reviewDAO.setVisibility(reviewId, visible);
                session.setAttribute("flashSuccess", "Đã cập nhật trạng thái hiển thị đánh giá #" + reviewId + ".");
            } else if ("delete".equals(action)) {
                reviewDAO.deleteReview(reviewId);
                session.setAttribute("flashSuccess", "Đã xóa đánh giá #" + reviewId + ".");
            } else {
                session.setAttribute("flashError", "Hành động không hợp lệ.");
            }
            resp.sendRedirect(req.getContextPath() + "/admin/reviews");
        } catch (NumberFormatException ex) {
            session.setAttribute("flashError", "Mã đánh giá không hợp lệ.");
            resp.sendRedirect(req.getContextPath() + "/admin/reviews");
        } catch (Exception e) {
            throw new ServletException("Lỗi xử lý đánh giá Admin", e);
        }
    }
}
