package model;

import java.sql.Timestamp;

/**
 * Model ánh xạ bảng `users` trong BakeryDB.
 * Lưu thông tin tài khoản và phân quyền ('user' hoặc 'admin').
 */
public class User {
    private long id;
    private String fullName;
    private String email;
    private String password;
    private String phone;
    private String role; // 'user' | 'admin'
    private Timestamp createdAt;

    public User() {
    }

    public User(long id, String fullName, String email, String password, String phone, String role, Timestamp createdAt) {
        this.id = id;
        this.fullName = fullName;
        this.email = email;
        this.password = password;
        this.phone = phone;
        this.role = role;
        this.createdAt = createdAt;
    }

    public long getId() {
        return id;
    }

    public void setId(long id) {
        this.id = id;
    }

    public String getFullName() {
        return fullName;
    }

    public void setFullName(String fullName) {
        this.fullName = fullName;
    }

    public String getEmail() {
        return email;
    }

    public void setEmail(String email) {
        this.email = email;
    }

    public String getPassword() {
        return password;
    }

    public void setPassword(String password) {
        this.password = password;
    }

    public String getPhone() {
        return phone;
    }

    public void setPhone(String phone) {
        this.phone = phone;
    }

    public String getRole() {
        return role;
    }

    public void setRole(String role) {
        this.role = role;
    }

    public Timestamp getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(Timestamp createdAt) {
        this.createdAt = createdAt;
    }

    public boolean isAdmin() {
        return "admin".equalsIgnoreCase(this.role);
    }
}
