package dev.rgal.brackety.common;

import java.nio.charset.StandardCharsets;
import java.security.GeneralSecurityException;
import java.security.MessageDigest;
import java.util.HexFormat;
import java.util.UUID;
import javax.crypto.Mac;
import javax.crypto.SecretKey;
import javax.crypto.spec.SecretKeySpec;
import org.springframework.stereotype.Component;

/**
 * The key each account's device signs its file of pending actions with (docs/producto/panel-club-rediseno.md, 5).
 * Derived from the server's secret and the account, so nothing is stored and only this server can make or check
 * one. A file edited after export, or written by someone else, does not match.
 */
@Component
public class OfflineOpsKeys {

    private final SecretKey secret;

    OfflineOpsKeys(SecretKey jwtKey) {
        this.secret = jwtKey;
    }

    /** Hex, handed to the account's device with its board. */
    public String keyOf(UUID accountId) {
        return HexFormat.of().formatHex(hmac(secret.getEncoded(), "brackety-offline-ops|" + accountId));
    }

    /** True when {@code signature} (hex) is the HMAC of {@code content} with the account's key. */
    public boolean verify(UUID accountId, String content, String signature) {
        byte[] given;
        try {
            given = HexFormat.of().parseHex(signature);
        } catch (IllegalArgumentException e) {
            return false;
        }
        var expected = hmac(HexFormat.of().parseHex(keyOf(accountId)), content);
        return MessageDigest.isEqual(expected, given);
    }

    private static byte[] hmac(byte[] key, String content) {
        try {
            var mac = Mac.getInstance("HmacSHA256");
            mac.init(new SecretKeySpec(key, "HmacSHA256"));
            return mac.doFinal(content.getBytes(StandardCharsets.UTF_8));
        } catch (GeneralSecurityException e) {
            throw new IllegalStateException(e);
        }
    }
}
