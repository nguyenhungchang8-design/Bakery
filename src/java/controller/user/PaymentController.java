package controller.user;

import dal.*;
import jakarta.servlet.*;
import jakarta.servlet.http.*;
import java.io.*;
import java.math.BigDecimal;
import java.util.*;
import model.*;
import util.*;

/**
 * Thành viên phụ trách: TV3 - Hung Chang
 * Controller xử lý trang thanh toán (payment.jsp), đặt hàng tiền mặt và tạo/kiểm tra QR PayOS.
 */
public class PaymentController extends HttpServlet {

    /** Hiển thị trang thanh toán hoặc kiểm tra trạng thái thanh toán PayOS (polling / return / cancel). */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        User account = (User) session.getAttribute("account");
        if (account == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        String action = request.getParameter("action");
        if ("checkPayosStatus".equals(action)) {
            long orderCode = parseLong(request.getParameter("orderCode"), -1);
            boolean paid = false;
            if (orderCode > 0) {
                PayOSService payos = new PayOSService(getServletContext());
                paid = payos.isOrderPaidOnPayOS(orderCode);
                if (paid) {
                    new PaymentDAO().markPaid(orderCode, "PAYOS-" + orderCode);
                }
            }
            response.setContentType("application/json;charset=UTF-8");
            response.getWriter().write("{\"paid\":" + paid + "}");
            return;
        }
        if ("payosReturn".equals(action)) {
            long orderCode = parseLong(request.getParameter("orderCode"), -1);
            if (orderCode > 0) {
                PayOSService payos = new PayOSService(getServletContext());
                if (payos.isOrderPaidOnPayOS(orderCode)) {
                    new PaymentDAO().markPaid(orderCode, "PAYOS-" + orderCode);
                }
            }
            response.sendRedirect(request.getContextPath() + "/my-orders");
            return;
        }
        if ("payosCancel".equals(action)) {
            response.sendRedirect(request.getContextPath() + "/my-orders");
            return;
        }

        CartDAO cartDAO = new CartDAO();
        List<CartItem> cartItems = cartDAO.getCartByUserId(account.getId());
        if (cartItems.isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/cart");
            return;
        }

        BigDecimal cartTotal = BigDecimal.ZERO;
        for (CartItem item : cartItems) {
            if (item.getProductPrice() != null) {
                cartTotal = cartTotal.add(item.getProductPrice().multiply(BigDecimal.valueOf(item.getQuantity())));
            }
        }

        request.setAttribute("cartItems", cartItems);
        request.setAttribute("cartTotal", cartTotal);
        request.getRequestDispatcher("/views/user/payment.jsp").forward(request, response);
    }

    /** Nhận form đặt hàng: tạo đơn trong DB và sinh QR PayOS (hoặc chuyển sang đơn hàng nếu trả tiền mặt). */
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession();
        User account = (User) session.getAttribute("account");
        if (account == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        CartDAO cartDAO = new CartDAO();
        List<CartItem> cartItems = cartDAO.getCartByUserId(account.getId());
        if (cartItems.isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/cart");
            return;
        }

        String method = "payos".equalsIgnoreCase(request.getParameter("method")) ? "payos" : "cash";
        String shippingAddress = ValidationUtil.normalizeSpaces(request.getParameter("shippingAddress"));
        String note = ValidationUtil.normalizeSpaces(request.getParameter("note"));

        if (shippingAddress.isEmpty() || shippingAddress.length() > 300) {
            request.setAttribute("checkoutError", "Vui lòng nhập địa chỉ giao hàng hợp lệ (tối đa 300 ký tự).");
            doGet(request, response);
            return;
        }
        if (note.length() > 300) {
            request.setAttribute("checkoutError", "Ghi chú đơn hàng không được vượt quá 300 ký tự.");
            doGet(request, response);
            return;
        }

        PayOSService payos = new PayOSService(getServletContext());
        boolean markPaidNow = "payos".equals(method) && !payos.isConfigured();

        OrderDAO orderDAO = new OrderDAO();
        long orderId = orderDAO.createOrderFromCart(account.getId(), shippingAddress, note, method, cartItems, markPaidNow);
        if (orderId <= 0) {
            request.setAttribute("checkoutError", "Không thể đặt hàng. Vui lòng kiểm tra lại tồn kho sản phẩm.");
            doGet(request, response);
            return;
        }

        session.setAttribute("cartCount", 0);

        if ("payos".equals(method)) {
            Order createdOrder = orderDAO.getOrderByIdAndUser(orderId, account.getId());
            Payment payment = new PaymentDAO().getPaymentByOrderId(orderId);
            if (payos.isConfigured() && createdOrder != null) {
                long amountVnd = createdOrder.getTotalAmount().longValue();
                PayOSService.PayOSPaymentData payosData = payos.createPaymentData(orderId, amountVnd, "Dolce Lemaire DH" + orderId);
                if (payosData != null) {
                    request.setAttribute("payosData", payosData);
                }
            }
            request.setAttribute("qrOrder", createdOrder);
            request.setAttribute("qrPayment", payment);
            request.getRequestDispatcher("/views/user/payment.jsp").forward(request, response);
            return;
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
