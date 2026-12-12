package model;

/**
 * Model ánh xạ bảng `categories` trong BakeryDB.
 * Lưu danh mục sản phẩm (VD: Set Quà Tết, OREO, COSY...).
 */
public class Category {
    private long id;
    private String name;
    private String slug;

    public Category() {
    }

    public Category(long id, String name, String slug) {
        this.id = id;
        this.name = name;
        this.slug = slug;
    }

    public long getId() {
        return id;
    }

    public void setId(long id) {
        this.id = id;
    }

    public String getName() {
        return name;
    }

    public void setName(String name) {
        this.name = name;
    }

    public String getSlug() {
        return slug;
    }

    public void setSlug(String slug) {
        this.slug = slug;
    }
}
