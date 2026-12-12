package controller.user;

import dal.OrderDAO;
import java.io.IOException;
import java.util.ArrayList;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import model.User;
import util.JsonUtil;
import util.ValidationUtil;

/**
 * PaymentServlet - nhận đơn đặt hàng từ trang thanh toán (payment.jsp) tại /payment và lưu vào DB.
 *
 * Trang payment.jsp gửi bằng fetch (POST) và nhận về JSON:
 *   thành công: {"ok":true,"billCode":"BILL-...","total":123000}
 *   thất bại  : {"ok":false,"message":"...","needLogin":true/false}
 *
 * Cho phép cả khách (tài khoản id 0) đặt hàng; người chưa đăng nhập cũng chưa chọn "khách" thì bị yêu cầu đăng nhập,
 * vì orders.user_id bắt buộc có.
 */
@WebServlet(name = "PaymentServlet", urlPatterns = {"/payment"})
public class PaymentServlet extends HttpServlet {

    private final String PAYMENT_PAGE = "/views/user/payment.jsp";

    /**
     * Phương thức GET: ai gõ thẳng /payment thì chuyển về trang thanh toán.
     */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.sendRedirect(request.getContextPath() + PAYMENT_PAGE);
    }

    /**
     * Phương thức POST: khách bấm "Đặt hàng".
     *
     * Luồng: 1) Lấy User trong session; chưa có -> trả lỗi kèm needLogin
     *        2) Đọc thông tin nhận hàng (fullName, phone, shippingAddress, note, method)
     *        3) Kiểm tra định dạng bằng ValidationUtil (tên người nhận, SĐT, địa chỉ)
     *        4) Đọc danh sách sản phẩm từ các tham số lặp itemName / itemQty / itemPrice
     *        5) Tên người nhận + SĐT được gộp vào cột shipping_address: "Tên | SĐT | Địa chỉ"
     *        6) OrderDAO.createOrder() lưu DB -> trả JSON kết quả cho trang payment.jsp
     */
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setContentType("application/json;charset=UTF-8");

        HttpSession session = request.getSession(false);
        User account = (session == null) ? null : (User) session.getAttribute("account");
        if (account == null) {
            fail(response, "Vui lòng đăng nhập hoặc chọn \"Tiếp tục với tư cách khách\" để đặt hàng.", true);
            return;
        }

        String fullName = ValidationUtil.normalizeSpaces(request.getParameter("fullName"));
        String phone = ValidationUtil.normalizeSpaces(request.getParameter("phone"));
        String address = ValidationUtil.normalizeSpaces(request.getParameter("shippingAddress"));
        String note = ValidationUtil.normalizeSpaces(request.getParameter("note"));
        String method = request.getParameter("method");

        if (!ValidationUtil.isValidName(fullName)) {
            fail(response, "Tên người nhận chỉ gồm chữ cái và khoảng trắng, không chứa số hay ký tự đặc biệt.", false);
            return;
        }
        if (!ValidationUtil.isValidPhone(phone)) {
            fail(response, "Số điện thoại phải gồm đúng 10 chữ số và bắt đầu bằng 0.", false);
            return;
        }
        if (!ValidationUtil.isValidAddress(address)) {
            fail(response, "Địa chỉ giao hàng không hợp lệ (cần có chữ, không chỉ toàn số).", false);
            return;
        }
        if (note.length() > 300) {
            fail(response, "Ghi chú tối đa 300 ký tự.", false);
            return;
        }
        if (!"cash".equals(method) && !"payos".equals(method)) {
            fail(response, "Phương thức thanh toán không hợp lệ.", false);
            return;
        }

        List<OrderDAO.OrderLine> lines = readItems(request);
        if (lines == null) {
            fail(response, "Giỏ hàng trống hoặc dữ liệu sản phẩm không hợp lệ.", false);
            return;
        }

        String shippingAddress = fullName + " | " + phone + " | " + address;
        OrderDAO dao = new OrderDAO();
        OrderDAO.OrderRow order = dao.createOrder(account.getId(), shippingAddress,
                note.isEmpty() ? null : note, method, lines);
        if (order == null) {
            fail(response, "Không lưu được đơn hàng, vui lòng thử lại.", false);
            return;
        }

        response.getWriter().write("{\"ok\":true,\"billCode\":" + JsonUtil.quote(order.billCode)
                + ",\"total\":" + order.total + "}");
    }

    /**
     * Đọc & kiểm tra danh sách sản phẩm trong giỏ.
     *
     * Luồng: getParameterValues() lấy 3 mảng cùng độ dài (tên, số lượng, đơn giá)
     *        -> mỗi dòng: tên 1-200 ký tự, số lượng 1-999, giá 0 đến 100 triệu.
     *
     * @return danh sách dòng hàng, hoặc null nếu dữ liệu sai / giỏ trống (tối đa 50 dòng)
     */
    public static List<OrderDAO.OrderLine> readItems(HttpServletRequest request) {
        String[] names = request.getParameterValues("itemName");
        String[] qtys = request.getParameterValues("itemQty");
        String[] prices = request.getParameterValues("itemPrice");
        if (names == null || qtys == null || prices == null
                || names.length == 0 || names.length > 50
                || names.length != qtys.length || names.length != prices.length) {
            return null;
        }
        List<OrderDAO.OrderLine> lines = new ArrayList<>();
        try {
            for (int i = 0; i < names.length; i++) {
                String name = ValidationUtil.normalizeSpaces(names[i]);
                int qty = Integer.parseInt(qtys[i].trim());
                long price = Math.round(Double.parseDouble(prices[i].trim()));
                if (name.isEmpty() || name.length() > 200 || qty < 1 || qty > 999
                        || price < 0 || price > 100_000_000L) {
                    return null;
                }
                lines.add(new OrderDAO.OrderLine(name, qty, price));
            }
        } catch (NumberFormatException e) {
            return null;
        }
        return lines;
    }

    /** Trả về JSON báo lỗi cho trang payment.jsp. */
    private void fail(HttpServletResponse response, String message, boolean needLogin) throws IOException {
        response.getWriter().write("{\"ok\":false,\"message\":" + JsonUtil.quote(message)
                + ",\"needLogin\":" + needLogin + "}");
    }
}
