package controller.user;

import dal.*;
import jakarta.servlet.*;
import jakarta.servlet.http.*;
import java.io.*;

/**
 * Thành viên phụ trách: TV2 - Bach
 * Controller trang cửa hàng (/shop): nạp danh mục và sản phẩm từ DB, hỗ trợ lọc/tìm kiếm/sắp xếp.
 */
public class ShopController extends HttpServlet {

    /** Nạp danh mục và danh sách sản phẩm đang bán từ BakeryDB rồi forward sang shop.jsp. */
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        Long categoryId = parseLongObj(req.getParameter("categoryId"));
        String keyword = req.getParameter("q");
        String sort = req.getParameter("sort");

        try (ProductDAO productDAO = new ProductDAO();
             CategoryDAO categoryDAO = new CategoryDAO()) {
            req.setAttribute("categories", categoryDAO.getAllWithProductCount());
            req.setAttribute("products", productDAO.getActiveProductsForUser(categoryId, keyword, sort));
            req.setAttribute("selectedCategoryId", categoryId);
            req.setAttribute("keyword", keyword == null ? "" : keyword.trim());
            req.setAttribute("selectedSort", sort == null ? "default" : sort);
            req.setAttribute("shopLoaded", Boolean.TRUE);
            req.getRequestDispatcher("/views/user/shop.jsp").forward(req, resp);
        } catch (Exception e) {
            throw new ServletException("Lỗi tải danh sách sản phẩm cửa hàng", e);
        }
    }

    /** Chuyển chuỗi số sang Long an toàn, trả về null nếu rỗng hoặc không hợp lệ. */
    private Long parseLongObj(String val) {
        if (val == null || val.isBlank()) return null;
        try {
            long n = Long.parseLong(val.trim());
            return n > 0 ? n : null;
        } catch (NumberFormatException e) {
            return null;
        }
    }
}
