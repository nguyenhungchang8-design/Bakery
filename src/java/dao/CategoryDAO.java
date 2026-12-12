package dao;

import dal.DBContext;
import model.Category;

import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.text.Normalizer;
import java.util.ArrayList;
import java.util.List;
import java.util.Locale;

/**
 * Danh mục (bảng `categories`) cho Admin.
 */
public class CategoryDAO extends DBContext implements AutoCloseable {

    /** Danh sách danh mục kèm số sản phẩm của từng danh mục. */
    public List<Category> getAllWithProductCount() throws SQLException {
        String sql = """
            SELECT c.id, c.name, c.slug, COUNT(p.id) AS product_count
            FROM categories c
            LEFT JOIN products p ON p.category_id = c.id
            GROUP BY c.id, c.name, c.slug
            ORDER BY c.id ASC
        """;
        List<Category> list = new ArrayList<>();
        try (PreparedStatement ps = connection.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Category c = new Category(rs.getLong("id"), rs.getString("name"), rs.getString("slug"));
                c.setProductCount(rs.getInt("product_count"));
                list.add(c);
            }
        }
        return list;
    }

    public boolean nameExists(String name, long excludeId) throws SQLException {
        String sql = "SELECT 1 FROM categories WHERE LOWER(name) = LOWER(?) AND id <> ?";
        try (PreparedStatement ps = connection.prepareStatement(sql)) {
            ps.setNString(1, name);
            ps.setLong(2, excludeId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    public long insert(String name) throws SQLException {
        String slug = uniqueSlug(toSlug(name), 0);
        String sql = "INSERT INTO categories (name, slug) OUTPUT INSERTED.id VALUES (?, ?)";
        try (PreparedStatement ps = connection.prepareStatement(sql)) {
            ps.setNString(1, name);
            ps.setString(2, slug);
            try (ResultSet rs = ps.executeQuery()) {
                rs.next();
                return rs.getLong(1);
            }
        }
    }

    public boolean update(long id, String name) throws SQLException {
        String slug = uniqueSlug(toSlug(name), id);
        String sql = "UPDATE categories SET name = ?, slug = ? WHERE id = ?";
        try (PreparedStatement ps = connection.prepareStatement(sql)) {
            ps.setNString(1, name);
            ps.setString(2, slug);
            ps.setLong(3, id);
            return ps.executeUpdate() > 0;
        }
    }

    public int countProducts(long categoryId) throws SQLException {
        try (PreparedStatement ps = connection.prepareStatement("SELECT COUNT(*) FROM products WHERE category_id = ?")) {
            ps.setLong(1, categoryId);
            try (ResultSet rs = ps.executeQuery()) {
                rs.next();
                return rs.getInt(1);
            }
        }
    }

    /** Xóa danh mục (chỉ gọi khi danh mục không còn sản phẩm). */
    public boolean delete(long id) throws SQLException {
        try (PreparedStatement ps = connection.prepareStatement("DELETE FROM categories WHERE id = ?")) {
            ps.setLong(1, id);
            return ps.executeUpdate() > 0;
        }
    }

    private String uniqueSlug(String base, long excludeId) throws SQLException {
        String slug = base;
        int n = 2;
        while (slugExists(slug, excludeId)) {
            slug = base + "-" + n++;
        }
        return slug;
    }

    private boolean slugExists(String slug, long excludeId) throws SQLException {
        try (PreparedStatement ps = connection.prepareStatement("SELECT 1 FROM categories WHERE slug = ? AND id <> ?")) {
            ps.setString(1, slug);
            ps.setLong(2, excludeId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    /** "Bánh Kem & Bánh Ngọt" -> "banh-kem-banh-ngot" */
    public static String toSlug(String input) {
        String s = input == null ? "" : input.trim().toLowerCase(Locale.ROOT)
                .replace('đ', 'd');
        s = Normalizer.normalize(s, Normalizer.Form.NFD).replaceAll("\\p{M}+", "");
        s = s.replaceAll("[^a-z0-9]+", "-").replaceAll("(^-+|-+$)", "");
        return s.isEmpty() ? "danh-muc" : s;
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
