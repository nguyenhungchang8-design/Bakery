package servlet;

import dao.OrderDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import model.AdminOrderRow;
import model.OrderDetailItem;

import java.io.IOException;
import java.util.List;

@WebServlet("/admin/bills")
public class AdminBillServlet extends HttpServlet {

    private final OrderDAO orderDAO = new OrderDAO();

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
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Chỉ Admin mới có quyền xem hóa đơn.");
            return;
        }
        try {
            String orderIdParam = req.getParameter("orderId");
            if (orderIdParam != null && !orderIdParam.isBlank()) {
                long orderId = Long.parseLong(orderIdParam);
                AdminOrderRow bill = orderDAO.getOrderByIdForAdmin(orderId);
                if (bill == null) {
                    resp.sendError(HttpServletResponse.SC_NOT_FOUND, "Không tìm thấy hóa đơn.");
                    return;
                }
                List<OrderDetailItem> items = orderDAO.getOrderItems(orderId);
                req.setAttribute("bill", bill);
                req.setAttribute("items", items);
                req.getRequestDispatcher("/bill-detail.jsp").forward(req, resp);
                return;
            }

            String keyword = req.getParameter("q");
            List<AdminOrderRow> bills = orderDAO.getCompletedBills(keyword);
            req.setAttribute("bills", bills);
            req.setAttribute("keyword", keyword == null ? "" : keyword);
            req.getRequestDispatcher("/manage-bills.jsp").forward(req, resp);
        } catch (Exception e) {
            throw new ServletException("Lỗi tải hóa đơn Admin", e);
        }
    }
}