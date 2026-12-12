package filter;

import java.io.IOException;
import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import model.User;

/**
 * AuthFilter - "người gác cổng": chặn truy cập vào trang cần đăng nhập / cần quyền Admin.
 *
 * Chỉ chạy với các đường dẫn khai báo trong urlPatterns bên dưới:
 *   - Khu Admin (/views/admin/*, /admin/*)           -> phải là admin
 *   - Trang riêng của tài khoản (profile, đơn hàng, bill) -> phải đăng nhập
 *
 * Muốn bảo vệ thêm trang/servlet mới: chỉ cần thêm đường dẫn vào urlPatterns.
 * (Đường dẫn bắt đầu bằng /views/admin hoặc /admin sẽ tự được tính là khu Admin.)
 * Khách (session "guest") cũng bị đẩy về trang đăng nhập, vì các khách dùng chung 1 id
 * nên không được xem hồ sơ / đơn hàng / bill (sẽ lộ dữ liệu của nhau).
 */
@WebFilter(filterName = "AuthFilter", urlPatterns = {
    "/views/admin/*", "/admin/*",
    "/views/user/profile.jsp", "/views/user/my-orders.jsp", "/views/user/bill.jsp",
    "/profile", "/my-orders", "/bill"
})
public class AuthFilter implements Filter {

    /**
     * Chạy trước mỗi request khớp urlPatterns.
     *
     * Luồng: 1) Lấy User từ session "account" (không có session -> account = null)
     *        2) account == null hoặc đang là khách -> redirect sang /login
     *        3) Vào khu Admin mà không phải admin -> trả mã 403 và forward sang 403.jsp
     *        4) Hợp lệ -> chain.doFilter() cho request đi tiếp tới trang/servlet đích
     */
    @Override
    public void doFilter(ServletRequest req, ServletResponse res, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest request = (HttpServletRequest) req;
        HttpServletResponse response = (HttpServletResponse) res;

        HttpSession session = request.getSession(false);
        User account = (session == null) ? null : (User) session.getAttribute("account");
        String path = request.getServletPath(); // vd: /views/admin/dashboard.jsp

        boolean isGuest = (session != null && session.getAttribute("guest") != null);
        if (account == null || isGuest) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        boolean isAdminArea = path.startsWith("/views/admin") || path.startsWith("/admin");
        if (isAdminArea && !account.isAdmin()) {
            response.setStatus(HttpServletResponse.SC_FORBIDDEN);
            request.getRequestDispatcher("/views/common/403.jsp").forward(request, response);
            return;
        }

        chain.doFilter(request, response);
    }
}
