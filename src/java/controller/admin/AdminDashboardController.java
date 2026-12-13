package controller.admin;

import dal.*;
import jakarta.servlet.*;
import jakarta.servlet.http.*;
import java.io.*;
import java.util.*;
import util.*;

/**
 * Thành viên phụ trách: TV4 - Huy
 * Admin Dashboard: KPI + dữ liệu biểu đồ thu nhập.
 * URL: /admin/dashboard  ->  views/admin/dashboard.jsp
 */
public class AdminDashboardController extends HttpServlet {

    /** Tải số liệu KPI, trạng thái đơn, đơn mới nhất và JSON biểu đồ cho Dashboard. */
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        if (!SessionUtil.isAdmin(req)) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Chỉ Admin mới có quyền xem Dashboard.");
            return;
        }
        try (ProductDAO productDAO = new ProductDAO()) {
            PaymentDAO paymentDAO = new PaymentDAO();
            OrderDAO orderDAO = new OrderDAO();
            UserDAO userDAO = new UserDAO();

            Map<String, Integer> counts = orderDAO.getOrderCountsByStatus();
            req.setAttribute("totalRevenue", paymentDAO.getTotalRevenue());
            req.setAttribute("totalProducts", productDAO.getTotalProducts());
            req.setAttribute("totalUsers", userDAO.getTotalCustomers());
            req.setAttribute("pendingCount", counts.getOrDefault("pending", 0));
            req.setAttribute("confirmedCount", counts.getOrDefault("confirmed", 0));
            req.setAttribute("shippingCount", counts.getOrDefault("shipping", 0));
            req.setAttribute("completedCount", counts.getOrDefault("completed", 0));
            req.setAttribute("recentOrders", orderDAO.getRecentOrders(5));
            req.setAttribute("chartJson", paymentDAO.getIncomeChartJson());
            req.setAttribute("dashboardLoaded", Boolean.TRUE);
            req.getRequestDispatcher("/views/admin/dashboard.jsp").forward(req, resp);
        } catch (Exception e) {
            throw new ServletException("Lỗi tải Admin Dashboard", e);
        }
    }
}
