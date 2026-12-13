package controller.user;

import dal.*;
import jakarta.servlet.*;
import jakarta.servlet.http.*;
import java.io.*;
import java.util.*;
import model.*;

/**
 * Thành viên phụ trách: TV3 - Hung Chang
 * Controller hiển thị hóa đơn (Bill) chi tiết của khách hàng (/bill?orderId=...).
 */
public class UserBillController extends HttpServlet {

    /** Kiểm tra quyền sở hữu đơn đã hoàn thành hoặc đã thanh toán rồi hiển thị bill.jsp. */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        User account = (User) session.getAttribute("account");
        if (account == null) {
            response.sendRedirect(request.getContextPath() + "/views/common/login.jsp");
            return;
        }

        long orderId = parseLong(request.getParameter("orderId"), -1);
        if (orderId <= 0) {
            response.sendRedirect(request.getContextPath() + "/my-orders");
            return;
        }

        OrderDAO orderDAO = new OrderDAO();
        Order order = orderDAO.getOrderByIdAndUser(orderId, account.getId());
        if (order == null) {
            response.sendRedirect(request.getContextPath() + "/my-orders");
            return;
        }

        Payment payment = new PaymentDAO().getPaymentByOrderId(orderId);
        boolean isPaid = payment != null && "paid".equalsIgnoreCase(payment.getStatus());
        if (!"completed".equals(order.getStatus()) && !isPaid) {
            response.sendRedirect(request.getContextPath() + "/my-orders");
            return;
        }

        List<OrderItem> orderItems = new OrderItemDAO().getOrderItems(orderId);

        request.setAttribute("order", order);
        request.setAttribute("bill", payment);
        request.setAttribute("orderItems", orderItems);
        request.getRequestDispatcher("/views/user/bill.jsp").forward(request, response);
    }

    /** Chuyển chuỗi sang số long an toàn, trả về fallback nếu không hợp lệ. */
    private long parseLong(String val, long fallback) {
        try {
            return Long.parseLong(val);
        } catch (NumberFormatException ex) {
            return fallback;
        }
    }
}
