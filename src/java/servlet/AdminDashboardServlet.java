package servlet;

import dao.DashboardDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import util.AdminAuth;

import java.io.IOException;
import java.util.Map;

/**
 * Thành viên 4 - Admin Dashboard: KPI + dữ liệu biểu đồ thu nhập.
 * URL: /admin/dashboard  ->  views/admin/dashboard.jsp
 */
@WebServlet("/admin/dashboard")
public class AdminDashboardServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        if (!AdminAuth.isAdmin(req)) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Chỉ Admin mới có quyền xem Dashboard.");
            return;
        }
        try (DashboardDAO dao = new DashboardDAO()) {
            Map<String, Integer> counts = dao.getOrderCountsByStatus();
            req.setAttribute("totalRevenue", dao.getTotalRevenue());
            req.setAttribute("totalProducts", dao.getTotalProducts());
            req.setAttribute("totalUsers", dao.getTotalCustomers());
            req.setAttribute("pendingCount", counts.getOrDefault("pending", 0));
            req.setAttribute("confirmedCount", counts.getOrDefault("confirmed", 0));
            req.setAttribute("shippingCount", counts.getOrDefault("shipping", 0));
            req.setAttribute("completedCount", counts.getOrDefault("completed", 0));
            req.setAttribute("recentOrders", dao.getRecentOrders(5));
            req.setAttribute("chartJson", dao.getIncomeChartJson());
            req.setAttribute("dashboardLoaded", Boolean.TRUE);
            req.getRequestDispatcher("/views/admin/dashboard.jsp").forward(req, resp);
        } catch (Exception e) {
            throw new ServletException("Lỗi tải Admin Dashboard", e);
        }
    }
}
