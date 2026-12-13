package dal;

import java.sql.*;
import java.util.*;
import model.*;

/**
 * Thành viên phụ trách: TV3 - Hung Chang
 * DAO thao tác bảng `cart_items` trong BakeryDB.
 */
public class CartDAO extends DBContext {

    /**
     * Lấy toàn bộ sản phẩm trong giỏ hàng của user kèm tên, giá, tồn kho và ảnh đại diện.
     */
    public List<CartItem> getCartByUserId(long userId) {
        List<CartItem> list = new ArrayList<>();
        String sql = "SELECT c.id, c.user_id, c.product_id, c.selected_option, c.quantity, c.updated_at, "
                + "p.name AS product_name, p.price AS product_price, p.stock AS product_stock, "
                + "(SELECT TOP 1 image_url FROM product_images WHERE product_id = p.id ORDER BY is_primary DESC, sort_order ASC) AS product_image "
                + "FROM cart_items c "
                + "JOIN products p ON c.product_id = p.id "
                + "WHERE c.user_id = ? "
                + "ORDER BY c.updated_at DESC, c.id DESC";
        try (PreparedStatement ps = connection.prepareStatement(sql)) {
            ps.setLong(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    CartItem item = new CartItem(
                            rs.getLong("id"),
                            rs.getLong("user_id"),
                            rs.getLong("product_id"),
                            rs.getString("selected_option"),
                            rs.getInt("quantity"),
                            rs.getTimestamp("updated_at")
                    );
                    item.setProductName(rs.getString("product_name"));
                    item.setProductPrice(rs.getBigDecimal("product_price"));
                    item.setProductStock(rs.getInt("product_stock"));
                    item.setProductImage(rs.getString("product_image"));
                    list.add(item);
                }
            }
        } catch (SQLException ex) {
            ex.printStackTrace();
        }
        return list;
    }

    /**
     * Thêm sản phẩm vào giỏ; kiểm tra sản phẩm đang bán & tồn kho đủ trước khi cộng dồn.
     */
    public boolean addToCart(long userId, long productId, String selectedOption, int quantity) {
        if (quantity <= 0) {
            return false;
        }

        int stock = 0;
        String checkSql = "SELECT stock, is_active FROM products WHERE id = ?";
        try (PreparedStatement ps = connection.prepareStatement(checkSql)) {
            ps.setLong(1, productId);
            try (ResultSet rs = ps.executeQuery()) {
                if (!rs.next() || !rs.getBoolean("is_active")) {
                    return false;
                }
                stock = rs.getInt("stock");
            }
        } catch (SQLException ex) {
            ex.printStackTrace();
            return false;
        }

        if (stock < quantity) {
            return false;
        }

        String opt = selectedOption == null ? "" : selectedOption.trim();
        long existingId = -1;
        int newQty = quantity;

        String findSql = "SELECT id, quantity FROM cart_items "
                + "WHERE user_id = ? AND product_id = ? AND ISNULL(selected_option, '') = ?";
        try (PreparedStatement ps = connection.prepareStatement(findSql)) {
            ps.setLong(1, userId);
            ps.setLong(2, productId);
            ps.setString(3, opt);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    existingId = rs.getLong("id");
                    newQty = rs.getInt("quantity") + quantity;
                }
            }
        } catch (SQLException ex) {
            ex.printStackTrace();
            return false;
        }

        if (existingId > 0) {
            return newQty <= stock && updateQuantity(existingId, userId, newQty);
        }

        String insertSql = "INSERT INTO cart_items (user_id, product_id, selected_option, quantity, updated_at) "
                + "VALUES (?, ?, ?, ?, GETDATE())";
        try (PreparedStatement ps = connection.prepareStatement(insertSql)) {
            ps.setLong(1, userId);
            ps.setLong(2, productId);
            ps.setString(3, opt);
            ps.setInt(4, quantity);
            return ps.executeUpdate() > 0;
        } catch (SQLException ex) {
            ex.printStackTrace();
            return false;
        }
    }

    /**
     * Cập nhật số lượng của 1 dòng trong giỏ (kiểm tra không vượt quá tồn kho); nếu <= 0 thì xóa dòng đó.
     */
    public boolean updateQuantity(long cartItemId, long userId, int quantity) {
        if (quantity <= 0) {
            return removeCartItem(cartItemId, userId);
        }

        String stockSql = "SELECT p.stock, p.is_active FROM cart_items c "
                + "JOIN products p ON c.product_id = p.id "
                + "WHERE c.id = ? AND c.user_id = ?";
        try (PreparedStatement ps = connection.prepareStatement(stockSql)) {
            ps.setLong(1, cartItemId);
            ps.setLong(2, userId);
            try (ResultSet rs = ps.executeQuery()) {
                if (!rs.next() || !rs.getBoolean("is_active") || quantity > rs.getInt("stock")) {
                    return false;
                }
            }
        } catch (SQLException ex) {
            ex.printStackTrace();
            return false;
        }

        String sql = "UPDATE cart_items SET quantity = ?, updated_at = GETDATE() WHERE id = ? AND user_id = ?";
        try (PreparedStatement ps = connection.prepareStatement(sql)) {
            ps.setInt(1, quantity);
            ps.setLong(2, cartItemId);
            ps.setLong(3, userId);
            return ps.executeUpdate() > 0;
        } catch (SQLException ex) {
            ex.printStackTrace();
            return false;
        }
    }

    /**
     * Xóa 1 sản phẩm khỏi giỏ hàng của user.
     */
    public boolean removeCartItem(long cartItemId, long userId) {
        String sql = "DELETE FROM cart_items WHERE id = ? AND user_id = ?";
        try (PreparedStatement ps = connection.prepareStatement(sql)) {
            ps.setLong(1, cartItemId);
            ps.setLong(2, userId);
            return ps.executeUpdate() > 0;
        } catch (SQLException ex) {
            ex.printStackTrace();
            return false;
        }
    }

    /**
     * Xóa toàn bộ giỏ hàng của user.
     */
    public boolean clearCart(long userId) {
        String sql = "DELETE FROM cart_items WHERE user_id = ?";
        try (PreparedStatement ps = connection.prepareStatement(sql)) {
            ps.setLong(1, userId);
            return ps.executeUpdate() >= 0;
        } catch (SQLException ex) {
            ex.printStackTrace();
            return false;
        }
    }

    /**
     * Đếm tổng số lượng sản phẩm trong giỏ hàng của user.
     */
    public int countCartItems(long userId) {
        String sql = "SELECT ISNULL(SUM(quantity), 0) FROM cart_items WHERE user_id = ?";
        try (PreparedStatement ps = connection.prepareStatement(sql)) {
            ps.setLong(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        } catch (SQLException ex) {
            ex.printStackTrace();
        }
        return 0;
    }
}
