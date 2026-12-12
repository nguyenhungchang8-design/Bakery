package controller.common;

import dal.UserDAO;
import java.io.IOException;
import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import model.User;

/**
 * LoginServlet - xử lý đăng nhập tại địa chỉ /login.
 *
 * Có 3 chức năng:
 *   GET  /login               -> hiện trang đăng nhập (login.jsp)
 *   GET  /login?action=guest  -> "Tiếp tục với tư cách khách" (không cần tài khoản)
 *   POST /login               -> kiểm tra email + mật khẩu, thành công thì lưu session
 *
 * Quy ước session:
 *   session "account" = đối tượng User đang dùng web (header.jsp, payment.jsp dùng biến này)
 *   session "guest"   = true nếu đó là tài khoản KHÁCH (id tượng trưng = GUEST_ID)
 *
 * Tài khoản khách là 1 dòng có sẵn trong bảng users (xem database/auth_guest.sql),
 * nhờ vậy đơn hàng của khách vẫn lưu được vì orders.user_id có khóa ngoại tới users.id.
 */
@WebServlet(name = "LoginServlet", urlPatterns = {"/login"})
public class LoginServlet extends HttpServlet {

    private final String LOGIN_PAGE = "/views/common/login.jsp";
    private final String USER_HOME = "/views/user/home.jsp";
    private final String ADMIN_HOME = "/views/admin/dashboard.jsp";
    private final String GUEST_HOME = "/index.jsp";
    private final long GUEST_ID = 0; // id tượng trưng cho khách (trùng với dòng trong auth_guest.sql)

    /**
     * Phương thức GET: mở trang đăng nhập hoặc đăng nhập khách.
     *
     * Luồng: 1) Có ?action=guest        -> chạy loginAsGuest()
     *        2) Đã đăng nhập thật (không phải khách) -> chuyển thẳng về trang chủ theo role
     *        3) Còn lại (chưa đăng nhập / đang là khách) -> forward sang login.jsp
     */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = request.getParameter("action");
        if ("guest".equals(action)) {
            loginAsGuest(request, response);
            return;
        }

        HttpSession session = request.getSession(false); // false: không tạo session mới
        if (session != null && session.getAttribute("account") != null
                && session.getAttribute("guest") == null) {
            User account = (User) session.getAttribute("account");
            redirectByRole(account, request, response);
            return;
        }

        RequestDispatcher rd = request.getRequestDispatcher(LOGIN_PAGE);
        rd.forward(request, response);
    }

    /**
     * Phương thức POST: người dùng bấm nút "Đăng nhập" (form trong login.jsp).
     *
     * Luồng: 1) Lấy loginId (email HOẶC tên đăng nhập) và password từ form (getParameter)
     *        2) Để trống                   -> báo lỗi, quay lại login.jsp
     *        3) UserDAO.login() trả null   -> báo "sai tài khoản hoặc mật khẩu"
     *        4) Là tài khoản khách (id = GUEST_ID) -> không cho đăng nhập bằng form
     *        5) Hợp lệ -> lưu User vào session "account" rồi redirect theo role
     *           (admin -> dashboard, user -> trang chủ)
     */
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String loginId = request.getParameter("loginId");
        String password = request.getParameter("password");

        if (loginId == null || loginId.trim().isEmpty() || password == null || password.isEmpty()) {
            showError("Vui lòng nhập email hoặc tên đăng nhập và mật khẩu.", request, response);
            return;
        }

        UserDAO dao = new UserDAO();
        User user = dao.login(loginId.trim().toLowerCase(), password);

        if (user == null || user.getId() == GUEST_ID) {
            showError("Tài khoản hoặc mật khẩu không đúng.", request, response);
            return;
        }

        user.setPassword(null); // không giữ mật khẩu trong session cho an toàn
        HttpSession session = request.getSession(); // lấy session (chưa có thì tạo mới)
        request.changeSessionId();                  // đổi ID session để tránh bị đánh cắp session cũ
        session.removeAttribute("guest");           // không còn là khách
        session.setAttribute("account", user);
        redirectByRole(user, request, response);
    }

    /**
     * ĐĂNG NHẬP VỚI TƯ CÁCH KHÁCH - dành cho người không muốn tạo tài khoản.
     *
     * Luồng: 1) Tạo đối tượng User tượng trưng: id = GUEST_ID, tên "Khách", role 'user'
     *        2) Lưu vào session "account" (header hiện "Chào, Khách") và đặt session "guest" = true
     *        3) Redirect về trang chủ index.jsp
     * Khách được: xem sản phẩm, thêm giỏ hàng, thanh toán (đơn lưu với user_id = GUEST_ID).
     * Khách không được: vào Hồ sơ, Đơn hàng của tôi, Bill - vì mọi khách dùng chung 1 id,
     * cho vào sẽ lộ đơn của nhau (AuthFilter chặn và yêu cầu đăng nhập thật).
     */
    private void loginAsGuest(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        HttpSession session = request.getSession();
        User guest = new User();
        guest.setId(GUEST_ID);
        guest.setFullName("Khách");
        guest.setEmail("guest@bakery.local");
        guest.setRole("user");
        session.setAttribute("account", guest);
        session.setAttribute("guest", true);
        response.sendRedirect(request.getContextPath() + GUEST_HOME);
    }

    /**
     * Chuyển trang theo vai trò: admin -> dashboard, user -> trang chủ.
     * Dùng sendRedirect (đổi URL trình duyệt) để F5 không bị gửi lại form đăng nhập.
     */
    private void redirectByRole(User user, HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        String target = user.isAdmin() ? ADMIN_HOME : USER_HOME;
        response.sendRedirect(request.getContextPath() + target);
    }

    /**
     * Quay lại trang đăng nhập kèm thông báo lỗi.
     * Dùng forward (giữ nguyên request) để login.jsp đọc được ${requestScope.error}.
     */
    private void showError(String message, HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setAttribute("error", message);
        RequestDispatcher rd = request.getRequestDispatcher(LOGIN_PAGE);
        rd.forward(request, response);
    }
}
