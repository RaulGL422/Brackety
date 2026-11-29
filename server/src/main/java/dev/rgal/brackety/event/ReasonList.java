package dev.rgal.brackety.event;

import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;

/** A list of reasons as the club types it, cleaned: trimmed, without blanks nor repeats (case aside), in order. */
final class ReasonList {

    private ReasonList() {}

    static List<String> clean(List<String> reasons) {
        var unique = new LinkedHashMap<String, String>();
        reasons.stream()
                .map(String::strip)
                .filter(r -> !r.isEmpty())
                .forEach(r -> unique.putIfAbsent(r.toLowerCase(Locale.ROOT), r));
        return new ArrayList<>(unique.values());
    }
}
