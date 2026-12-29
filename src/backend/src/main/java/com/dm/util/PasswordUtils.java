package com.dm.util;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.security.SecureRandom;

/**
 * 密码工具类：SHA-256 加盐哈希。
 *
 * 课程项目采用“每个用户独立随机盐 + SHA-256”的方式，盐值保存在 user.salt 字段。
 * 种子账号为兼容初始化数据，继续使用固定演示盐；生产环境建议改用 BCrypt。
 */
public final class PasswordUtils {

    /** 仅用于兼容历史种子数据和旧版无盐方法，新注册用户不再使用该固定盐。 */
    private static final String LEGACY_SALT = "dm#study#2026";

    private static final SecureRandom SECURE_RANDOM = new SecureRandom();

    private PasswordUtils() {
    }

    /**
     * 生成 16 字节随机盐，并编码为 32 位小写十六进制字符串。
     */
    public static String generateSalt() {
        byte[] saltBytes = new byte[16];
        SECURE_RANDOM.nextBytes(saltBytes);
        return toHex(saltBytes);
    }

    /**
     * 使用指定盐对明文密码做 SHA-256，返回小写十六进制字符串。
     */
    public static String hash(String plainPassword, String salt) {
        if (plainPassword == null || salt == null || salt.isEmpty()) {
            throw new IllegalArgumentException("密码和盐值不能为空");
        }
        try {
            MessageDigest digest = MessageDigest.getInstance("SHA-256");
            byte[] bytes = digest.digest((salt + plainPassword).getBytes(StandardCharsets.UTF_8));
            return toHex(bytes);
        } catch (NoSuchAlgorithmException e) {
            throw new IllegalStateException("SHA-256 算法不可用", e);
        }
    }

    /**
     * 校验明文密码与库中哈希是否一致，盐值取自当前用户记录。
     */
    public static boolean matches(String plainPassword, String storedHash, String salt) {
        if (plainPassword == null || storedHash == null || salt == null || salt.isEmpty()) {
            return false;
        }
        return hash(plainPassword, salt).equals(storedHash);
    }

    /**
     * 兼容旧版固定盐哈希。新代码应使用 {@link #hash(String, String)}。
     */
    @Deprecated
    public static String hash(String plainPassword) {
        return hash(plainPassword, LEGACY_SALT);
    }

    /**
     * 兼容旧版固定盐校验。新代码应使用 {@link #matches(String, String, String)}。
     */
    @Deprecated
    public static boolean matches(String plainPassword, String storedHash) {
        return matches(plainPassword, storedHash, LEGACY_SALT);
    }

    private static String toHex(byte[] bytes) {
        StringBuilder sb = new StringBuilder(bytes.length * 2);
        for (byte b : bytes) {
            sb.append(String.format("%02x", b));
        }
        return sb.toString();
    }
}
