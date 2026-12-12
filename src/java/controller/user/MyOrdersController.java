package controller.user;

import dal.*;
import jakarta.servlet.*;
import jakarta.servlet.http.*;
import java.io.*;
import java.util.*;
import model.*;

/**
 * Thành viên phụ trách: TV3 - Hung Chang
 * Controller quản lý danh sách đơn hàng của khách hàng (/my-orders) và hủy đơn đang chờ.
 */
public class MyOrdersController extends HttpServlet {

    /** Lấy danh sách đơn hàng của tài khoản đang đăng nhập và hiển thị my-orders.jsp. */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        User account = (User) session.getAttribute("account");
        if (account == null) {
            response.sendRedirect(request.getContextPath() + "/views/common/login.jsp");
            return;
        }

        OrderDAO orderDAO = new OrderDAO();
        List<Order> orders = orderDAO.getOrdersByUserId(account.getId());
        request.setAttribute("orders", orders);
        request.getRequestDispatcher("/views/user/my-orders.jsp").forward(request, response);
    }

    /** Xử lý yêu cầu hủy đơn hàng đang ở trạng thái chờ xác nhận (pending). */
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        User account = (User) session.getAttribute("account");
        if (account == null) {
            response.sendRedirect(request.getContextPath() + "/views/common/login.jsp");
            return;
        }

        String action = request.getParameter("action");
        if ("cancel".equals(action)) {
            long orderId = parseLong(request.getParameter("orderId"), -1);
            if (orderId > 0) {
                boolean ok = new OrderDAO().cancelPendingOrder(orderId, account.getId());
                if (ok && "1".equals(request.getParameter("restoreCart"))) {
                    CartDAO cartDAO = new CartDAO();
                    List<OrderItem> items = new OrderItemDAO().getOrderItems(orderId);
                    for (OrderItem it : items) {
                        cartDAO.addToCart(account.getId(), it.getProductId(), it.getSelectedOption(), it.getQuantity());
                    }
                    session.setAttribute("cartCount", cartDAO.countCartItems(account.getId()));
                    session.setAttribute("cartError", "Đã hủy thanh toán QR cho đơn #DL-" + orderId + " và khôi phục sản phẩm vào giỏ hàng.");
                    response.sendRedirect(request.getContextPath() + "/cart");
                    return;
                }
                if (ok) {
                    session.setAttribute("orderMessage", "Đã hủy đơn hàng #DL-" + orderId + ".");
                }
            }
        }
        response.sendRedirect(request.getContextPath() + "/my-orders");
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
