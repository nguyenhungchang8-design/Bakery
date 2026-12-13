package dao;

import dal.DBContext;
import model.AdminOrderRow;

import java.math.BigDecimal;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.time.DayOfWeek;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.YearMonth;
import java.time.temporal.TemporalAdjusters;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * Số liệu cho Admin Dashboard: KPI, trạng thái đơn, đơn mới nhất
 * và dữ liệu biểu đồ thu nhập (Hôm nay / Tuần này / Tháng này / 6 tháng).
 * "Thu nhập" = các khoản thanh toán đã thu (payments.status = 'paid'), tính theo paid_at;
 * method 'payos' = QR, 'cash' = tiền mặt.
 */
public class DashboardDAO extends DBContext implements AutoCloseable {

    /** Một khoản thanh toán đã thu. */
    public static final class PaidRow {
        final LocalDateTime paidAt;
        final boolean qr;
        final long amount;

        public PaidRow(LocalDateTime paidAt, boolean qr, long amount) {
            this.paidAt = paidAt;
            this.qr = qr;
            this.amount = amount;
        }
    }

    // ------------------------------------------------------------------ KPI

    public BigDecimal getTotalRevenue() throws SQLException {
        try (PreparedStatement ps = connection.prepareStatement(
                "SELECT COALESCE(SUM(amount), 0) FROM payments WHERE status = 'paid'");
             ResultSet rs = ps.executeQuery()) {
            rs.next();
            return rs.getBigDecimal(1);
        }
    }

    public int getTotalProducts() throws SQLException {
        return scalarInt("SELECT COUNT(*) FROM products");
    }

    /** Số khách hàng = tài khoản không phải admin. */
    public int getTotalCustomers() throws SQLException {
        return scalarInt("SELECT COUNT(*) FROM users WHERE LOWER(role) <> 'admin'");
    }

    /** Số đơn theo từng trạng thái (pending, confirmed, shipping, completed, cancelled). */
    public Map<String, Integer> getOrderCountsByStatus() throws SQLException {
        Map<String, Integer> map = new HashMap<>();
        try (PreparedStatement ps = connection.prepareStatement("SELECT status, COUNT(*) AS n FROM orders GROUP BY status");
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                map.put(rs.getString("status"), rs.getInt("n"));
            }
        }
        return map;
    }

    public List<AdminOrderRow> getRecentOrders(int limit) throws SQLException {
        String sql = """
            SELECT TOP (?) o.id, o.total_amount, o.status, o.created_at, u.full_name,
                   p.method, p.status AS payment_status
            FROM orders o
            JOIN users u ON u.id = o.user_id
            LEFT JOIN payments p ON p.order_id = o.id
            ORDER BY o.created_at DESC, o.id DESC
        """;
        List<AdminOrderRow> list = new ArrayList<>();
        try (PreparedStatement ps = connection.prepareStatement(sql)) {
            ps.setInt(1, limit);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    AdminOrderRow o = new AdminOrderRow();
                    o.setId(rs.getLong("id"));
                    o.setTotalAmount(rs.getBigDecimal("total_amount"));
                    o.setStatus(rs.getString("status"));
                    o.setCreatedAt(rs.getTimestamp("created_at"));
                    o.setCustomerName(rs.getString("full_name"));
                    o.setPaymentMethod(rs.getString("method"));
                    o.setPaymentStatus(rs.getString("payment_status"));
                    list.add(o);
                }
            }
        }
        return list;
    }

    // ------------------------------------------------------------------ Biểu đồ

    /** Dữ liệu biểu đồ 4 chu kỳ dưới dạng JSON để nhúng thẳng vào dashboard.jsp. */
    public String getIncomeChartJson() throws SQLException {
        LocalDateTime now = LocalDateTime.now();
        LocalDate firstMonth = now.toLocalDate().withDayOfMonth(1).minusMonths(5);
        // Lấy 1 lần toàn bộ khoản thu từ 6 tháng trước (đủ cho cả 4 chu kỳ) rồi gom nhóm trong Java.
        String sql = "SELECT paid_at, method, amount FROM payments WHERE status = 'paid' AND paid_at >= ?";
        List<PaidRow> rows = new ArrayList<>();
        try (PreparedStatement ps = connection.prepareStatement(sql)) {
            ps.setTimestamp(1, Timestamp.valueOf(firstMonth.atStartOfDay()));
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Timestamp t = rs.getTimestamp("paid_at");
                    if (t == null) {
                        continue;
                    }
                    BigDecimal a = rs.getBigDecimal("amount");
                    rows.add(new PaidRow(t.toLocalDateTime(), "payos".equalsIgnoreCase(rs.getString("method")),
                            a == null ? 0L : a.longValue()));
                }
            }
        }
        return buildChartJson(rows, now);
    }

    /** Gom nhóm thuần Java (không cần DB) nên dễ kiểm thử. */
    public static String buildChartJson(List<PaidRow> rows, LocalDateTime now) {
        LocalDate today = now.toLocalDate();

        // --- Hôm nay: 12 khung 2 giờ
        long[][] day = new long[12][2];
        String[] dayLabels = new String[12];
        for (int i = 0; i < 12; i++) {
            dayLabels[i] = String.format("%02d:00", i * 2);
        }
        // --- Tuần này: Thứ 2 -> Chủ nhật
        LocalDate monday = today.with(TemporalAdjusters.previousOrSame(DayOfWeek.MONDAY));
        long[][] week = new long[7][2];
        String[] weekLabels = {"Thứ 2", "Thứ 3", "Thứ 4", "Thứ 5", "Thứ 6", "Thứ 7", "CN"};
        // --- Tháng này: 4 tuần (1-7, 8-14, 15-21, 22-hết tháng)
        long[][] month = new long[4][2];
        String[] monthLabels = {"Tuần 1", "Tuần 2", "Tuần 3", "Tuần 4"};
        // --- 6 tháng gần nhất
        long[][] six = new long[6][2];
        String[] sixLabels = new String[6];
        YearMonth thisMonth = YearMonth.from(today);
        for (int i = 0; i < 6; i++) {
            YearMonth ym = thisMonth.minusMonths(5 - i);
            sixLabels[i] = String.format("%02d/%d", ym.getMonthValue(), ym.getYear());
        }

        for (PaidRow r : rows) {
            int k = r.qr ? 0 : 1;
            LocalDate d = r.paidAt.toLocalDate();
            if (d.equals(today)) {
                day[r.paidAt.getHour() / 2][k] += r.amount;
            }
            if (!d.isBefore(monday) && !d.isAfter(monday.plusDays(6))) {
                week[(int) (d.toEpochDay() - monday.toEpochDay())][k] += r.amount;
            }
            if (YearMonth.from(d).equals(thisMonth)) {
                month[Math.min((d.getDayOfMonth() - 1) / 7, 3)][k] += r.amount;
            }
            int idx = 5 - (int) java.time.temporal.ChronoUnit.MONTHS.between(YearMonth.from(d), thisMonth);
            if (idx >= 0 && idx < 6) {
                six[idx][k] += r.amount;
            }
        }

        StringBuilder sb = new StringBuilder("{");
        appendSeries(sb, "day", dayLabels, day).append(',');
        appendSeries(sb, "week", weekLabels, week).append(',');
        appendSeries(sb, "month", monthLabels, month).append(',');
        appendSeries(sb, "sixMonths", sixLabels, six);
        return sb.append('}').toString();
    }

    private static StringBuilder appendSeries(StringBuilder sb, String key, String[] labels, long[][] values) {
        sb.append('"').append(key).append("\":[");
        for (int i = 0; i < labels.length; i++) {
            if (i > 0) {
                sb.append(',');
            }
            // nhãn do server sinh ra (chữ/số cố định) nên không cần escape thêm
            sb.append("{\"label\":\"").append(labels[i]).append("\",\"qr\":").append(values[i][0])
              .append(",\"cash\":").append(values[i][1]).append('}');
        }
        return sb.append(']');
    }

    private int scalarInt(String sql) throws SQLException {
        try (PreparedStatement ps = connection.prepareStatement(sql); ResultSet rs = ps.executeQuery()) {
            rs.next();
            return rs.getInt(1);
        }
    }

    @Override
    public void close() {
        try {
            if (connection != null) {
                connection.close();
            }
        } catch (SQLException ignored) {
            // đóng kết nối thất bại: bỏ qua
        }
    }
}
