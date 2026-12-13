package controller.user;

import dal.*;
import jakarta.servlet.*;
import jakarta.servlet.http.*;
import java.io.*;

/**
 * Thành viên phụ trách: TV2 - Bach
 * Controller nạp danh sách sản phẩm nổi bật từ DB cho trang chủ (/home).
 */
public class HomeController extends HttpServlet {

    /** Lấy tối đa 4 sản phẩm nổi bật đang bán từ BakeryDB và hiển thị home.jsp. */
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try (ProductDAO productDAO = new ProductDAO()) {
            req.setAttribute("products", productDAO.getFeaturedProductsForUser(4));
            req.setAttribute("homeLoaded", Boolean.TRUE);
            req.getRequestDispatcher("/views/user/home.jsp").forward(req, resp);
        } catch (Exception e) {
            throw new ServletException("Lỗi tải trang chủ cửa hàng", e);
        }
    }
}
