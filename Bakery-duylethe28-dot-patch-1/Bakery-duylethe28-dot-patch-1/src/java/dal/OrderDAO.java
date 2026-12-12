package dal;

import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Statement;
import java.sql.Timestamp;
import java.sql.Types;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Date;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/**
 * OrderDAO - làm việc với các bảng orders, order_items, payments (đặt hàng & xem đơn của khách).
 *
 * Quy tắc bảo mật: mọi hàm xem/hủy đơn đều lọc theo user_id của người đang đăng nhập,
 * nên mỗi tài khoản chỉ thấy và chỉ hủy được đơn của chính mình.
 */
public class OrderDAO extends DBContext {

    /** 1 dòng sản phẩm trong giỏ hàng khách gửi lên khi đặt hàng. */
    public static class OrderLine {
        public String name;  // vd: "Bánh Vani Cổ Điển (Kem hạt vani)" - phần trong ngoặc là tùy chọn
        public int qty;
        public long price;

        public OrderLine(String name, int qty, long price) {
            this.name = name;
            this.qty = qty;
            this.price = price;
        }
    }

    /** 1 đơn hàng dùng để hiển thị ở trang "Đơn hàng của tôi". */
    public static class OrderRow {
        public long id;
        public String billCode;
        public String createdAt;   // đã định dạng dd/MM/yyyy HH:mm
        public String items = "";  // vd: "Bánh A x2, Bánh B (Vị X) x1"
        public String method;      // cash | payos
        public String payStatus;   // unpaid | paid | failed | refunded
        public long total;
        public String status;      // pending | confirmed | shipping | completed | cancelled
    }

    /** Lý do thất bại gần nhất của createOrder (vd: hết hàng trong kho). null nếu không có. */
    public String lastError;

    // Tách "Tên bánh (Tùy chọn)" thành tên + tùy chọn
    private static final Pattern NAME_WITH_OPTION = Pattern.compile("^(.*?)\\s*\\(([^()]*)\\)\\s*$");

    /**
     * ĐẶT HÀNG - lưu 1 đơn mới gồm: orders + order_items + payments (trong 1 transaction).
     *
     * Luồng: 1) Tắt autoCommit để 3 bảng được lưu cùng lúc (lỗi ở đâu cũng hoàn tác hết)
     *        2) Với mỗi dòng giỏ hàng: resolveProduct() tìm product_id + giá, cộng dồn tổng tiền
     *        3) INSERT orders (status 'pending') -> lấy id đơn vừa tạo
     *        4) INSERT order_items cho từng dòng (giá chốt lúc mua)
     *        5) Tạo mã bill = BILL-ngày-idĐơn (duy nhất) rồi INSERT payments (status 'unpaid')
     *        6) commit. Có lỗi -> rollback và trả null
     *
     * @param method 'cash' hoặc 'payos'
     * @return OrderRow có id, billCode, total của đơn vừa tạo; null nếu lỗi
     */
    public OrderRow createOrder(long userId, String shippingAddress, String note,
                                String method, List<OrderLine> lines) {
        return createOrder(userId, shippingAddress, note, method, lines, "pending", "unpaid");
    }

    /**
     * ĐẶT HÀNG (bản đầy đủ) - cho phép chọn trạng thái đơn và trạng thái thanh toán ngay từ đầu.
     * Dùng cho đơn mua TẠI TIỆM do Admin tạo: status = 'completed', payStatus = 'paid'
     * (khách trả tiền và nhận bánh luôn). Đơn 'completed' sẽ trừ kho ngay trong transaction.
     * Luồng giống hàm createOrder ở trên.
     */
    public OrderRow createOrder(long userId, String shippingAddress, String note,
                                String method, List<OrderLine> lines, String orderStatus, String payStatus) {
        lastError = null;
        boolean oldAutoCommit = true;
        try {
            oldAutoCommit = connection.getAutoCommit();
            connection.setAutoCommit(false);

            long[] productIds = new long[lines.size()];
            long[] prices = new long[lines.size()];
            long total = 0;
            for (int i = 0; i < lines.size(); i++) {
                OrderLine line = lines.get(i);
                long[] p = resolveProduct(baseName(line.name), line.price);
                productIds[i] = p[0];
                prices[i] = p[1];
                total += prices[i] * line.qty;
            }

            long orderId = 0;
            String sqlOrder = "INSERT INTO orders (user_id, total_amount, status, shipping_address, note) "
                            + "VALUES (?, ?, ?, ?, ?)";
            try (PreparedStatement ps = connection.prepareStatement(sqlOrder, Statement.RETURN_GENERATED_KEYS)) {
                ps.setLong(1, userId);
                ps.setLong(2, total);
                ps.setString(3, orderStatus);
                ps.setString(4, shippingAddress);
                ps.setString(5, note);
                ps.executeUpdate();
                try (ResultSet keys = ps.getGeneratedKeys()) {
                    keys.next();
                    orderId = keys.getLong(1);
                }
            }

            String sqlItem = "INSERT INTO order_items (order_id, product_id, selected_option, quantity, unit_price) "
                           + "VALUES (?, ?, ?, ?, ?)";
            try (PreparedStatement ps = connection.prepareStatement(sqlItem)) {
                for (int i = 0; i < lines.size(); i++) {
                    ps.setLong(1, orderId);
                    ps.setLong(2, productIds[i]);
                    ps.setString(3, optionOf(lines.get(i).name));
                    ps.setInt(4, lines.get(i).qty);
                    ps.setLong(5, prices[i]);
                    ps.addBatch();
                }
                ps.executeBatch();
            }

            if ("completed".equals(orderStatus)) {
                String stockError = deductStock(orderId);
                if (stockError != null) {
                    throw new IllegalStateException(stockError);
                }
            }

            String billCode = "BILL-" + new SimpleDateFormat("yyyyMMdd").format(new Date())
                            + "-" + String.format("%04d", orderId);
            String sqlPay = "INSERT INTO payments (order_id, bill_code, method, amount, status, paid_at) "
                          + "VALUES (?, ?, ?, ?, ?, ?)";
            try (PreparedStatement ps = connection.prepareStatement(sqlPay)) {
                ps.setLong(1, orderId);
                ps.setString(2, billCode);
                ps.setString(3, method);
                ps.setLong(4, total);
                ps.setString(5, payStatus);
                if ("paid".equals(payStatus)) {
                    ps.setTimestamp(6, new Timestamp(System.currentTimeMillis()));
                } else {
                    ps.setNull(6, Types.TIMESTAMP);
                }
                ps.executeUpdate();
            }

            connection.commit();

            OrderRow row = new OrderRow();
            row.id = orderId;
            row.billCode = billCode;
            row.total = total;
            return row;
        } catch (Exception e) {
            e.printStackTrace();
            if (e instanceof IllegalStateException) {
                lastError = e.getMessage();
            }
            try {
                connection.rollback();
            } catch (Exception ignore) {
            }
        } finally {
            try {
                connection.setAutoCommit(oldAutoCommit);
            } catch (Exception ignore) {
            }
        }
        return null;
    }

    /**
     * LẤY ĐƠN HÀNG CỦA 1 USER (mới nhất lên đầu) cho trang "Đơn hàng của tôi".
     *
     * Luồng: 1) SELECT orders LEFT JOIN payments WHERE user_id = ?  (chỉ đơn của user này)
     *        2) SELECT order_items JOIN products của riêng user này, ghép thành chuỗi "Tên x SL"
     *        3) Gắn chuỗi sản phẩm vào từng đơn theo order_id
     *
     * @return danh sách đơn (rỗng nếu chưa có đơn hoặc lỗi DB)
     */
    public List<OrderRow> getOrdersByUser(long userId) {
        List<OrderRow> list = new ArrayList<>();
        Map<Long, OrderRow> byId = new HashMap<>();
        SimpleDateFormat fmt = new SimpleDateFormat("dd/MM/yyyy HH:mm");

        String sqlOrders = "SELECT o.id, o.total_amount, o.status, o.created_at, "
                         + "       p.bill_code, p.method, p.status AS pay_status "
                         + "FROM orders o LEFT JOIN payments p ON p.order_id = o.id "
                         + "WHERE o.user_id = ? ORDER BY o.created_at DESC, o.id DESC";
        String sqlItems = "SELECT oi.order_id, pr.name, oi.selected_option, oi.quantity "
                        + "FROM order_items oi "
                        + "JOIN orders o ON o.id = oi.order_id "
                        + "JOIN products pr ON pr.id = oi.product_id "
                        + "WHERE o.user_id = ? ORDER BY oi.id";
        try {
            try (PreparedStatement ps = connection.prepareStatement(sqlOrders)) {
                ps.setLong(1, userId);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        OrderRow r = new OrderRow();
                        r.id = rs.getLong("id");
                        r.total = rs.getLong("total_amount");
                        r.status = rs.getString("status");
                        Timestamp ts = rs.getTimestamp("created_at");
                        r.createdAt = (ts == null) ? "" : fmt.format(ts);
                        r.billCode = rs.getString("bill_code");
                        r.method = rs.getString("method");
                        r.payStatus = rs.getString("pay_status");
                        list.add(r);
                        byId.put(r.id, r);
                    }
                }
            }
            try (PreparedStatement ps = connection.prepareStatement(sqlItems)) {
                ps.setLong(1, userId);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        OrderRow r = byId.get(rs.getLong("order_id"));
                        if (r == null) {
                            continue;
                        }
                        String option = rs.getString("selected_option");
                        String text = rs.getString("name")
                                + ((option == null || option.isEmpty()) ? "" : " (" + option + ")")
                                + " x" + rs.getInt("quantity");
                        r.items = r.items.isEmpty() ? text : r.items + ", " + text;
                    }
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    /**
     * HỦY ĐƠN - khách tự hủy đơn của mình.
     *
     * Luồng: UPDATE status = 'cancelled' chỉ khi đơn thuộc user này (user_id = ?)
     *        VÀ còn đang 'pending' (chờ xác nhận) -> executeUpdate() > 0 là hủy được.
     *
     * @return true nếu hủy thành công
     */
    public boolean cancelOrder(long userId, long orderId) {
        String sql = "UPDATE orders SET status = 'cancelled' WHERE id = ? AND user_id = ? AND status = 'pending'";
        try (PreparedStatement ps = connection.prepareStatement(sql)) {
            ps.setLong(1, orderId);
            ps.setLong(2, userId);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    /**
     * Tìm sản phẩm trong bảng products theo tên (hàm dùng nội bộ, nằm trong transaction của createOrder).
     *
     * Luồng: 1) Tìm theo tên. Thấy và đang bán (is_active = 1) -> dùng GIÁ TRONG DB (chống sửa giá từ trình duyệt)
     *        2) Không thấy (danh mục trên giao diện hiện còn gắn cứng, chưa có trong DB)
     *           -> tạm tạo 1 dòng products ẨN (is_active = 0) với giá khách thấy,
     *              để order_items vẫn có product_id hợp lệ.
     *           Khi danh mục đã đọc từ DB thì tên sẽ khớp và bước này không còn xảy ra.
     *
     * @return mảng {product_id, đơn giá dùng để tính tiền}
     */
    private long[] resolveProduct(String name, long clientPrice) throws Exception {
        try (PreparedStatement ps = connection.prepareStatement(
                "SELECT id, price, is_active FROM products WHERE name = ?")) {
            ps.setString(1, name);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    long price = rs.getBoolean("is_active") ? rs.getLong("price") : clientPrice;
                    return new long[]{rs.getLong("id"), price};
                }
            }
        }

        long categoryId;
        try (PreparedStatement ps = connection.prepareStatement("SELECT TOP 1 id FROM categories ORDER BY id");
             ResultSet rs = ps.executeQuery()) {
            if (!rs.next()) {
                throw new IllegalStateException("Chưa có danh mục nào trong bảng categories");
            }
            categoryId = rs.getLong(1);
        }

        try (PreparedStatement ps = connection.prepareStatement(
                "INSERT INTO products (category_id, name, sku, price, stock, is_active) VALUES (?, ?, ?, ?, 0, 0)",
                Statement.RETURN_GENERATED_KEYS)) {
            ps.setLong(1, categoryId);
            ps.setString(2, name);
            // Cột sku là UNIQUE và SQL Server chỉ cho 1 giá trị NULL, nên mỗi sản phẩm ẩn cần 1 sku riêng
            ps.setString(3, "UI-" + java.util.UUID.randomUUID());
            ps.setLong(4, clientPrice);
            ps.executeUpdate();
            try (ResultSet keys = ps.getGeneratedKeys()) {
                keys.next();
                return new long[]{keys.getLong(1), clientPrice};
            }
        }
    }

    /**
     * TRỪ KHO cho 1 đơn (dùng nội bộ trong transaction của hàm gọi).
     *
     * Luồng: 1) Lấy các dòng order_items của đơn, CHỈ với sản phẩm đang bán (is_active = 1)
     *           (sản phẩm ẩn là sản phẩm tạm tạo cho bánh chưa có trong DB, không quản lý kho)
     *        2) Mỗi dòng: UPDATE stock = stock - SL chỉ khi stock >= SL (không để kho âm)
     *        3) Có dòng không đủ hàng -> trả câu báo lỗi để nơi gọi rollback
     *
     * @return null nếu trừ kho thành công, ngược lại là câu thông báo lỗi
     */
    protected String deductStock(long orderId) throws Exception {
        String sql = "SELECT oi.product_id, oi.quantity, pr.name, pr.stock "
                   + "FROM order_items oi JOIN products pr ON pr.id = oi.product_id "
                   + "WHERE oi.order_id = ? AND pr.is_active = 1";
        List<Object[]> rows = new ArrayList<>();
        try (PreparedStatement ps = connection.prepareStatement(sql)) {
            ps.setLong(1, orderId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    rows.add(new Object[]{rs.getLong(1), rs.getInt(2), rs.getString(3)});
                }
            }
        }
        for (Object[] r : rows) {
            try (PreparedStatement ps = connection.prepareStatement(
                    "UPDATE products SET stock = stock - ? WHERE id = ? AND stock >= ?")) {
                ps.setInt(1, (Integer) r[1]);
                ps.setLong(2, (Long) r[0]);
                ps.setInt(3, (Integer) r[1]);
                if (ps.executeUpdate() == 0) {
                    return "Không đủ hàng trong kho: " + r[2] + " (cần " + r[1] + ").";
                }
            }
        }
        return null;
    }

    /** "Bánh A (Vị X)" -> "Bánh A". Không có ngoặc thì giữ nguyên. */
    private String baseName(String fullName) {
        Matcher m = NAME_WITH_OPTION.matcher(fullName);
        return m.matches() ? m.group(1).trim() : fullName.trim();
    }

    /** "Bánh A (Vị X)" -> "Vị X" (tối đa 100 ký tự). Không có ngoặc thì trả null. */
    private String optionOf(String fullName) {
        Matcher m = NAME_WITH_OPTION.matcher(fullName);
        if (!m.matches() || m.group(2).trim().isEmpty()) {
            return null;
        }
        String opt = m.group(2).trim();
        return opt.length() > 100 ? opt.substring(0, 100) : opt;
    }
}
