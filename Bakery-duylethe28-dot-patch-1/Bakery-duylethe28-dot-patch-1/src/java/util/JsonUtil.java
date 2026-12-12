package util;

/**
 * JsonUtil - hỗ trợ tự ghép chuỗi JSON (không dùng thư viện ngoài).
 */
public class JsonUtil {

    /**
     * Biến 1 chuỗi Java thành chuỗi JSON có dấu nháy kép, đã escape ký tự đặc biệt.
     * Các ký tự < > & cũng được đổi sang dạng \\uXXXX để dữ liệu nhúng vào thẻ <script>
     * trong JSP không thể chứa "</script>" (chống XSS).
     * null -> "".
     */
    public static String quote(String s) {
        if (s == null) {
            s = "";
        }
        StringBuilder sb = new StringBuilder("\"");
        for (int i = 0; i < s.length(); i++) {
            char c = s.charAt(i);
            switch (c) {
                case '"':  sb.append("\\\""); break;
                case '\\': sb.append("\\\\"); break;
                case '\n': sb.append("\\n"); break;
                case '\r': sb.append("\\r"); break;
                case '\t': sb.append("\\t"); break;
                case '<': case '>': case '&': case '\u2028': case '\u2029':
                    sb.append(String.format("\\u%04x", (int) c));
                    break;
                default:
                    if (c < 0x20) {
                        sb.append(String.format("\\u%04x", (int) c));
                    } else {
                        sb.append(c);
                    }
            }
        }
        return sb.append('"').toString();
    }
}
