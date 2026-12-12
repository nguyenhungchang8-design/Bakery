package controller.user;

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
import util.ValidationUtil;

/**
 * ProfileServlet - cập nhật thông tin cá nhân & đổi mật khẩu tại /profile.
 * Hai form trong profile.jsp cùng gửi về đây, phân biệt bằng input ẩn name="action":
 *   action = updateInfo     -> đổi số điện thoại (tên đăng nhập chỉ xem, không đổi)
 *   action = changePassword -> đổi mật khẩu
 * (Trang này đã được AuthFilter bảo vệ: phải đăng nhập mới vào được.)
 */
@WebServlet(name = "ProfileServlet", urlPatterns = {"/profile"})
public class ProfileServlet extends HttpServlet {

    private final String PROFILE_PAGE = "/views/user/profile.jsp";
    private final String LOGIN_URL = "/login";

    /**
     * Phương thức GET: mở trang hồ sơ (forward sang profile.jsp).
     */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        RequestDispatcher rd = request.getRequestDispatcher(PROFILE_PAGE);
        rd.forward(request, response);
    }

    /**
     * Phương thức POST: người dùng bấm "Lưu thông tin" hoặc "Cập nhật mật khẩu".
     *
     * Luồng: 1) Lấy User đang đăng nhập từ session (không có -> đẩy về /login)
     *        2) Đọc param "action" rồi gọi updateInfo() hoặc changePassword()
     *        3) Thành công -> lưu thông báo vào session "profileMessage" rồi redirect /profile
     *           (redirect để F5 không gửi lại form; profile.jsp tự hiện rồi xóa thông báo)
     *        4) Có lỗi -> đặt request "profileError" rồi forward lại profile.jsp
     */
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession(false);
        User account = (session == null) ? null : (User) session.getAttribute("account");
        if (account == null) {
            response.sendRedirect(request.getContextPath() + LOGIN_URL);
            return;
        }

        String action = request.getParameter("action");
        String error = null;
        String message = null;

        if ("updateInfo".equals(action)) {
            error = updateInfo(request, account);
            message = "Đã lưu số điện thoại.";
        } else if ("changePassword".equals(action)) {
            error = changePassword(request, account);
            message = "Đã cập nhật mật khẩu mới.";
        } else {
            error = "Yêu cầu không hợp lệ.";
        }

        if (error != null) {
            request.setAttribute("profileError", error);
            request.getRequestDispatcher(PROFILE_PAGE).forward(request, response);
        } else {
            session.setAttribute("profileMessage", message);
            response.sendRedirect(request.getContextPath() + "/profile");
        }
    }

    /**
     * Đổi số điện thoại.
     *
     * Luồng: kiểm tra định dạng bằng ValidationUtil -> UserDAO.updatePhone() -> cập nhật luôn đối tượng
     *        trong session để trang hiện số mới ngay.
     *
     * @return null nếu thành công, ngược lại là câu thông báo lỗi
     */
    private String updateInfo(HttpServletRequest request, User account) {
        String phone = request.getParameter("phone");

        phone = (phone == null) ? "" : phone.trim();

        if (!ValidationUtil.isValidPhone(phone)) {
            return "Số điện thoại phải gồm đúng 10 chữ số và bắt đầu bằng 0.";
        }

        UserDAO dao = new UserDAO();
        if (!dao.updatePhone(account.getId(), phone)) {
            return "Không lưu được thông tin, vui lòng thử lại.";
        }
        account.setPhone(phone);
        return null;
    }

    /**
     * Đổi mật khẩu.
     *
     * Luồng: kiểm tra mật khẩu mới (>= 6 ký tự, khớp xác nhận)
     *        -> UserDAO.checkPassword() xác nhận mật khẩu hiện tại
     *        -> UserDAO.changePassword() ghi mật khẩu mới.
     *
     * @return null nếu thành công, ngược lại là câu thông báo lỗi
     */
    private String changePassword(HttpServletRequest request, User account) {
        String current = request.getParameter("currentPassword");
        String newPass = request.getParameter("newPassword");
        String confirm = request.getParameter("confirmPassword");

        if (!ValidationUtil.isValidPassword(newPass)) {
            return "Mật khẩu mới phải có từ 6 đến 50 ký tự.";
        }
        if (!newPass.equals(confirm)) {
            return "Mật khẩu xác nhận không khớp.";
        }

        UserDAO dao = new UserDAO();
        if (current == null || !dao.checkPassword(account.getId(), current)) {
            return "Mật khẩu hiện tại không đúng.";
        }
        if (!dao.changePassword(account.getId(), newPass)) {
            return "Không đổi được mật khẩu, vui lòng thử lại.";
        }
        return null;
    }
}
