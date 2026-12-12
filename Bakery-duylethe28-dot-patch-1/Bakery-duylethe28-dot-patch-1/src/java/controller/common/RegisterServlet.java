package controller.common;

import dal.UserDAO;
import java.io.IOException;
import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import model.User;
import util.ValidationUtil;

/**
 * RegisterServlet - xử lý đăng ký tài khoản tại địa chỉ /register.
 *
 *   GET  /register -> hiện trang đăng ký (register.jsp)
 *   POST /register -> kiểm tra dữ liệu, tạo tài khoản mới (role 'user')
 */
@WebServlet(name = "RegisterServlet", urlPatterns = {"/register"})
public class RegisterServlet extends HttpServlet {

    private final String REGISTER_PAGE = "/views/common/register.jsp";
    private final String LOGIN_PAGE = "/views/common/login.jsp";

    /**
     * Phương thức GET: chỉ mở trang đăng ký (forward sang register.jsp).
     */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        RequestDispatcher rd = request.getRequestDispatcher(REGISTER_PAGE);
        rd.forward(request, response);
    }

    /**
     * Phương thức POST: người dùng bấm nút "Đăng ký".
     *
     * Luồng: 1) Lấy username, email, phone, password, confirmPassword từ form
     *        2) Kiểm tra định dạng từng trường bằng ValidationUtil (dừng ở lỗi đầu tiên):
     *           tên đăng nhập -> email -> SĐT (nếu có nhập) -> mật khẩu -> nhập lại mật khẩu
     *        3) UserDAO.isUsernameExist() / isEmailExist() -> trùng thì báo lỗi
     *        4) UserDAO.register() thêm vào DB
     *        5) Thành công -> forward sang login.jsp kèm thông báo "Đăng ký thành công"
     *           Thất bại      -> quay lại register.jsp kèm thông báo lỗi
     */
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String username = ValidationUtil.normalizeSpaces(request.getParameter("username")).toLowerCase();
        String email = ValidationUtil.normalizeSpaces(request.getParameter("email")).toLowerCase();
        String phone = ValidationUtil.normalizeSpaces(request.getParameter("phone"));
        String password = request.getParameter("password");
        String confirm = request.getParameter("confirmPassword");

        String error = null;
        if (!ValidationUtil.isValidUsername(username)) {
            error = "Tên đăng nhập gồm 4-20 ký tự: bắt đầu bằng chữ cái thường, chỉ dùng a-z, 0-9 và dấu _ "
                  + "(không dùng tên admin, guest...).";
        } else if (!ValidationUtil.isValidEmail(email)) {
            error = "Email không đúng định dạng (ví dụ: ten@gmail.com).";
        } else if (!phone.isEmpty() && !ValidationUtil.isValidPhone(phone)) {
            error = "Số điện thoại phải gồm đúng 10 chữ số và bắt đầu bằng 0.";
        } else if (!ValidationUtil.isValidPassword(password)) {
            error = "Mật khẩu phải có từ 6 đến 50 ký tự.";
        } else if (!password.equals(confirm)) {
            error = "Mật khẩu nhập lại không khớp.";
        }

        UserDAO dao = new UserDAO();
        if (error == null && dao.isUsernameExist(username)) {
            error = "Tên đăng nhập này đã có người dùng.";
        }
        if (error == null && dao.isEmailExist(email)) {
            error = "Email này đã được đăng ký.";
        }

        if (error == null) {
            User u = new User();
            u.setFullName(username); // chỉ dùng tên đăng nhập: tên hiển thị = tên đăng nhập
            u.setEmail(email);
            u.setPhone(phone.isEmpty() ? null : phone);
            u.setPassword(password);
            if (!dao.register(u, username)) {
                error = "Đăng ký thất bại, vui lòng thử lại.";
            }
        }

        if (error != null) {
            request.setAttribute("error", error);
            request.getRequestDispatcher(REGISTER_PAGE).forward(request, response);
        } else {
            request.setAttribute("success", "Đăng ký thành công! Đăng nhập bằng email hoặc tên đăng nhập của bạn.");
            request.getRequestDispatcher(LOGIN_PAGE).forward(request, response);
        }
    }
}
