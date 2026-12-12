package model;

import java.math.BigDecimal;

/**
 * Model ánh xạ bảng `order_items` trong BakeryDB.
 * Lưu từng sản phẩm trong đơn hàng và đơn giá tại thời điểm mua.
 */
public class OrderItem {
    private long id;
    private long orderId;
    private long productId;
    private String selectedOption;
    private int quantity;
    private BigDecimal unitPrice;

    // Thuộc tính phụ JOIN từ bảng `products` (không thuộc bảng `order_items`)
    private String productName;
    private String sku;

    public OrderItem() {
    }

    public OrderItem(long id, long orderId, long productId, String selectedOption, int quantity, BigDecimal unitPrice) {
        this.id = id;
        this.orderId = orderId;
        this.productId = productId;
        this.selectedOption = selectedOption;
        this.quantity = quantity;
        this.unitPrice = unitPrice;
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

    public long getProductId() {
        return productId;
    }

    public void setProductId(long productId) {
        this.productId = productId;
    }

    public String getSelectedOption() {
        return selectedOption;
    }

    public void setSelectedOption(String selectedOption) {
        this.selectedOption = selectedOption;
    }

    public int getQuantity() {
        return quantity;
    }

    public void setQuantity(int quantity) {
        this.quantity = quantity;
    }

    public BigDecimal getUnitPrice() {
        return unitPrice;
    }

    public void setUnitPrice(BigDecimal unitPrice) {
        this.unitPrice = unitPrice;
    }

    public String getProductName() {
        return productName;
    }

    public void setProductName(String productName) {
        this.productName = productName;
    }

    public String getSku() {
        return sku;
    }

    public void setSku(String sku) {
        this.sku = sku;
    }

    public BigDecimal getLineTotal() {
        return unitPrice == null ? BigDecimal.ZERO : unitPrice.multiply(BigDecimal.valueOf(quantity));
    }
}
