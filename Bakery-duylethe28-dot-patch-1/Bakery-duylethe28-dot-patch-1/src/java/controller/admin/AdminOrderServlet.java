package controller.admin;

import controller.user.PaymentServlet;
import dal.AdminOrderDAO;
import dal.OrderDAO;
import java.io.IOException;
import java.util.List;
import java.util.Map;
import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import util.JsonUtil;
import util.ValidationUtil;

/**
 * AdminOrderServlet - quản lý ĐƠN HÀNG cho Admin (AuthFilter đã chặn mọi người không phải admin vào /admin/*).
 *
 *   GET  /admin/orders                -> danh sách TẤT CẢ đơn của mọi khách (manage-orders.jsp)
 *   POST /admin/orders/update-status  -> chuyển trạng thái đơn (form trong manage-orders.jsp)
 *   POST /admin/orders/create         -> tạo đơn mua TẠI TIỆM (cửa sổ "+ Tạo đơn tại tiệm"), trả JSON
 */
@WebServlet(name = "AdminOrderServlet",
        urlPatterns = {"/admin/orders", "/admin/orders/update-status", "/admin/orders/create"})
public class AdminOrderServlet extends HttpServlet {

    private final String ORDERS_PAGE = "/views/admin/manage-orders.jsp";
    private final long WALK_IN_USER_ID = 0; // đơn tại tiệm ghi dưới tài khoản "Khách" id 0

    /**
     * Phương thức GET: mở trang quản lý đơn.
     *
     * Luồng: 1) AdminOrderDAO.listOrders() lấy mọi đơn  2) itemsByOrder() lấy các món của từng đơn
     *        3) Đặt vào request: orders (cho bảng), orderItemsJson (cho nút "Xem món"), adminLoaded
     *        4) Forward sang manage-orders.jsp
     */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        AdminOrderDAO dao = new AdminOrderDAO();
        request.setAttribute("orders", dao.listOrders());
        request.setAttribute("orderItemsJson", itemsToJson(dao.itemsByOrder()));
        request.setAttribute("adminLoaded", true);
        RequestDispatcher rd = request.getRequestDispatcher(ORDERS_PAGE);
        rd.forward(request, response);
    }

    /**
     * Phương thức POST: tùy đường dẫn mà chuyển trạng thái đơn hoặc tạo đơn tại tiệm.
     */
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        if ("/admin/orders/create".equals(request.getServletPath())) {
            createInStoreOrder(request, response);
        } else {
            updateStatus(request, response);
        }
    }

    /**
     * Chuyển trạng thái đơn.
     *
     * Luồng: 1) Đọc orderId, status từ form  2) AdminOrderDAO.updateStatus() kiểm tra quy trình + trừ kho
     *        3) Lưu thông báo vào session "adminMessage" (manage-orders.jsp hiện rồi xóa)
     *        4) Redirect về /admin/orders (F5 không gửi lại form)
     */
    private void updateStatus(HttpServletRequest request, HttpServletResponse response) throws IOException {
        String message;
        try {
            long orderId = Long.parseLong(request.getParameter("orderId"));
            String status = request.getParameter("status");
            String error = new AdminOrderDAO().updateStatus(orderId, status);
            message = (error == null)
                    ? "Đã cập nhật đơn #DL-" + orderId + " sang trạng thái \"" + statusLabel(status) + "\"."
                    : "Không thực hiện được: " + error;
        } catch (NumberFormatException e) {
            message = "Không thực hiện được: mã đơn không hợp lệ.";
        }
        request.getSession().setAttribute("adminMessage", message);
        response.sendRedirect(request.getContextPath() + "/admin/orders");
    }

    /**
     * Tạo đơn mua tại tiệm (khách trả tiền và nhận bánh ngay).
     *
     * Luồng: 1) Đọc tên khách, SĐT, phương thức (cash | payos), danh sách món  2) Kiểm tra định dạng
     *        3) OrderDAO.createOrder(...) với trạng thái 'completed' + 'paid' (trừ kho trong transaction)
     *        4) Trả JSON {"ok":true,"orderId":..,"billCode":".."} để trang chuyển sang xem hóa đơn
     */
    private void createInStoreOrder(HttpServletRequest request, HttpServletResponse response) throws IOException {
        response.setContentType("application/json;charset=UTF-8");
        String name = ValidationUtil.normalizeSpaces(request.getParameter("customer"));
        String phone = ValidationUtil.normalizeSpaces(request.getParameter("phone"));
        String method = request.getParameter("method");

        if (!ValidationUtil.isValidName(name)) {
            fail(response, "Tên khách chỉ gồm chữ cái và khoảng trắng, không chứa số hay ký tự đặc biệt.");
            return;
        }
        if (!phone.isEmpty() && !ValidationUtil.isValidPhone(phone)) {
            fail(response, "Số điện thoại phải gồm đúng 10 chữ số và bắt đầu bằng 0.");
            return;
        }
        if (!"cash".equals(method) && !"payos".equals(method)) {
            fail(response, "Phương thức thanh toán không hợp lệ.");
            return;
        }
        List<OrderDAO.OrderLine> lines = PaymentServlet.readItems(request);
        if (lines == null) {
            fail(response, "Đơn chưa có món hoặc dữ liệu món không hợp lệ.");
            return;
        }

        OrderDAO dao = new OrderDAO();
        String address = name + " | " + (phone.isEmpty() ? "—" : phone) + " | Mua tại tiệm";
        OrderDAO.OrderRow order = dao.createOrder(WALK_IN_USER_ID, address, null, method, lines, "completed", "paid");
        if (order == null) {
            fail(response, dao.lastError != null ? dao.lastError : "Không lưu được đơn, vui lòng thử lại.");
            return;
        }
        response.getWriter().write("{\"ok\":true,\"orderId\":" + order.id
                + ",\"billCode\":" + JsonUtil.quote(order.billCode) + "}");
    }

    /** Trả JSON báo lỗi cho trang quản lý đơn. */
    private void fail(HttpServletResponse response, String message) throws IOException {
        response.getWriter().write("{\"ok\":false,\"message\":" + JsonUtil.quote(message) + "}");
    }

    /** Tên trạng thái tiếng Việt để hiện thông báo. */
    private String statusLabel(String status) {
        if ("confirmed".equals(status)) return "Đã xác nhận";
        if ("shipping".equals(status)) return "Đang giao";
        if ("completed".equals(status)) return "Hoàn thành";
        if ("cancelled".equals(status)) return "Đã hủy";
        return String.valueOf(status);
    }

    /**
     * Ghép các món của mọi đơn thành 1 đối tượng JSON: {"12":[{name,opt,qty,price,stock},...], ...}
     * để JavaScript trong manage-orders.jsp dùng cho nút "Xem món".
     */
    private String itemsToJson(Map<Long, List<Map<String, Object>>> items) {
        StringBuilder sb = new StringBuilder("{");
        boolean firstOrder = true;
        for (Map.Entry<Long, List<Map<String, Object>>> e : items.entrySet()) {
            if (!firstOrder) {
                sb.append(',');
            }
            firstOrder = false;
            sb.append('"').append(e.getKey()).append("\":[");
            boolean first = true;
            for (Map<String, Object> it : e.getValue()) {
                if (!first) {
                    sb.append(',');
                }
                first = false;
                sb.append("{\"name\":").append(JsonUtil.quote((String) it.get("name")))
                  .append(",\"opt\":").append(JsonUtil.quote((String) it.get("opt")))
                  .append(",\"qty\":").append(it.get("qty"))
                  .append(",\"price\":").append(it.get("price"))
                  .append(",\"stock\":").append(it.get("stock")).append('}');
            }
            sb.append(']');
        }
        return sb.append('}').toString();
    }
}
