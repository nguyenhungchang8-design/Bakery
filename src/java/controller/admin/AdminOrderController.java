package controller.admin;

import dal.*;
import jakarta.servlet.*;
import jakarta.servlet.http.*;
import java.io.*;
import java.util.*;
import model.*;
import util.*;

/**
 * Thành viên phụ trách: TV5 - Ngoc Anh
 * Controller quản lý đơn hàng Admin (/admin/orders): lọc/tìm đơn, đổi trạng thái và tạo đơn bán tại tiệm (POS).
 */
public class AdminOrderController extends HttpServlet {

    private final OrderDAO orderDAO = new OrderDAO();
    private final OrderItemDAO orderItemDAO = new OrderItemDAO();

    /** Tải danh sách đơn hàng Admin, danh sách sản phẩm bán tại tiệm hoặc JSON chi tiết món trong 1 đơn. */
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        if (!SessionUtil.isAdmin(req)) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Chỉ Admin mới có quyền truy cập.");
            return;
        }
        try {
            if ("items".equals(req.getParameter("action"))) {
                long orderId = Long.parseLong(req.getParameter("orderId"));
                List<OrderItem> items = orderItemDAO.getOrderItemsForAdmin(orderId);
                resp.setContentType("application/json;charset=UTF-8");
                StringBuilder json = new StringBuilder("[");
                for (int i = 0; i < items.size(); i++) {
                    OrderItem it = items.get(i);
                    if (i > 0) json.append(",");
                    json.append("{")
                        .append("\"productName\":\"").append(escapeJson(it.getProductName())).append("\",")
                        .append("\"selectedOption\":\"").append(escapeJson(it.getSelectedOption())).append("\",")
                        .append("\"sku\":\"").append(escapeJson(it.getSku())).append("\",")
                        .append("\"quantity\":").append(it.getQuantity()).append(",")
                        .append("\"unitPrice\":").append(it.getUnitPrice()).append(",")
                        .append("\"lineTotal\":").append(it.getLineTotal())
                        .append("}");
                }
                json.append("]");
                resp.getWriter().write(json.toString());
                return;
            }
            String status = req.getParameter("status");
            String keyword = req.getParameter("q");
            List<Map<String, Object>> orders = orderDAO.getAllOrdersForAdmin(status, keyword);
            req.setAttribute("orders", orders);
            req.setAttribute("posProducts", orderDAO.loadProductsForPos());
            req.setAttribute("selectedStatus", status == null ? "all" : status);
            req.setAttribute("keyword", keyword == null ? "" : keyword);
            req.getRequestDispatcher("/views/admin/manage-orders.jsp").forward(req, resp);
        } catch (Exception e) {
            throw new ServletException("Lỗi tải trang quản lý đơn hàng", e);
        }
    }

    /** Xử lý cập nhật trạng thái đơn hàng (updateStatus) hoặc tạo đơn bán tại tiệm (createPos). */
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        if (!SessionUtil.isAdmin(req)) {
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

    /** Escape chuỗi an toàn khi xuất JSON. */
    private String escapeJson(String s) {
        if (s == null) return "";
        return s.replace("\\", "\\\\").replace("\"", "\\\"").replace("\n", " ").replace("\r", "");
    }
}
