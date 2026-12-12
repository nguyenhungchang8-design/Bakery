package model;

import java.math.BigDecimal;
import java.sql.Timestamp;

/**
 * Model ánh xạ bảng `products` trong BakeryDB.
 * Lưu thông tin sản phẩm, giá bán, tồn kho và trạng thái mở bán.
 */
public class Product {
    private long id;
    private long categoryId;
    private String name;
    private String sku;
    private BigDecimal price;
    private int stock;
    private String description;
    private String options; // Tùy chọn cách nhau bằng dấu phẩy (VD: "Kem bơ trắng,Kem hạt vani")
    private boolean active; // ánh xạ cột `is_active`
    private Timestamp createdAt;

    public Product() {
    }

    public Product(long id, long categoryId, String name, String sku, BigDecimal price, int stock,
                   String description, String options, boolean active, Timestamp createdAt) {
        this.id = id;
        this.categoryId = categoryId;
        this.name = name;
        this.sku = sku;
        this.price = price;
        this.stock = stock;
        this.description = description;
        this.options = options;
        this.active = active;
        this.createdAt = createdAt;
    }

    public long getId() {
        return id;
    }

    public void setId(long id) {
        this.id = id;
    }

    public long getCategoryId() {
        return categoryId;
    }

    public void setCategoryId(long categoryId) {
        this.categoryId = categoryId;
    }

    public String getName() {
        return name;
    }

    public void setName(String name) {
        this.name = name;
    }

    public String getSku() {
        return sku;
    }

    public void setSku(String sku) {
        this.sku = sku;
    }

    public BigDecimal getPrice() {
        return price;
    }

    public void setPrice(BigDecimal price) {
        this.price = price;
    }

    public int getStock() {
        return stock;
    }

    public void setStock(int stock) {
        this.stock = stock;
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    public String getOptions() {
        return options;
    }

    public void setOptions(String options) {
        this.options = options;
    }

    public boolean isActive() {
        return active;
    }

    public void setActive(boolean active) {
        this.active = active;
    }

    public Timestamp getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(Timestamp createdAt) {
        this.createdAt = createdAt;
    }
}
