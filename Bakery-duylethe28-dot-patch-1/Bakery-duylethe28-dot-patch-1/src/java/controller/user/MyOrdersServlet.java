package controller.user;

import dal.OrderDAO;
import java.io.IOException;
import java.util.List;
import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import model.User;
import util.JsonUtil;

/**
 * MyOrdersServlet - trang "Đơn hàng của tôi" tại /my-orders.
 *
 *   GET  /my-orders                          -> chỉ lấy đơn của tài khoản đang đăng nhập, hiện my-orders.jsp
 *   POST /my-orders (action=cancel&orderId=) -> hủy đơn của chính mình (chỉ khi đang chờ xác nhận)
 *
 * Trang đã được AuthFilter bảo vệ: chưa đăng nhập hoặc đang là khách thì bị chuyển về /login.
 */
@WebServlet(name = "MyOrdersServlet", urlPatterns = {"/my-orders"})
public class MyOrdersServlet extends HttpServlet {

    private final String ORDERS_PAGE = "/views/user/my-orders.jsp";

    /**
     * Phương thức GET: mở danh sách đơn hàng.
     *
     * Luồng: 1) Lấy User từ session
     *        2) OrderDAO.getOrdersByUser(user.getId()) -> chỉ đơn có user_id = id của user này
     *        3) Chuyển danh sách thành chuỗi JSON, đặt vào request "ordersJson"
     *        4) Forward sang my-orders.jsp để vẽ bảng
     */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User account = currentUser(request);
        if (account == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }
        List<OrderDAO.OrderRow> orders = new OrderDAO().getOrdersByUser(account.getId());
        request.setAttribute("ordersJson", toJson(orders));
        RequestDispatcher rd = request.getRequestDispatcher(ORDERS_PAGE);
        rd.forward(request, response);
    }

    /**
     * Phương thức POST: hủy đơn (trang my-orders.jsp gọi bằng fetch, nhận về JSON).
     *
     * Luồng: 1) Lấy User từ session  2) Đọc orderId
     *        3) OrderDAO.cancelOrder(userId, orderId): chỉ hủy được đơn của chính mình và còn 'pending'
     *        4) Trả {"ok":true} hoặc {"ok":false,"message":"..."}
     */
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setContentType("application/json;charset=UTF-8");

        User account = currentUser(request);
        if (account == null) {
            response.getWriter().write("{\"ok\":false,\"message\":\"Bạn cần đăng nhập.\"}");
            return;
        }

        boolean ok = false;
        if ("cancel".equals(request.getParameter("action"))) {
            try {
                long orderId = Long.parseLong(request.getParameter("orderId"));
                ok = new OrderDAO().cancelOrder(account.getId(), orderId);
            } catch (NumberFormatException e) {
                ok = false;
            }
        }
        response.getWriter().write(ok
                ? "{\"ok\":true}"
                : "{\"ok\":false,\"message\":\"Không hủy được đơn (đơn không tồn tại hoặc đã được xác nhận).\"}");
    }

    /** Lấy User đang đăng nhập từ session (null nếu chưa đăng nhập hoặc đang là khách). */
    private User currentUser(HttpServletRequest request) {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("guest") != null) {
            return null;
        }
        return (User) session.getAttribute("account");
    }

    /**
     * Ghép danh sách đơn thành mảng JSON cho JavaScript trong my-orders.jsp.
     * Mỗi đơn: id, code (mã bill), date, items, method (nhãn hiển thị), paid, total, status.
     */
    private String toJson(List<OrderDAO.OrderRow> orders) {
        StringBuilder sb = new StringBuilder("[");
        for (int i = 0; i < orders.size(); i++) {
            OrderDAO.OrderRow o = orders.get(i);
            boolean paid = "paid".equals(o.payStatus);
            String methodLabel;
            if ("payos".equals(o.method)) {
                methodLabel = paid ? "QR · Đã thanh toán" : "QR · Chờ xác nhận thanh toán";
            } else {
                methodLabel = paid ? "Tiền mặt · Đã thu" : "Tiền mặt · Thu khi giao";
            }
            if (i > 0) {
                sb.append(',');
            }
            sb.append("{\"id\":").append(o.id)
              .append(",\"code\":").append(JsonUtil.quote(o.billCode))
              .append(",\"date\":").append(JsonUtil.quote(o.createdAt))
              .append(",\"items\":").append(JsonUtil.quote(o.items))
              .append(",\"method\":").append(JsonUtil.quote(methodLabel))
              .append(",\"paid\":").append(paid)
              .append(",\"total\":").append(o.total)
              .append(",\"status\":").append(JsonUtil.quote(o.status))
              .append('}');
        }
        return sb.append(']').toString();
    }
}
