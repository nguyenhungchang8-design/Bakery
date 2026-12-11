package servlet;

import dao.OrderDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import model.AdminOrderRow;
import util.DBConnection;
import util.SessionUtil;

import java.io.IOException;
import java.sql.*;
import java.util.*;

@WebServlet("/admin/orders")
public class AdminOrderServlet extends HttpServlet {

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

    private List> loadProductsForPos() throws SQLException {
        String sql = "SELECT id, name, price, stock, options FROM products WHERE is_active = 1 ORDER BY name ASC";
        List> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Map<String, Object> m = new HashMap<>();
                m.put("id", rs.getLong("id"));
                m.put("name", rs.getString("name"));
                m.put("price", rs.getBigDecimal("price"));
                m.put("stock", rs.getInt("stock"));
                m.put("options", rs.getString("options"));
                list.add(m);
            }
        }
        return list;
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        if (!isAdmin(req)) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Chỉ Admin mới có quyền truy cập.");
            return;
        }
        try {
            String status = req.getParameter("status");
            String keyword = req.getParameter("q");
            List<AdminOrderRow> orders = orderDAO.getAllOrdersForAdmin(status, keyword);
            req.setAttribute("orders", orders);
            req.setAttribute("posProducts", loadProductsForPos());
            req.setAttribute("selectedStatus", status == null ? "all" : status);
            req.setAttribute("keyword", keyword == null ? "" : keyword);
            req.getRequestDispatcher("/manage-orders.jsp").forward(req, resp);
        } catch (Exception e) {
            throw new ServletException("Lỗi tải trang quản lý đơn hàng", e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        if (!isAdmin(req)) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Chỉ Admin mới có quyền thao tác.");
            return;
        }

        String action = req.getParameter("action");
        HttpSession session = req.getSession();
        Long adminId = SessionUtil.resolveUserId(req);

        try {
            if ("updateStatus".equals(action)) {
                long orderId = Long.parseLong(req.getParameter("orderId"));
                String nextStatus = req.getParameter("status");
                boolean ok = orderDAO.updateOrderStatus(orderId, nextStatus);
                if (ok) {
                    session.setAttribute("flashSuccess", "Đã cập nhật đơn #" + orderId + " sang '" + nextStatus + "'.");
                } else {
                    session.setAttribute("flashError", "Không tìm thấy đơn hàng #" + orderId + ".");
                }
            } else if ("createPos".equals(action)) {
                long productId = Long.parseLong(req.getParameter("productId"));
                int quantity = Integer.parseInt(req.getParameter("quantity"));
                String selectedOption = req.getParameter("selectedOption");
                String paymentMethod = req.getParameter("paymentMethod");
                boolean markPaidNow = "on".equals(req.getParameter("markPaidNow"))
                        || "true".equalsIgnoreCase(req.getParameter("markPaidNow"));
                String note = req.getParameter("note");
                long customerUserId = (req.getParameter("customerUserId") == null || req.getParameter("customerUserId").isBlank())
                        ? 0L : Long.parseLong(req.getParameter("customerUserId"));

                long newOrderId = orderDAO.createInStoreOrder(
                        adminId != null ? adminId : 1L,
                        customerUserId,
                        productId,
                        selectedOption,
                        quantity,
                        paymentMethod,
                        markPaidNow,
                        note
                );
                session.setAttribute("flashSuccess", "Đã tạo đơn tại tiệm #" + newOrderId + " và trừ kho thành công.");
            }
            resp.sendRedirect(req.getContextPath() + "/admin/orders");
        } catch (IllegalArgumentException | IllegalStateException ex) {
            session.setAttribute("flashError", ex.getMessage());
            resp.sendRedirect(req.getContextPath() + "/admin/orders");
        } catch (Exception e) {
            throw new ServletException("Lỗi xử lý đơn hàng Admin", e);
        }
    }
}