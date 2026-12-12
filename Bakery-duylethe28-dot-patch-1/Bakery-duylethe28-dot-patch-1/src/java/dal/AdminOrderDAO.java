package dal;

import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * AdminOrderDAO - các truy vấn dành cho ADMIN: xem MỌI đơn hàng, chuyển trạng thái đơn,
 * hóa đơn (bill) và danh sách khách hàng. Kế thừa OrderDAO để dùng chung kết nối và hàm trừ kho.
 *
 * Mỗi bản ghi trả về là Map<String,Object> để JSP đọc trực tiếp bằng ${o.tenTruong}.
 * Chỉ được gọi từ các servlet dưới /admin/* (AuthFilter đã chặn người không phải admin).
 */
public class AdminOrderDAO extends OrderDAO {

    /**
     * DANH SÁCH TẤT CẢ ĐƠN HÀNG (mới nhất lên đầu) cho trang quản lý đơn.
     *
     * Luồng: SELECT orders JOIN users (tài khoản đặt) LEFT JOIN payments (cách thanh toán)
     *        -> tách cột shipping_address dạng "Tên | SĐT | Địa chỉ" thành 3 phần (parseReceiver)
     *
     * Các trường: orderId, customerName (người nhận), receiverPhone, shippingAddress, createdAt,
     *             totalAmount, status, paymentMethod, paid (true/false), billCode
     */
    public List<Map<String, Object>> listOrders() {
        List<Map<String, Object>> list = new ArrayList<>();
        String sql = "SELECT o.id, o.total_amount, o.status, o.created_at, o.shipping_address, "
                   + "       u.full_name, u.phone AS user_phone, "
                   + "       p.method, p.status AS pay_status, p.bill_code "
                   + "FROM orders o JOIN users u ON u.id = o.user_id "
                   + "LEFT JOIN payments p ON p.order_id = o.id "
                   + "ORDER BY o.created_at DESC, o.id DESC";
        try (PreparedStatement ps = connection.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                String[] r = parseReceiver(rs.getString("shipping_address"),
                        rs.getString("full_name"), rs.getString("user_phone"));
                Map<String, Object> m = new LinkedHashMap<>();
                m.put("orderId", rs.getLong("id"));
                m.put("customerName", r[0]);
                m.put("receiverPhone", r[1]);
                m.put("shippingAddress", r[2]);
                m.put("createdAt", rs.getTimestamp("created_at"));
                m.put("totalAmount", rs.getLong("total_amount"));
                m.put("status", rs.getString("status"));
                m.put("paymentMethod", rs.getString("method"));
                m.put("paid", "paid".equals(rs.getString("pay_status")));
                m.put("billCode", rs.getString("bill_code"));
                list.add(m);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    /**
     * CÁC MÓN CỦA MỌI ĐƠN - dùng cho nút "Xem món" (cửa sổ chi tiết đơn).
     *
     * Luồng: 1 câu SELECT order_items JOIN products, gom theo order_id.
     * Mỗi món: name, opt (tùy chọn), qty, price, stock (tồn kho; -1 nếu là sản phẩm ẩn không quản lý kho)
     */
    public Map<Long, List<Map<String, Object>>> itemsByOrder() {
        Map<Long, List<Map<String, Object>>> map = new HashMap<>();
        String sql = "SELECT oi.order_id, pr.name, oi.selected_option, oi.quantity, oi.unit_price, "
                   + "       pr.stock, pr.is_active "
                   + "FROM order_items oi JOIN products pr ON pr.id = oi.product_id ORDER BY oi.id";
        try (PreparedStatement ps = connection.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Map<String, Object> it = new LinkedHashMap<>();
                it.put("name", rs.getString("name"));
                it.put("opt", rs.getString("selected_option") == null ? "" : rs.getString("selected_option"));
                it.put("qty", rs.getInt("quantity"));
                it.put("price", rs.getLong("unit_price"));
                it.put("stock", rs.getBoolean("is_active") ? rs.getInt("stock") : -1);
                map.computeIfAbsent(rs.getLong("order_id"), k -> new ArrayList<>()).add(it);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return map;
    }

    /**
     * CHUYỂN TRẠNG THÁI ĐƠN (Admin bấm Xác nhận / Giao hàng / Hoàn thành / Hủy).
     *
     * Quy trình hợp lệ: pending -> confirmed | cancelled ; confirmed -> shipping ; shipping -> completed
     * Luồng (cùng 1 transaction): 1) Đọc trạng thái hiện tại, kiểm tra bước chuyển có hợp lệ không
     *        2) UPDATE orders ... WHERE id = ? AND status = trạng thái cũ (tránh 2 admin bấm cùng lúc)
     *        3) -> confirmed : trừ kho các sản phẩm đang bán (thiếu hàng thì hủy thao tác);
     *                          đơn QR (payos) được đánh dấu đã thanh toán (admin đã đối soát tiền)
     *           -> completed : đơn tiền mặt được đánh dấu đã thu tiền, ghi giờ thanh toán
     *           -> cancelled : đơn đã thanh toán (QR) chuyển payments sang 'refunded' (cần hoàn tiền)
     *
     * @return null nếu thành công, ngược lại là câu thông báo lỗi để hiện cho admin
     */
    public String updateStatus(long orderId, String newStatus) {
        boolean oldAutoCommit = true;
        try {
            oldAutoCommit = connection.getAutoCommit();
            connection.setAutoCommit(false);

            String current = null;
            try (PreparedStatement ps = connection.prepareStatement("SELECT status FROM orders WHERE id = ?")) {
                ps.setLong(1, orderId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        current = rs.getString(1);
                    }
                }
            }
            if (current == null) {
                connection.rollback();
                return "Không tìm thấy đơn hàng.";
            }
            if (!isValidTransition(current, newStatus)) {
                connection.rollback();
                return "Không thể chuyển đơn từ \"" + current + "\" sang \"" + newStatus + "\".";
            }

            try (PreparedStatement ps = connection.prepareStatement(
                    "UPDATE orders SET status = ? WHERE id = ? AND status = ?")) {
                ps.setString(1, newStatus);
                ps.setLong(2, orderId);
                ps.setString(3, current);
                if (ps.executeUpdate() == 0) {
                    connection.rollback();
                    return "Đơn hàng vừa được cập nhật bởi người khác, vui lòng tải lại trang.";
                }
            }

            if ("confirmed".equals(newStatus)) {
                String stockError = deductStock(orderId);
                if (stockError != null) {
                    connection.rollback();
                    return stockError;
                }
                setPaid(orderId, "payos");
            } else if ("completed".equals(newStatus)) {
                setPaid(orderId, null);
            } else if ("cancelled".equals(newStatus)) {
                try (PreparedStatement ps = connection.prepareStatement(
                        "UPDATE payments SET status = 'refunded' WHERE order_id = ? AND status = 'paid'")) {
                    ps.setLong(1, orderId);
                    ps.executeUpdate();
                }
            }

            connection.commit();
            return null;
        } catch (Exception e) {
            e.printStackTrace();
            try {
                connection.rollback();
            } catch (Exception ignore) {
            }
            return "Lỗi hệ thống khi cập nhật đơn hàng.";
        } finally {
            try {
                connection.setAutoCommit(oldAutoCommit);
            } catch (Exception ignore) {
            }
        }
    }

    /**
     * DANH SÁCH HÓA ĐƠN - các đơn đã HOÀN THÀNH (mới nhất lên đầu).
     * Các trường: billCode, orderId, customerName, paymentMethod, completedAt, amount
     */
    public List<Map<String, Object>> listBills() {
        List<Map<String, Object>> list = new ArrayList<>();
        String sql = "SELECT o.id, o.created_at, o.shipping_address, u.full_name, u.phone AS user_phone, "
                   + "       p.bill_code, p.method, p.amount, p.paid_at "
                   + "FROM orders o JOIN users u ON u.id = o.user_id "
                   + "JOIN payments p ON p.order_id = o.id "
                   + "WHERE o.status = 'completed' "
                   + "ORDER BY COALESCE(p.paid_at, o.created_at) DESC, o.id DESC";
        try (PreparedStatement ps = connection.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                String[] r = parseReceiver(rs.getString("shipping_address"),
                        rs.getString("full_name"), rs.getString("user_phone"));
                Timestamp done = rs.getTimestamp("paid_at") != null ? rs.getTimestamp("paid_at") : rs.getTimestamp("created_at");
                Map<String, Object> m = new LinkedHashMap<>();
                m.put("billCode", rs.getString("bill_code"));
                m.put("orderId", rs.getLong("id"));
                m.put("customerName", r[0]);
                m.put("paymentMethod", rs.getString("method"));
                m.put("completedAt", done);
                m.put("amount", rs.getLong("amount"));
                list.add(m);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    /**
     * CHI TIẾT 1 HÓA ĐƠN để xem / in.
     *
     * Luồng: 1) SELECT đơn + thanh toán theo orderId  2) SELECT các món của đơn
     * Các trường: billCode, orderId, date, customer, phone, address, methodLabel, payLabel, total,
     *             items (danh sách: productName, selectedOption, quantity, unitPrice)
     *
     * @return null nếu không có đơn này
     */
    public Map<String, Object> getBill(long orderId) {
        String sql = "SELECT o.id, o.created_at, o.shipping_address, u.full_name, u.phone AS user_phone, "
                   + "       p.bill_code, p.method, p.status AS pay_status, p.amount, p.paid_at "
                   + "FROM orders o JOIN users u ON u.id = o.user_id "
                   + "LEFT JOIN payments p ON p.order_id = o.id WHERE o.id = ?";
        try (PreparedStatement ps = connection.prepareStatement(sql)) {
            ps.setLong(1, orderId);
            try (ResultSet rs = ps.executeQuery()) {
                if (!rs.next()) {
                    return null;
                }
                String[] r = parseReceiver(rs.getString("shipping_address"),
                        rs.getString("full_name"), rs.getString("user_phone"));
                String method = rs.getString("method");
                String payStatus = rs.getString("pay_status");
                Map<String, Object> m = new LinkedHashMap<>();
                m.put("billCode", rs.getString("bill_code"));
                m.put("orderId", rs.getLong("id"));
                m.put("date", rs.getTimestamp("paid_at") != null ? rs.getTimestamp("paid_at") : rs.getTimestamp("created_at"));
                m.put("customer", r[0]);
                m.put("phone", r[1]);
                m.put("address", r[2]);
                m.put("methodLabel", "payos".equals(method) ? "Thanh toán QR" : "Tiền mặt");
                m.put("payLabel", "paid".equals(payStatus) ? "Đã thanh toán"
                        : "refunded".equals(payStatus) ? "Đã hoàn tiền" : "Chưa thanh toán");
                m.put("total", rs.getLong("amount"));
                m.put("items", billItems(orderId));
                return m;
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    /** Các món của 1 hóa đơn (hàm nội bộ của getBill). */
    private List<Map<String, Object>> billItems(long orderId) throws Exception {
        List<Map<String, Object>> items = new ArrayList<>();
        String sql = "SELECT pr.name, oi.selected_option, oi.quantity, oi.unit_price "
                   + "FROM order_items oi JOIN products pr ON pr.id = oi.product_id "
                   + "WHERE oi.order_id = ? ORDER BY oi.id";
        try (PreparedStatement ps = connection.prepareStatement(sql)) {
            ps.setLong(1, orderId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> it = new LinkedHashMap<>();
                    it.put("productName", rs.getString("name"));
                    it.put("selectedOption", rs.getString("selected_option"));
                    it.put("quantity", rs.getInt("quantity"));
                    it.put("unitPrice", rs.getLong("unit_price"));
                    items.add(it);
                }
            }
        }
        return items;
    }

    /**
     * DANH SÁCH TÀI KHOẢN cho trang quản lý khách hàng (không gồm tài khoản khách id = 0).
     * Các trường: userId, fullName (= tên đăng nhập), email, phone, role, createdAt
     */
    public List<Map<String, Object>> listUsers() {
        List<Map<String, Object>> list = new ArrayList<>();
        String sql = "SELECT id, full_name, email, phone, role, created_at FROM users WHERE id <> 0 ORDER BY id";
        try (PreparedStatement ps = connection.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Map<String, Object> m = new LinkedHashMap<>();
                m.put("userId", rs.getLong("id"));
                m.put("fullName", rs.getString("full_name"));
                m.put("email", rs.getString("email"));
                m.put("phone", rs.getString("phone"));
                m.put("role", rs.getString("role"));
                m.put("createdAt", rs.getTimestamp("created_at"));
                list.add(m);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    /** Kiểm tra bước chuyển trạng thái có nằm trong quy trình cho phép không. */
    private boolean isValidTransition(String from, String to) {
        switch (from) {
            case "pending":   return "confirmed".equals(to) || "cancelled".equals(to);
            case "confirmed": return "shipping".equals(to);
            case "shipping":  return "completed".equals(to);
            default:          return false; // completed / cancelled là trạng thái đã đóng
        }
    }

    /**
     * Đánh dấu thanh toán của đơn là 'paid' (ghi giờ thanh toán) nếu đang 'unpaid'.
     * @param onlyMethod chỉ áp dụng cho phương thức này ('payos'); null = áp dụng cho mọi phương thức
     */
    private void setPaid(long orderId, String onlyMethod) throws Exception {
        String sql = "UPDATE payments SET status = 'paid', paid_at = ? WHERE order_id = ? AND status = 'unpaid'"
                   + (onlyMethod == null ? "" : " AND method = ?");
        try (PreparedStatement ps = connection.prepareStatement(sql)) {
            ps.setTimestamp(1, new Timestamp(System.currentTimeMillis()));
            ps.setLong(2, orderId);
            if (onlyMethod != null) {
                ps.setString(3, onlyMethod);
            }
            ps.executeUpdate();
        }
    }

    /**
     * Tách cột shipping_address dạng "Tên người nhận | SĐT | Địa chỉ" thành 3 phần.
     * Dữ liệu cũ không theo dạng này thì lấy tên + SĐT của tài khoản và giữ nguyên địa chỉ.
     *
     * @return mảng {tên người nhận, SĐT, địa chỉ}
     */
    private String[] parseReceiver(String shippingAddress, String accountName, String accountPhone) {
        if (shippingAddress != null) {
            String[] parts = shippingAddress.split(" \\| ", 3);
            if (parts.length == 3) {
                return new String[]{parts[0], parts[1], parts[2]};
            }
        }
        return new String[]{accountName, accountPhone == null ? "—" : accountPhone,
                shippingAddress == null ? "" : shippingAddress};
    }
}
