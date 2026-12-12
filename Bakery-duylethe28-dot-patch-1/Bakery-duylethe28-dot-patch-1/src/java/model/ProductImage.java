package model;

/**
 * Model ánh xạ bảng `product_images` trong BakeryDB.
 * Lưu đường dẫn ảnh (VD: /picture/products/...) và cờ ảnh đại diện.
 */
public class ProductImage {
    private long id;
    private long productId;
    private String imageUrl;
    private boolean primary; // ánh xạ cột `is_primary`
    private int sortOrder;

    public ProductImage() {
    }

    public ProductImage(long id, long productId, String imageUrl, boolean primary, int sortOrder) {
        this.id = id;
        this.productId = productId;
        this.imageUrl = imageUrl;
        this.primary = primary;
        this.sortOrder = sortOrder;
    }

    public long getId() {
        return id;
    }

    public void setId(long id) {
        this.id = id;
    }

    public long getProductId() {
        return productId;
    }

    public void setProductId(long productId) {
        this.productId = productId;
    }

    public String getImageUrl() {
        return imageUrl;
    }

    public void setImageUrl(String imageUrl) {
        this.imageUrl = imageUrl;
    }

    public boolean isPrimary() {
        return primary;
    }

    public void setPrimary(boolean primary) {
        this.primary = primary;
    }

    public int getSortOrder() {
        return sortOrder;
    }

    public void setSortOrder(int sortOrder) {
        this.sortOrder = sortOrder;
    }
}
