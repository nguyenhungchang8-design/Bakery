package controller.admin;

import dal.AdminOrderDAO;
import java.io.IOException;
import java.util.Map;
import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

/**
 * AdminBillServlet - quản lý HÓA ĐƠN cho Admin.
 *
 *   GET /admin/bills                 -> danh sách hóa đơn (các đơn đã hoàn thành) - manage-bills.jsp
 *   GET /admin/bills/detail?orderId= -> xem / in 1 hóa đơn - bill-detail.jsp
 */
@WebServlet(name = "AdminBillServlet", urlPatterns = {"/admin/bills", "/admin/bills/detail"})
public class AdminBillServlet extends HttpServlet {

    /**
     * Phương thức GET.
     *
     * Luồng: - /admin/bills: AdminOrderDAO.listBills() -> đặt "bills" -> forward manage-bills.jsp
     *        - /admin/bills/detail: đọc orderId -> getBill() -> đặt "bill" và "orderItems" -> forward bill-detail.jsp
     *          (không có đơn hoặc orderId sai -> quay về danh sách hóa đơn)
     */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        AdminOrderDAO dao = new AdminOrderDAO();
        request.setAttribute("adminLoaded", true);

        if ("/admin/bills/detail".equals(request.getServletPath())) {
            Map<String, Object> bill = null;
            try {
                bill = dao.getBill(Long.parseLong(request.getParameter("orderId")));
            } catch (NumberFormatException e) {
                bill = null;
            }
            if (bill == null) {
                response.sendRedirect(request.getContextPath() + "/admin/bills");
                return;
            }
            request.setAttribute("bill", bill);
            request.setAttribute("orderItems", bill.get("items"));
            RequestDispatcher rd = request.getRequestDispatcher("/views/admin/bill-detail.jsp");
            rd.forward(request, response);
        } else {
            request.setAttribute("bills", dao.listBills());
            RequestDispatcher rd = request.getRequestDispatcher("/views/admin/manage-bills.jsp");
            rd.forward(request, response);
        }
    }
}
