package model;

import java.sql.Timestamp;

/**
 * Model ánh xạ bảng `reviews` trong BakeryDB.
 * Lưu đánh giá sao (1-5) và bình luận của User cho sản phẩm.
 */
public class Review {
    private long id;
    private long userId;
    private long productId;
    private int rating;
    private String comment;
    private boolean visible; // ánh xạ cột `is_visible`
    private Timestamp createdAt;

    public Review() {
    }

    public Review(long id, long userId, long productId, int rating, String comment,
                  boolean visible, Timestamp createdAt) {
        this.id = id;
        this.userId = userId;
        this.productId = productId;
        this.rating = rating;
        this.comment = comment;
        this.visible = visible;
        this.createdAt = createdAt;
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

    public int getRating() {
        return rating;
    }

    public void setRating(int rating) {
        this.rating = rating;
    }

    public String getComment() {
        return comment;
    }

    public void setComment(String comment) {
        this.comment = comment;
    }

    public boolean isVisible() {
        return visible;
    }

    public void setVisible(boolean visible) {
        this.visible = visible;
    }

    public Timestamp getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(Timestamp createdAt) {
        this.createdAt = createdAt;
    }
}
