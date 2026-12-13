package util;

import com.google.gson.*;
import jakarta.servlet.*;
import java.io.*;
import java.net.URI;
import java.net.http.*;
import java.nio.charset.StandardCharsets;
import java.security.*;
import java.time.*;
import java.util.*;
import java.util.stream.Collectors;
import javax.crypto.Mac;
import javax.crypto.spec.SecretKeySpec;
import model.*;

/**
 * Thành viên phụ trách: TV3 - Hung Chang
 * Cầu nối gọi PayOS REST API v2 sử dụng Gson (tạo QR, kiểm tra trạng thái, xác thực webhook).
 */
public class PayOSService {

    private final Properties props = new Properties();
    private final Gson gson = new Gson();
    private final HttpClient http = HttpClient.newBuilder().connectTimeout(Duration.ofSeconds(10)).build();

    /** Khởi tạo PayOSService và nạp cấu hình từ classpath (dùng ngoài Servlet). */
    public PayOSService() {
        this(null);
    }

    /** Khởi tạo PayOSService và nạp cấu hình từ WEB-INF/PayOS.properties. */
    public PayOSService(ServletContext context) {
        loadProps(getClass().getClassLoader().getResourceAsStream("../PayOS.properties"));
        if (context != null) {
            loadProps(context.getResourceAsStream("/WEB-INF/PayOS.properties"));
        }
    }

    /** Đọc các giá trị cấu hình hợp lệ (bỏ qua giá trị rỗng hoặc placeholder YOUR_*). */
    private void loadProps(InputStream is) {
        if (is == null) return;
        try (is) {
            Properties temp = new Properties();
            temp.load(is);
            for (String key : temp.stringPropertyNames()) {
                String val = temp.getProperty(key, "").trim();
                if (!val.isEmpty() && !val.startsWith("YOUR_")) {
                    props.setProperty(key, val);
                }
            }
        } catch (IOException ex) {
            ex.printStackTrace();
        }
    }

    /** Lấy giá trị cấu hình theo key, trả về giá trị mặc định nếu không có. */
    private String prop(String key, String def) {
        return props.getProperty(key, def).trim();
    }

    /** Kiểm tra đã cấu hình đủ clientId, apiKey và checksumKey của PayOS chưa. */
    public boolean isConfigured() {
        return !prop("payos.clientId", "").isEmpty()
                && !prop("payos.apiKey", "").isEmpty()
                && !prop("payos.checksumKey", "").isEmpty();
    }

    /** DTO chứa thông tin tài khoản, nội dung chuyển khoản và QR trả về từ PayOS. */
    public static class PayOSPaymentData {
        private long orderCode;
        private long amount;
        private String description, bin, accountNumber, accountName, qrCode, checkoutUrl;

        public long getOrderCode() { return orderCode; }
        public long getAmount() { return amount; }
        public String getDescription() { return description; }
        public String getBin() { return bin; }
        public String getAccountNumber() { return accountNumber; }
        public String getAccountName() { return accountName; }
        public String getQrCode() { return qrCode; }
        public String getCheckoutUrl() { return checkoutUrl; }
    }

    /** Gọi PayOS tạo yêu cầu thanh toán và trả về thông tin chuyển khoản + mã QR. */
    public PayOSPaymentData createPaymentData(long orderCode, long amountVnd, String description) {
        if (!isConfigured()) return null;

        String returnUrl = prop("payos.returnUrl", "http://localhost:8080/Bakery/checkout?action=payosReturn");
        String cancelUrl = prop("payos.cancelUrl", "http://localhost:8080/Bakery/checkout?action=payosCancel");
        String safeDesc = description == null ? ("DL" + orderCode) : description.replace("\"", "");
        if (safeDesc.length() > 25) safeDesc = safeDesc.substring(0, 25);

        String rawSign = "amount=" + amountVnd + "&cancelUrl=" + cancelUrl
                + "&description=" + safeDesc + "&orderCode=" + orderCode + "&returnUrl=" + returnUrl;

        JsonObject req = new JsonObject();
        req.addProperty("orderCode", orderCode);
        req.addProperty("amount", amountVnd);
        req.addProperty("description", safeDesc);
        req.addProperty("cancelUrl", cancelUrl);
        req.addProperty("returnUrl", returnUrl);
        req.addProperty("signature", hmacSha256(rawSign, prop("payos.checksumKey", "")));

        JsonObject data = getDataObject(sendRequest("/v2/payment-requests", gson.toJson(req)));
        return data == null ? null : gson.fromJson(data, PayOSPaymentData.class);
    }

    /** Hỏi trực tiếp PayOS API xem đơn hàng đã thanh toán (PAID) hay chưa. */
    public boolean isOrderPaidOnPayOS(long orderCode) {
        if (!isConfigured()) return false;
        JsonObject data = getDataObject(sendRequest("/v2/payment-requests/" + orderCode, null));
        return data != null && "PAID".equalsIgnoreCase(getStr(data, "status"));
    }

    /** Xác thực chữ ký HMAC-SHA256 từ JSON webhook do PayOS gửi về. */
    public boolean verifyWebhookSignature(String webhookJson) {
        if (!isConfigured() || webhookJson == null) return false;
        try {
            JsonObject root = JsonParser.parseString(webhookJson).getAsJsonObject();
            String receivedSig = getStr(root, "signature");
            JsonObject data = root.has("data") && root.get("data").isJsonObject() ? root.getAsJsonObject("data") : null;
            if (receivedSig == null || data == null) return false;

            String raw = data.entrySet().stream()
                    .sorted(Map.Entry.comparingByKey())
                    .map(e -> e.getKey() + "=" + (e.getValue().isJsonNull() ? "" : e.getValue().getAsString()))
                    .collect(Collectors.joining("&"));
            String expectedSig = hmacSha256(raw, prop("payos.checksumKey", ""));
            return MessageDigest.isEqual(
                    expectedSig.getBytes(StandardCharsets.UTF_8),
                    receivedSig.toLowerCase().getBytes(StandardCharsets.UTF_8));
        } catch (Exception ex) {
            return false;
        }
    }

    /** Trích xuất mã đơn hàng (orderCode) từ payload JSON của webhook PayOS. */
    public long extractWebhookOrderCode(String webhookJson) {
        JsonObject data = getDataObject(webhookJson);
        return (data != null && data.has("orderCode") && !data.get("orderCode").isJsonNull())
                ? data.get("orderCode").getAsLong() : -1;
    }

    /** Trích xuất mã tham chiếu giao dịch (reference hoặc paymentLinkId) từ webhook PayOS. */
    public String extractWebhookReference(String webhookJson) {
        JsonObject data = getDataObject(webhookJson);
        if (data == null) return null;
        String ref = getStr(data, "reference");
        return (ref != null && !ref.isEmpty()) ? ref : getStr(data, "paymentLinkId");
    }

    /** Bóc đối tượng JSON con "data" từ chuỗi JSON phản hồi/webhook của PayOS. */
    private JsonObject getDataObject(String json) {
        if (json == null || json.isBlank()) return null;
        try {
            JsonObject root = JsonParser.parseString(json).getAsJsonObject();
            return (root.has("data") && root.get("data").isJsonObject()) ? root.getAsJsonObject("data") : null;
        } catch (Exception ex) {
            return null;
        }
    }

    /** Lấy giá trị chuỗi an toàn theo key từ JsonObject (trả về null nếu thiếu hoặc null). */
    private String getStr(JsonObject obj, String key) {
        JsonElement el = obj.get(key);
        return (el != null && !el.isJsonNull()) ? el.getAsString() : null;
    }

    /** Gửi HTTP GET hoặc POST tới PayOS API kèm header xác thực x-client-id và x-api-key. */
    private String sendRequest(String path, String jsonBody) {
        try {
            HttpRequest.Builder builder = HttpRequest.newBuilder()
                    .uri(URI.create(prop("payos.apiBase", "https://api-merchant.payos.vn") + path))
                    .timeout(Duration.ofSeconds(15))
                    .header("x-client-id", prop("payos.clientId", ""))
                    .header("x-api-key", prop("payos.apiKey", ""));
            if (jsonBody != null) {
                builder.header("Content-Type", "application/json")
                       .POST(HttpRequest.BodyPublishers.ofString(jsonBody, StandardCharsets.UTF_8));
            } else {
                builder.GET();
            }
            HttpResponse<String> resp = http.send(builder.build(), HttpResponse.BodyHandlers.ofString(StandardCharsets.UTF_8));
            if (resp.statusCode() >= 200 && resp.statusCode() < 300) return resp.body();
            System.err.println("[PayOS] HTTP " + resp.statusCode() + " (" + path + "): " + resp.body());
        } catch (IOException | InterruptedException ex) {
            ex.printStackTrace();
        }
        return null;
    }

    /** Tính chữ ký bảo mật HMAC-SHA256 dạng chuỗi hex chữ thường. */
    private String hmacSha256(String data, String key) {
        try {
            Mac mac = Mac.getInstance("HmacSHA256");
            mac.init(new SecretKeySpec(key.getBytes(StandardCharsets.UTF_8), "HmacSHA256"));
            byte[] hash = mac.doFinal(data.getBytes(StandardCharsets.UTF_8));
            StringBuilder hex = new StringBuilder(hash.length * 2);
            for (byte b : hash) hex.append(String.format("%02x", b & 0xff));
            return hex.toString();
        } catch (GeneralSecurityException ex) {
            throw new IllegalStateException("Cannot compute HMAC-SHA256", ex);
        }
    }
}
