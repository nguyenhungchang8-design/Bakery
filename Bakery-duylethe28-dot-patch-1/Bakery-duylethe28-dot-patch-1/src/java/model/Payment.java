package model;

import java.math.BigDecimal;
import java.sql.Timestamp;

/**
 * Model ánh xạ bảng `payments` trong BakeryDB.
 * Lưu thanh toán ('cash' / 'payos'), trạng thái tiền và thông tin Bill.
 */
public class Payment {
    private long id;
    private long orderId;
    private String billCode;
    private String billUrl;
    private String method; // 'cash' | 'payos'
    private BigDecimal amount;
    private String status; // 'unpaid' | 'paid' | 'failed' | 'refunded'
    private String transactionCode;
    private Timestamp paidAt;

    public Payment() {
    }

    public Payment(long id, long orderId, String billCode, String billUrl, String method,
                   BigDecimal amount, String status, String transactionCode, Timestamp paidAt) {
        this.id = id;
        this.orderId = orderId;
        this.billCode = billCode;
        this.billUrl = billUrl;
        this.method = method;
        this.amount = amount;
        this.status = status;
        this.transactionCode = transactionCode;
        this.paidAt = paidAt;
    }

    public long getId() {
        return id;
    }

    public void setId(long id) {
        this.id = id;
    }

    public long getOrderId() {
        return orderId;
    }

    public void setOrderId(long orderId) {
        this.orderId = orderId;
    }

    public String getBillCode() {
        return billCode;
    }

    public void setBillCode(String billCode) {
        this.billCode = billCode;
    }

    public String getBillUrl() {
        return billUrl;
    }

    public void setBillUrl(String billUrl) {
        this.billUrl = billUrl;
    }

    public String getMethod() {
        return method;
    }

    public void setMethod(String method) {
        this.method = method;
    }

    public BigDecimal getAmount() {
        return amount;
    }

    public void setAmount(BigDecimal amount) {
        this.amount = amount;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }

    public String getTransactionCode() {
        return transactionCode;
    }

    public void setTransactionCode(String transactionCode) {
        this.transactionCode = transactionCode;
    }

    public Timestamp getPaidAt() {
        return paidAt;
    }

    public void setPaidAt(Timestamp paidAt) {
        this.paidAt = paidAt;
    }
}
