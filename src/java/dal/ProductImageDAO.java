package dal;

import java.sql.*;
import java.util.*;
import model.*;

/**
 * DAO thao tác với bảng `product_images` trong BakeryDB.
 * Phụ trách: TV4 - Huy.
 */
public class ProductImageDAO extends DBContext {

    /**
     * Lấy toàn bộ danh sách ảnh của một sản phẩm theo thứ tự ưu tiên ảnh đại diện và sort_order.
     */
    public List<ProductImage> getImagesByProductId(long productId) {
        List<ProductImage> list = new ArrayList<>();
        String sql = "SELECT id, product_id, image_url, is_primary, sort_order "
                + "FROM product_images WHERE product_id = ? "
                + "ORDER BY is_primary DESC, sort_order ASC, id ASC";
        try (PreparedStatement ps = connection.prepareStatement(sql)) {
            ps.setLong(1, productId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    ProductImage img = new ProductImage(
                            rs.getLong("id"),
                            rs.getLong("product_id"),
                            rs.getString("image_url"),
                            rs.getBoolean("is_primary"),
                            rs.getInt("sort_order")
                    );
                    list.add(img);
                }
            }
        } catch (SQLException ex) {
            ex.printStackTrace();
        }
        return list;
    }

    /**
     * Đặt ảnh đại diện cho sản phẩm (sử dụng connection mặc định của DAO).
     */
    public void setPrimaryImage(long productId, String imageUrl) throws SQLException {
        setPrimaryImage(this.connection, productId, imageUrl);
    }

    /**
     * Đặt ảnh đại diện cho sản phẩm trong cùng Connection/Transaction:
     * bỏ cờ primary của ảnh cũ rồi thêm ảnh mới làm primary.
     */
    public void setPrimaryImage(Connection conn, long productId, String imageUrl) throws SQLException {
        try (PreparedStatement ps = conn.prepareStatement(
                "UPDATE product_images SET is_primary = 0 WHERE product_id = ?")) {
            ps.setLong(1, productId);
            ps.executeUpdate();
        }
        try (PreparedStatement ps = conn.prepareStatement(
                "INSERT INTO product_images (product_id, image_url, is_primary, sort_order) VALUES (?, ?, 1, 0)")) {
            ps.setLong(1, productId);
            ps.setString(2, imageUrl);
            ps.executeUpdate();
        }
    }
}
