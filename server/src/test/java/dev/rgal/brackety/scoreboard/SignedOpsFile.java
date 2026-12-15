package dev.rgal.brackety.scoreboard;

import dev.rgal.brackety.common.OfflineOpsKeys;
import java.nio.charset.StandardCharsets;
import java.security.GeneralSecurityException;
import java.util.HexFormat;
import java.util.UUID;
import javax.crypto.Mac;
import javax.crypto.spec.SecretKeySpec;

/** The file of pending actions a device exports (version 4), signed as the app signs it. */
final class SignedOpsFile {

    static final String COLUMNS = "opId;matchId;type;side;reason;at;knownEvents;actor;deltaMs;points\r\n";

    private SignedOpsFile() {}

    static String of(OfflineOpsKeys keys, UUID account, String rows) {
        var body = COLUMNS + rows;
        var signature = HexFormat.of().formatHex(hmac(HexFormat.of().parseHex(keys.keyOf(account)), body));
        return "﻿brackety-offline-ops;4;%s;%s\r\n%s".formatted(account, signature, body);
    }

    private static byte[] hmac(byte[] key, String text) {
        try {
            var mac = Mac.getInstance("HmacSHA256");
            mac.init(new SecretKeySpec(key, "HmacSHA256"));
            return mac.doFinal(text.getBytes(StandardCharsets.UTF_8));
        } catch (GeneralSecurityException e) {
            throw new IllegalStateException(e);
        }
    }
}
