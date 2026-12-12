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
 * Controller quản lý hóa đơn Admin (/admin/bills): xem danh sách hóa đơn hoàn thành và chi tiết 1 hóa đơn.
 */
public class AdminBillController extends HttpServlet {

    private final OrderDAO orderDAO = new OrderDAO();
    private final OrderItemDAO orderItemDAO = new OrderItemDAO();

    /** Tải danh sách hóa đơn đã hoàn thành hoặc chi tiết 1 hóa đơn theo orderId. */
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        if (!SessionUtil.isAdmin(req)) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Chỉ Admin mới có quyền xem hóa đơn.");
            return;
        }
        try {
            String orderIdParam = req.getParameter("orderId");
            if (orderIdParam != null && !orderIdParam.isBlank()) {
                long orderId = Long.parseLong(orderIdParam);
                Map<String, Object> bill = orderDAO.getOrderByIdForAdmin(orderId);
                if (bill == null) {
                    resp.sendError(HttpServletResponse.SC_NOT_FOUND, "Không tìm thấy hóa đơn.");
                    return;
                }
                List<OrderItem> items = orderItemDAO.getOrderItemsForAdmin(orderId);
                req.setAttribute("bill", bill);
                req.setAttribute("items", items);
                req.getRequestDispatcher("/views/admin/bill-detail.jsp").forward(req, resp);
                return;
            }

            String keyword = req.getParameter("q");
            List<Map<String, Object>> bills = orderDAO.getCompletedBills(keyword);
            req.setAttribute("bills", bills);
            req.setAttribute("keyword", keyword == null ? "" : keyword);
            req.getRequestDispatcher("/views/admin/manage-bills.jsp").forward(req, resp);
        } catch (Exception e) {
            throw new ServletException("Lỗi tải hóa đơn Admin", e);
        }
    }
}
