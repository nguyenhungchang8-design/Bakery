package controller.user;

import dal.*;
import jakarta.servlet.*;
import jakarta.servlet.http.*;
import java.io.*;
import model.*;
import util.*;

/**
 * Thành viên phụ trách: TV1 - Duy Le
 * ProfileController - cập nhật thông tin cá nhân & đổi mật khẩu tại /profile.
 */
public class ProfileController extends HttpServlet {

    private final String PROFILE_PAGE = "/views/user/profile.jsp";
    private final String LOGIN_URL = "/login";

    /** Mở trang hồ sơ cá nhân (forward sang profile.jsp). */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        RequestDispatcher rd = request.getRequestDispatcher(PROFILE_PAGE);
        rd.forward(request, response);
    }

    /** Xử lý cập nhật thông tin (updateInfo) hoặc đổi mật khẩu (changePassword). */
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
        String error;
        String message = null;

        if ("updateInfo".equals(action)) {
            error = updateInfo(request, account);
            message = "Đã lưu thông tin cá nhân.";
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

    /** Cập nhật họ tên và số điện thoại. */
    private String updateInfo(HttpServletRequest request, User account) {
        String fullName = ValidationUtil.normalizeSpaces(request.getParameter("fullName"));
        String phone = request.getParameter("phone");
        phone = (phone == null) ? "" : phone.trim();

        if (!ValidationUtil.isValidName(fullName)) {
            return "Họ tên chỉ gồm chữ cái và khoảng trắng (2-50 ký tự).";
        }
        if (!ValidationUtil.isValidPhone(phone)) {
            return "Số điện thoại phải gồm đúng 10 chữ số và bắt đầu bằng 0.";
        }

        UserDAO dao = new UserDAO();
        if (!dao.updateProfile(account.getId(), fullName, phone)) {
            return "Không lưu được thông tin, vui lòng thử lại.";
        }
        account.setFullName(fullName);
        account.setPhone(phone);
        return null;
    }

    /** Kiểm tra mật khẩu hiện tại và cập nhật mật khẩu mới. */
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
