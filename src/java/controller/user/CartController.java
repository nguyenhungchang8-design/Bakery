package controller.user;

import com.google.gson.*;
import dal.*;
import jakarta.servlet.*;
import jakarta.servlet.http.*;
import java.io.*;
import java.math.BigDecimal;
import java.util.*;
import model.*;

/**
 * Thành viên phụ trách: TV3 - Hung Chang
 * Controller quản lý giỏ hàng của người dùng (/cart): xem, thêm, cập nhật số lượng, xóa món.
 */
public class CartController extends HttpServlet {

    /** Lấy danh sách giỏ hàng, tính tổng tiền và hiển thị trang cart.jsp. */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        User account = (User) session.getAttribute("account");
        if (account == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        CartDAO cartDAO = new CartDAO();
        List<CartItem> cartItems = cartDAO.getCartByUserId(account.getId());
        BigDecimal cartTotal = BigDecimal.ZERO;
        int totalQty = 0;
        for (CartItem item : cartItems) {
            totalQty += item.getQuantity();
            if (item.getProductPrice() != null) {
                cartTotal = cartTotal.add(item.getProductPrice().multiply(BigDecimal.valueOf(item.getQuantity())));
            }
        }

        session.setAttribute("cartCount", totalQty);
        if ("json".equals(request.getParameter("format"))) {
            Map<String, Object> payload = new HashMap<>();
            payload.put("count", totalQty);
            payload.put("total", cartTotal);
            payload.put("items", cartItems);
            response.setContentType("application/json;charset=UTF-8");
            response.getWriter().write(new Gson().toJson(payload));
            return;
        }
        request.setAttribute("cartItems", cartItems);
        request.setAttribute("cartTotal", cartTotal);
        request.getRequestDispatcher("/views/user/cart.jsp").forward(request, response);
    }

    /** Xử lý các thao tác giỏ hàng: add, update, remove, clear. */
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession();
        User account = (User) session.getAttribute("account");
        if (account == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        String action = request.getParameter("action");
        CartDAO cartDAO = new CartDAO();

        boolean ok = true;
        if ("add".equals(action)) {
            long productId = parseLong(request.getParameter("productId"), -1);
            String selectedOption = request.getParameter("selectedOption");
            int quantity = (int) parseLong(request.getParameter("quantity"), 1);
            ok = productId > 0 && cartDAO.addToCart(account.getId(), productId, selectedOption, Math.max(1, quantity));
        } else if ("update".equals(action)) {
            long cartItemId = parseLong(request.getParameter("cartItemId"), -1);
            int quantity = (int) parseLong(request.getParameter("quantity"), 1);
            ok = cartItemId > 0 && cartDAO.updateQuantity(cartItemId, account.getId(), quantity);
        } else if ("remove".equals(action)) {
            long cartItemId = parseLong(request.getParameter("cartItemId"), -1);
            if (cartItemId > 0) {
                cartDAO.removeCartItem(cartItemId, account.getId());
            }
        } else if ("clear".equals(action)) {
            cartDAO.clearCart(account.getId());
        }

        if (!ok) {
            session.setAttribute("cartError", "Số lượng sản phẩm vượt quá tồn kho hoặc sản phẩm đã ngừng bán.");
        }

        int newCount = cartDAO.countCartItems(account.getId());
        session.setAttribute("cartCount", newCount);
        if ("1".equals(request.getParameter("ajax"))) {
            response.setContentType("application/json;charset=UTF-8");
            response.getWriter().write("{\"ok\":" + ok + ",\"cartCount\":" + newCount + "}");
            return;
        }
        if ("1".equals(request.getParameter("buyNow")) && ok) {
            response.sendRedirect(request.getContextPath() + "/checkout");
            return;
        }
        response.sendRedirect(request.getContextPath() + "/cart");
    }

    /** Chuyển chuỗi sang số long an toàn, trả về fallback nếu không hợp lệ. */
    private long parseLong(String val, long fallback) {
        try {
            return Long.parseLong(val);
        } catch (NumberFormatException ex) {
            return fallback;
        }
    }
}
