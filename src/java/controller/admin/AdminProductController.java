package controller.admin;

import dal.CategoryDAO;
import dal.ProductDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import jakarta.servlet.http.Part;
import util.SessionUtil;

import java.io.IOException;
import java.io.InputStream;
import java.math.BigDecimal;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.StandardCopyOption;
import java.util.Locale;
import java.util.Set;

/**
 * Thành viên phụ trách: TV4 - Huy
 * Quản lý sản phẩm: danh sách, thêm, sửa, ẩn/hiện, nhập kho, upload ảnh.
 * GET  /admin/products                      -> views/admin/manage-products.jsp
 * POST /admin/products (action = create | update | toggle | restock)
 */
@MultipartConfig(fileSizeThreshold = 1024 * 1024, maxFileSize = 5L * 1024 * 1024, maxRequestSize = 6L * 1024 * 1024)
public class AdminProductController extends HttpServlet {

    private static final Set<String> IMAGE_EXT = Set.of("png", "jpg", "jpeg", "gif", "webp");
    private static final String IMAGE_DIR = "/uploads";

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        if (!SessionUtil.isAdmin(req)) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Chỉ Admin mới có quyền quản lý sản phẩm.");
            return;
        }
        try (ProductDAO productDAO = new ProductDAO(); CategoryDAO categoryDAO = new CategoryDAO()) {
            req.setAttribute("products", productDAO.getAllForAdmin());
            req.setAttribute("categories", categoryDAO.getAllWithProductCount());
            req.setAttribute("activeTab", "categories".equals(req.getParameter("tab")) ? "categories" : "products");
            req.setAttribute("productsLoaded", Boolean.TRUE);

            HttpSession session = req.getSession();
            moveFlash(session, req, "flashSuccess");
            moveFlash(session, req, "flashError");
            req.getRequestDispatcher("/views/admin/manage-products.jsp").forward(req, resp);
        } catch (Exception e) {
            throw new ServletException("Lỗi tải trang quản lý sản phẩm", e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        if (!SessionUtil.isAdmin(req)) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Chỉ Admin mới có quyền quản lý sản phẩm.");
            return;
        }
        HttpSession session = req.getSession();
        try (ProductDAO dao = new ProductDAO()) {
            String action = req.getParameter("action");
            if ("create".equals(action) || "update".equals(action)) {
                saveProduct(req, session, dao, "update".equals(action));
            } else if ("toggle".equals(action)) {
                long id = Long.parseLong(req.getParameter("id"));
                if (dao.toggleActive(id)) {
                    session.setAttribute("flashSuccess", "Đã đổi trạng thái hiển thị sản phẩm #" + id + ".");
                } else {
                    session.setAttribute("flashError", "Không tìm thấy sản phẩm #" + id + ".");
                }
            } else if ("restock".equals(action)) {
                long id = Long.parseLong(req.getParameter("id"));
                int qty = Integer.parseInt(req.getParameter("quantity").trim());
                if (qty <= 0) {
                    session.setAttribute("flashError", "Số lượng nhập kho phải lớn hơn 0.");
                } else if (dao.restock(id, qty)) {
                    session.setAttribute("flashSuccess", "Đã nhập thêm " + qty + " sản phẩm vào kho (#" + id + ").");
                } else {
                    session.setAttribute("flashError", "Không tìm thấy sản phẩm #" + id + ".");
                }
            } else {
                session.setAttribute("flashError", "Hành động không hợp lệ.");
            }
        } catch (NumberFormatException e) {
            session.setAttribute("flashError", "Dữ liệu số không hợp lệ (mã, giá hoặc số lượng).");
        } catch (IllegalStateException e) {
            // vượt giới hạn dung lượng upload
            session.setAttribute("flashError", "Ảnh quá lớn (tối đa 5MB).");
        } catch (IllegalArgumentException e) {
            session.setAttribute("flashError", e.getMessage());
        } catch (Exception e) {
            throw new ServletException("Lỗi xử lý sản phẩm", e);
        }
        resp.sendRedirect(req.getContextPath() + "/admin/products");
    }

    private void saveProduct(HttpServletRequest req, HttpSession session, ProductDAO dao, boolean isUpdate) throws Exception {
        String name = trim(req.getParameter("name"));
        String options = trim(req.getParameter("options"));
        String description = trim(req.getParameter("description"));
        if (name.isEmpty() || name.length() > 200) {
            throw new IllegalArgumentException("Tên sản phẩm phải từ 1 đến 200 ký tự.");
        }
        if (options.length() > 200) {
            throw new IllegalArgumentException("Tùy chọn tối đa 200 ký tự.");
        }
        long categoryId = Long.parseLong(req.getParameter("categoryId"));
        BigDecimal price = new BigDecimal(req.getParameter("price").trim());
        int stock = Integer.parseInt(trim(req.getParameter("stock")).isEmpty() ? "0" : req.getParameter("stock").trim());
        if (price.signum() < 0) {
            throw new IllegalArgumentException("Giá sản phẩm không được âm.");
        }
        if (stock < 0) {
            throw new IllegalArgumentException("Tồn kho không được âm.");
        }
        String imageUrl = saveUploadedImage(req, name);

        try {
            if (isUpdate) {
                long id = Long.parseLong(req.getParameter("id"));
                if (dao.update(id, categoryId, name, price, stock, options, description, imageUrl)) {
                    session.setAttribute("flashSuccess", "Đã cập nhật sản phẩm \"" + name + "\".");
                } else {
                    session.setAttribute("flashError", "Không tìm thấy sản phẩm #" + id + ".");
                }
            } else {
                long id = dao.insert(categoryId, name, price, stock, options, description, imageUrl);
                session.setAttribute("flashSuccess", "Đã thêm sản phẩm \"" + name + "\" (#" + id + ").");
            }
        } catch (java.sql.SQLException e) {
            // thường do khóa ngoại: danh mục không tồn tại
            throw new IllegalArgumentException("Không lưu được sản phẩm (kiểm tra lại danh mục): " + e.getMessage());
        }
    }

    /** Lưu file ảnh upload vào /uploads, trả về URL tương đối (vd /uploads/xxx.png) hoặc null nếu không có file. */
    private String saveUploadedImage(HttpServletRequest req, String productName) throws IOException, ServletException {
        Part part = req.getPart("image");
        if (part == null || part.getSize() == 0 || part.getSubmittedFileName() == null
                || part.getSubmittedFileName().isBlank()) {
            return null;
        }
        String original = Path.of(part.getSubmittedFileName()).getFileName().toString();
        int dot = original.lastIndexOf('.');
        String ext = dot < 0 ? "" : original.substring(dot + 1).toLowerCase(Locale.ROOT);
        String type = part.getContentType();
        if (!IMAGE_EXT.contains(ext) || type == null || !type.toLowerCase(Locale.ROOT).startsWith("image/")) {
            throw new IllegalArgumentException("Chỉ chấp nhận ảnh PNG, JPG, GIF hoặc WEBP.");
        }
        String fileName = CategoryDAO.toSlug(productName) + "-" + System.currentTimeMillis() + "." + ext;

        String real = getServletContext().getRealPath(IMAGE_DIR);
        if (real == null) {
            throw new IllegalArgumentException("Không xác định được thư mục lưu ảnh trên server.");
        }
        Path dir = Path.of(real);
        Files.createDirectories(dir);
        try (InputStream in = part.getInputStream()) {
            Files.copy(in, dir.resolve(fileName), StandardCopyOption.REPLACE_EXISTING);
        }
        copyToSourceFolder(dir, fileName);
        return IMAGE_DIR + "/" + fileName;
    }

    /**
 * Thành viên phụ trách: TV4 - Huy
     * Khi chạy trong NetBeans, ảnh được lưu vào thư mục deploy (build/web/...) và sẽ mất sau khi Clean & Build.
     * Nếu tìm được thư mục nguồn web/ tương ứng thì chép thêm một bản vào đó để ảnh không bị mất.
     */
    private void copyToSourceFolder(Path deployedDir, String fileName) {
        try {
            String norm = deployedDir.toString().replace('\\', '/');
            int i = norm.indexOf("/build/web/");
            if (i < 0) {
                return;
            }
            Path webRoot = Path.of(norm.substring(0, i) + "/web");
            if (!Files.isDirectory(webRoot)) {
                return;
            }
            Path srcDir = Path.of(norm.substring(0, i) + "/web/" + norm.substring(i + "/build/web/".length()));
            Files.createDirectories(srcDir);
            Files.copy(deployedDir.resolve(fileName), srcDir.resolve(fileName), StandardCopyOption.REPLACE_EXISTING);
        } catch (IOException | RuntimeException ignored) {
            // không chép được bản nguồn: ảnh vẫn dùng được trong lần chạy hiện tại
        }
    }

    private static void moveFlash(HttpSession session, HttpServletRequest req, String key) {
        Object v = session.getAttribute(key);
        if (v != null) {
            req.setAttribute(key, v);
            session.removeAttribute(key);
        }
    }

    private static String trim(String s) {
        return s == null ? "" : s.trim();
    }
}
