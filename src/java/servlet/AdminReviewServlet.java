package servlet;

import dao.ReviewDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import model.AdminReviewRow;

import java.io.IOException;
import java.util.List;

@WebServlet("/admin/reviews")
public class AdminReviewServlet extends HttpServlet {

    private final ReviewDAO reviewDAO = new ReviewDAO();

    private boolean isAdmin(HttpServletRequest req) {
        HttpSession s = req.getSession(false);
        if (s == null) return false;
        Object role = s.getAttribute("role");
        if (role != null && "admin".equalsIgnoreCase(role.toString())) return true;
        Object u = s.getAttribute("currentUser");
        if (u != null) {
            try {
                Object r = u.getClass().getMethod("getRole").invoke(u);
                return r != null && "admin".equalsIgnoreCase(r.toString());
            } catch (Exception ignored) {}
        }
        return false;
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        if (!isAdmin(req)) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Chỉ Admin mới có quyền quản lý đánh giá.");
            return;
        }
        try {
            List<AdminReviewRow> reviews = reviewDAO.getAllReviewsForAdmin();
            req.setAttribute("reviews", reviews);
            req.getRequestDispatcher("/manage-reviews.jsp").forward(req, resp);
        } catch (Exception e) {
            throw new ServletException("Lỗi tải danh sách đánh giá", e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        if (!isAdmin(req)) {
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
            }
            resp.sendRedirect(req.getContextPath() + "/admin/reviews");
        } catch (Exception e) {
            throw new ServletException("Lỗi xử lý đánh giá Admin", e);
        }
    }
}