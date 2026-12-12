package dao;

import dal.DBContext;
import model.Product;

import java.math.BigDecimal;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

/**
 * Thành viên 4 - Quản lý sản phẩm phía Admin: danh sách, thêm, sửa, ẩn/hiện, nhập kho, ảnh đại diện.
 */
public class ProductDAO extends DBContext implements AutoCloseable {

    private static final String SELECT_ADMIN = """
        SELECT p.id, p.category_id, p.name, p.sku, p.price, p.stock, p.description, p.options,
               p.is_active, p.created_at, c.name AS category_name,
               (SELECT TOP 1 pi.image_url FROM product_images pi
                 WHERE pi.product_id = p.id
                 ORDER BY pi.is_primary DESC, pi.sort_order ASC, pi.id ASC) AS image_url
        FROM products p
        JOIN categories c ON c.id = p.category_id
    """;

    public List<Product> getAllForAdmin() throws SQLException {
        List<Product> list = new ArrayList<>();
        try (PreparedStatement ps = connection.prepareStatement(SELECT_ADMIN + " ORDER BY p.id DESC");
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(map(rs));
            }
        }
        return list;
    }

    public Product getById(long id) throws SQLException {
        try (PreparedStatement ps = connection.prepareStatement(SELECT_ADMIN + " WHERE p.id = ?")) {
            ps.setLong(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? map(rs) : null;
            }
        }
    }

    /** Thêm sản phẩm mới + ảnh đại diện (nếu có). Trả về id sản phẩm. */
    public long insert(long categoryId, String name, BigDecimal price, int stock,
                       String options, String description, String imageUrl) throws SQLException {
        boolean oldAuto = connection.getAutoCommit();
        connection.setAutoCommit(false);
        try {
            long id;
            String tempSku = "TMP-" + System.nanoTime();
            String sql = """
                INSERT INTO products (category_id, name, sku, price, stock, description, options, is_active, created_at)
                OUTPUT INSERTED.id
                VALUES (?, ?, ?, ?, ?, ?, ?, 1, GETDATE())
            """;
            try (PreparedStatement ps = connection.prepareStatement(sql)) {
                ps.setLong(1, categoryId);
                ps.setNString(2, name);
                ps.setString(3, tempSku);
                ps.setBigDecimal(4, price);
                ps.setInt(5, stock);
                ps.setNString(6, description);
                ps.setNString(7, options);
                try (ResultSet rs = ps.executeQuery()) {
                    rs.next();
                    id = rs.getLong(1);
                }
            }
            try (PreparedStatement ps = connection.prepareStatement("UPDATE products SET sku = ? WHERE id = ?")) {
                ps.setString(1, String.format("BK-%04d", id));
                ps.setLong(2, id);
                ps.executeUpdate();
            }
            if (imageUrl != null && !imageUrl.isBlank()) {
                setPrimaryImage(id, imageUrl);
            }
            connection.commit();
            return id;
        } catch (SQLException | RuntimeException e) {
            connection.rollback();
            throw e;
        } finally {
            connection.setAutoCommit(oldAuto);
        }
    }

    /** Sửa sản phẩm; imageUrl = null nghĩa là giữ nguyên ảnh cũ. */
    public boolean update(long id, long categoryId, String name, BigDecimal price, int stock,
                          String options, String description, String imageUrl) throws SQLException {
        boolean oldAuto = connection.getAutoCommit();
        connection.setAutoCommit(false);
        try {
            String sql = """
                UPDATE products
                SET category_id = ?, name = ?, price = ?, stock = ?, options = ?, description = ?
                WHERE id = ?
            """;
            int n;
            try (PreparedStatement ps = connection.prepareStatement(sql)) {
                ps.setLong(1, categoryId);
                ps.setNString(2, name);
                ps.setBigDecimal(3, price);
                ps.setInt(4, stock);
                ps.setNString(5, options);
                ps.setNString(6, description);
                ps.setLong(7, id);
                n = ps.executeUpdate();
            }
            if (n > 0 && imageUrl != null && !imageUrl.isBlank()) {
                setPrimaryImage(id, imageUrl);
            }
            connection.commit();
            return n > 0;
        } catch (SQLException | RuntimeException e) {
            connection.rollback();
            throw e;
        } finally {
            connection.setAutoCommit(oldAuto);
        }
    }

    /** Ẩn/hiện sản phẩm (đảo cột is_active). */
    public boolean toggleActive(long id) throws SQLException {
        try (PreparedStatement ps = connection.prepareStatement(
                "UPDATE products SET is_active = CASE WHEN is_active = 1 THEN 0 ELSE 1 END WHERE id = ?")) {
            ps.setLong(1, id);
            return ps.executeUpdate() > 0;
        }
    }

    /** Nhập thêm kho: cộng dồn vào tồn kho hiện tại (an toàn khi nhiều người cùng thao tác). */
    public boolean restock(long id, int quantity) throws SQLException {
        if (quantity <= 0) {
            throw new IllegalArgumentException("Số lượng nhập kho phải lớn hơn 0.");
        }
        try (PreparedStatement ps = connection.prepareStatement("UPDATE products SET stock = stock + ? WHERE id = ?")) {
            ps.setInt(1, quantity);
            ps.setLong(2, id);
            return ps.executeUpdate() > 0;
        }
    }

    /** Đặt ảnh đại diện: bỏ cờ primary của ảnh cũ rồi thêm ảnh mới làm primary. */
    private void setPrimaryImage(long productId, String imageUrl) throws SQLException {
        try (PreparedStatement ps = connection.prepareStatement(
                "UPDATE product_images SET is_primary = 0 WHERE product_id = ?")) {
            ps.setLong(1, productId);
            ps.executeUpdate();
        }
        try (PreparedStatement ps = connection.prepareStatement(
                "INSERT INTO product_images (product_id, image_url, is_primary, sort_order) VALUES (?, ?, 1, 0)")) {
            ps.setLong(1, productId);
            ps.setString(2, imageUrl);
            ps.executeUpdate();
        }
    }

    private Product map(ResultSet rs) throws SQLException {
        Product p = new Product();
        p.setId(rs.getLong("id"));
        p.setCategoryId(rs.getLong("category_id"));
        p.setName(rs.getString("name"));
        p.setSku(rs.getString("sku"));
        p.setPrice(rs.getBigDecimal("price"));
        p.setStock(rs.getInt("stock"));
        p.setDescription(rs.getString("description"));
        p.setOptions(rs.getString("options"));
        p.setActive(rs.getBoolean("is_active"));
        p.setCreatedAt(rs.getTimestamp("created_at"));
        p.setCategoryName(rs.getString("category_name"));
        p.setImageUrl(rs.getString("image_url"));
        return p;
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
