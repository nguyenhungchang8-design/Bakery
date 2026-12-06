package model;

import java.sql.Timestamp;

/**
 * Model ánh xạ bảng `cart_items` trong BakeryDB.
 * Lưu giỏ hàng của từng User trên database.
 */
public class CartItem {
    private long id;
    private long userId;
    private long productId;
    private int quantity;
    private Timestamp updatedAt;

    public CartItem() {
    }

    public CartItem(long id, long userId, long productId, int quantity, Timestamp updatedAt) {
        this.id = id;
        this.userId = userId;
        this.productId = productId;
        this.quantity = quantity;
        this.updatedAt = updatedAt;
    }

    public long getId() {
        return id;
    }

    public void setId(long id) {
        this.id = id;
    }

    public long getUserId() {
        return userId;
    }

    public void setUserId(long userId) {
        this.userId = userId;
    }

    public long getProductId() {
        return productId;
    }

    public void setProductId(long productId) {
        this.productId = productId;
    }

    public int getQuantity() {
        return quantity;
    }

    public void setQuantity(int quantity) {
        this.quantity = quantity;
    }

    public Timestamp getUpdatedAt() {
        return updatedAt;
    }

    public void setUpdatedAt(Timestamp updatedAt) {
        this.updatedAt = updatedAt;
    }
}
