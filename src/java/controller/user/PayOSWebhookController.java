package controller.user;

import dal.*;
import jakarta.servlet.*;
import jakarta.servlet.http.*;
import java.io.*;
import java.nio.charset.StandardCharsets;
import util.*;

/**
 * Thành viên phụ trách: TV3 - Hung Chang
 * Webhook nhận thông báo thanh toán tự động từ PayOS.
 * Khi chạy localhost: bật ngrok (ngrok http 8080) và dán https://<domain>/Bakery/payos-webhook lên PayOS.
 */
public class PayOSWebhookController extends HttpServlet {

    /** Endpoint kiểm tra kết nối webhook PayOS (trả 200 OK). */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("application/json;charset=UTF-8");
        response.setStatus(HttpServletResponse.SC_OK);
        response.getWriter().write("{\"error\":0,\"message\":\"PayOS webhook is ready\"}");
    }

    /** Nhận callback thanh toán từ PayOS, xác thực chữ ký HMAC-SHA256 và cập nhật đã thanh toán. */
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding(StandardCharsets.UTF_8.name());
        response.setContentType("application/json;charset=UTF-8");

        StringBuilder body = new StringBuilder();
        try (BufferedReader reader = request.getReader()) {
            String line;
            while ((line = reader.readLine()) != null) {
                body.append(line);
            }
        }

        String json = body.toString().trim();
        // PayOS gửi request rỗng hoặc orderCode=123 khi bấm Lưu/Xác thực Webhook URL
        if (json.isEmpty() || "{}".equals(json)) {
            response.setStatus(HttpServletResponse.SC_OK);
            response.getWriter().write("{\"error\":0,\"message\":\"Ok\"}");
            return;
        }

        PayOSService payos = new PayOSService(getServletContext());
        long orderCode = payos.extractWebhookOrderCode(json);
        if (orderCode == 123L || orderCode <= 0) {
            response.setStatus(HttpServletResponse.SC_OK);
            response.getWriter().write("{\"error\":0,\"message\":\"Ok\"}");
            return;
        }

        if (!payos.verifyWebhookSignature(json)) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            response.getWriter().write("{\"error\":1,\"message\":\"Invalid signature\"}");
            return;
        }

        String ref = payos.extractWebhookReference(json);
        new PaymentDAO().markPaid(orderCode, ref != null ? ref : ("PAYOS-" + orderCode));

        response.setStatus(HttpServletResponse.SC_OK);
        response.getWriter().write("{\"error\":0,\"message\":\"Ok\"}");
    }
}
