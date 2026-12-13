package dal;

import java.math.BigDecimal;
import java.sql.*;
import java.time.*;
import java.time.temporal.TemporalAdjusters;
import java.util.*;
import model.*;

/**
 * Thành viên phụ trách: TV3 - Hung Chang
 * DAO thao tác bảng `payments` trong BakeryDB.
 */
public class PaymentDAO extends DBContext {

    PreparedStatement ps;
    ResultSet rs;

    /**
     * Lấy thông tin thanh toán và Bill theo mã đơn hàng.
     */
    public Payment getPaymentByOrderId(long orderId) {
        String sql = "SELECT id, order_id, bill_code, bill_url, method, amount, status, transaction_code, paid_at "
                + "FROM payments WHERE order_id = ?";
        try {
            ps = connection.prepareStatement(sql);
            ps.setLong(1, orderId);
            rs = ps.executeQuery();
            if (rs.next()) {
                return new Payment(
                        rs.getLong("id"),
                        rs.getLong("order_id"),
                        rs.getString("bill_code"),
                        rs.getString("bill_url"),
                        rs.getString("method"),
                        rs.getBigDecimal("amount"),
                        rs.getString("status"),
                        rs.getString("transaction_code"),
                        rs.getTimestamp("paid_at")
                );
            }
        } catch (SQLException ex) {
            ex.printStackTrace();
        }
        return null;
    }

    /**
     * Đánh dấu đơn hàng đã thanh toán (dùng khi khách xác nhận chuyển khoản QR).
     */
    public boolean markPaid(long orderId, String transactionCode) {
        String sql = "UPDATE payments SET status = 'paid', transaction_code = ?, paid_at = GETDATE() WHERE order_id = ?";
        try {
            ps = connection.prepareStatement(sql);
            ps.setString(1, transactionCode);
            ps.setLong(2, orderId);
            return ps.executeUpdate() > 0;
        } catch (SQLException ex) {
            ex.printStackTrace();
            return false;
        }
    }

    // ==================== TV4 - HUY: THỐNG KÊ DOANH THU & BIỂU ĐỒ DASHBOARD ====================

    /** Một khoản thanh toán đã thu (dùng để gom nhóm biểu đồ). */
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

    /** Tổng doanh thu các khoản đã thanh toán (status = 'paid'). */
    public BigDecimal getTotalRevenue() throws SQLException {
        try (PreparedStatement ps = connection.prepareStatement(
                "SELECT COALESCE(SUM(amount), 0) FROM payments WHERE status = 'paid'");
             ResultSet rs = ps.executeQuery()) {
            rs.next();
            return rs.getBigDecimal(1);
        }
    }

    /** Dữ liệu biểu đồ thu nhập 4 chu kỳ dưới dạng JSON cho dashboard.jsp. */
    public String getIncomeChartJson() throws SQLException {
        LocalDateTime now = LocalDateTime.now();
        LocalDate firstMonth = now.toLocalDate().withDayOfMonth(1).minusMonths(5);
        String sql = "SELECT paid_at, method, amount FROM payments WHERE status = 'paid' AND paid_at >= ?";
        List<PaidRow> rows = new ArrayList<>();
        try (PreparedStatement ps = connection.prepareStatement(sql)) {
            ps.setTimestamp(1, Timestamp.valueOf(firstMonth.atStartOfDay()));
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Timestamp t = rs.getTimestamp("paid_at");
                    if (t == null) continue;
                    BigDecimal a = rs.getBigDecimal("amount");
                    rows.add(new PaidRow(t.toLocalDateTime(), "payos".equalsIgnoreCase(rs.getString("method")),
                            a == null ? 0L : a.longValue()));
                }
            }
        }
        return buildChartJson(rows, now);
    }

    /** Gom nhóm doanh thu theo 4 chu kỳ (Hôm nay / Tuần này / Tháng này / 6 tháng). */
    public static String buildChartJson(List<PaidRow> rows, LocalDateTime now) {
        LocalDate today = now.toLocalDate();

        long[][] day = new long[12][2];
        String[] dayLabels = new String[12];
        for (int i = 0; i < 12; i++) dayLabels[i] = String.format("%02d:00", i * 2);

        LocalDate monday = today.with(TemporalAdjusters.previousOrSame(DayOfWeek.MONDAY));
        long[][] week = new long[7][2];
        String[] weekLabels = {"Thứ 2", "Thứ 3", "Thứ 4", "Thứ 5", "Thứ 6", "Thứ 7", "CN"};

        long[][] month = new long[4][2];
        String[] monthLabels = {"Tuần 1", "Tuần 2", "Tuần 3", "Tuần 4"};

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
            if (d.equals(today)) day[r.paidAt.getHour() / 2][k] += r.amount;
            if (!d.isBefore(monday) && !d.isAfter(monday.plusDays(6))) week[(int) (d.toEpochDay() - monday.toEpochDay())][k] += r.amount;
            if (YearMonth.from(d).equals(thisMonth)) month[Math.min((d.getDayOfMonth() - 1) / 7, 3)][k] += r.amount;
            int idx = 5 - (int) java.time.temporal.ChronoUnit.MONTHS.between(YearMonth.from(d), thisMonth);
            if (idx >= 0 && idx < 6) six[idx][k] += r.amount;
        }

        StringBuilder sb = new StringBuilder("{");
        appendSeries(sb, "day", dayLabels, day).append(',');
        appendSeries(sb, "week", weekLabels, week).append(',');
        appendSeries(sb, "month", monthLabels, month).append(',');
        appendSeries(sb, "sixMonths", sixLabels, six);
        return sb.append('}').toString();
    }

    /** Nối 1 chuỗi JSON mảng series vào StringBuilder. */
    private static StringBuilder appendSeries(StringBuilder sb, String key, String[] labels, long[][] values) {
        sb.append('"').append(key).append("\":[");
        for (int i = 0; i < labels.length; i++) {
            if (i > 0) sb.append(',');
            sb.append("{\"label\":\"").append(labels[i]).append("\",\"qr\":").append(values[i][0])
              .append(",\"cash\":").append(values[i][1]).append('}');
        }
        return sb.append(']');
    }
}
