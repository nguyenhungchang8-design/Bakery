package dal;

import java.math.BigDecimal;
import java.sql.*;
import java.util.*;
import model.Product;

/**
 * Thành viên phụ trách: TV4 - Huy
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

    /** Đếm tổng số sản phẩm trong hệ thống (dùng cho Admin Dashboard). */
    public int getTotalProducts() throws SQLException {
        try (PreparedStatement ps = connection.prepareStatement("SELECT COUNT(*) FROM products");
             ResultSet rs = ps.executeQuery()) {
            rs.next();
            return rs.getInt(1);
        }
    }

    public List<Map<String, Object>> getAllForAdmin() throws SQLException {
        List<Map<String, Object>> list = new ArrayList<>();
        try (PreparedStatement ps = connection.prepareStatement(SELECT_ADMIN + " ORDER BY p.id DESC");
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Map<String, Object> row = new HashMap<>();
                row.put("id", rs.getLong("id"));
                row.put("categoryId", rs.getLong("category_id"));
                row.put("name", rs.getString("name"));
                row.put("sku", rs.getString("sku"));
                row.put("price", rs.getBigDecimal("price"));
                row.put("stock", rs.getInt("stock"));
                row.put("description", rs.getString("description"));
                row.put("options", rs.getString("options"));
                row.put("active", rs.getBoolean("is_active"));
                row.put("createdAt", rs.getTimestamp("created_at"));
                row.put("categoryName", rs.getString("category_name"));
                row.put("imageUrl", rs.getString("image_url"));
                list.add(row);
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
                new ProductImageDAO().setPrimaryImage(connection, id, imageUrl);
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
                new ProductImageDAO().setPrimaryImage(connection, id, imageUrl);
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

    // ==================== TV2 - BACH: TRUY VẤN SẢN PHẨM CHO KHÁCH HÀNG ====================

    /** Lấy danh sách sản phẩm nổi bật đang bán (kèm ảnh chính & ảnh hover) cho trang chủ. */
    public List<Map<String, Object>> getFeaturedProductsForUser(int limit) throws SQLException {
        String sql = "SELECT TOP (?) p.id, p.category_id, p.name, p.price, p.stock, p.options, "
                + "c.name AS category_name, c.slug AS category_slug, "
                + "(SELECT TOP 1 image_url FROM product_images WHERE product_id = p.id ORDER BY is_primary DESC, sort_order ASC, id ASC) AS primary_image, "
                + "(SELECT TOP 1 image_url FROM product_images WHERE product_id = p.id AND is_primary = 0 ORDER BY sort_order ASC, id ASC) AS hover_image "
                + "FROM products p LEFT JOIN categories c ON c.id = p.category_id "
                + "WHERE p.is_active = 1 ORDER BY p.id ASC";
        List<Map<String, Object>> list = new ArrayList<>();
        try (PreparedStatement ps = connection.prepareStatement(sql)) {
            ps.setInt(1, limit);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapUserProductRow(rs));
                }
            }
        }
        return list;
    }

    /** Lấy danh sách sản phẩm đang bán (hỗ trợ lọc danh mục, tìm kiếm theo tên và sắp xếp giá). */
    public List<Map<String, Object>> getActiveProductsForUser(Long categoryId, String keyword, String sort) throws SQLException {
        StringBuilder sql = new StringBuilder(
                "SELECT p.id, p.category_id, p.name, p.price, p.stock, p.options, "
                + "c.name AS category_name, c.slug AS category_slug, "
                + "(SELECT TOP 1 image_url FROM product_images WHERE product_id = p.id ORDER BY is_primary DESC, sort_order ASC, id ASC) AS primary_image, "
                + "(SELECT TOP 1 image_url FROM product_images WHERE product_id = p.id AND is_primary = 0 ORDER BY sort_order ASC, id ASC) AS hover_image "
                + "FROM products p LEFT JOIN categories c ON c.id = p.category_id "
                + "WHERE p.is_active = 1");
        List<Object> params = new ArrayList<>();
        if (categoryId != null && categoryId > 0) {
            sql.append(" AND p.category_id = ?");
            params.add(categoryId);
        }
        if (keyword != null && !keyword.isBlank()) {
            sql.append(" AND (p.name LIKE ? OR COALESCE(p.description, '') LIKE ?)");
            String kw = "%" + keyword.trim() + "%";
            params.add(kw);
            params.add(kw);
        }
        if ("asc".equalsIgnoreCase(sort)) {
            sql.append(" ORDER BY p.price ASC, p.id ASC");
        } else if ("desc".equalsIgnoreCase(sort)) {
            sql.append(" ORDER BY p.price DESC, p.id ASC");
        } else {
            sql.append(" ORDER BY p.id ASC");
        }

        List<Map<String, Object>> list = new ArrayList<>();
        try (PreparedStatement ps = connection.prepareStatement(sql.toString())) {
            for (int i = 0; i < params.size(); i++) {
                ps.setObject(i + 1, params.get(i));
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapUserProductRow(rs));
                }
            }
        }
        return list;
    }

    /** Lấy chi tiết 1 sản phẩm đang bán theo ID. */
    public Product getActiveProductByIdForUser(long id) throws SQLException {
        String sql = "SELECT * FROM products WHERE id = ? AND is_active = 1";
        try (PreparedStatement ps = connection.prepareStatement(sql)) {
            ps.setLong(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? map(rs) : null;
            }
        }
    }

    /** Chuyển 1 dòng ResultSet sản phẩm sang Map cho trang chủ và cửa hàng. */
    private Map<String, Object> mapUserProductRow(ResultSet rs) throws SQLException {
        Map<String, Object> row = new HashMap<>();
        row.put("id", rs.getLong("id"));
        row.put("categoryId", rs.getLong("category_id"));
        row.put("name", rs.getString("name"));
        row.put("price", rs.getBigDecimal("price"));
        row.put("stock", rs.getInt("stock"));
        row.put("options", rs.getString("options"));
        row.put("categoryName", rs.getString("category_name"));
        row.put("categorySlug", rs.getString("category_slug"));
        row.put("primaryImage", rs.getString("primary_image"));
        row.put("hoverImage", rs.getString("hover_image"));
        return row;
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
