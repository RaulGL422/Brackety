package dev.rgal.brackety.event;

import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.UUID;

/** A list of reasons as the club types it, cleaned: trimmed, without blanks nor repeats (case aside), in order. */
public final class ReasonList {

    private ReasonList() {}

    /**
     * The warning reasons a referee picks from in a match of {@code modalityId}: its test's own, followed by the
     * event's when it says so; else the event's.
     */
    public static List<String> forMatch(Event event, UUID modalityId) {
        var own = event.tests().stream()
                .filter(t -> t.getId().equals(modalityId) && t.getOwnWarningReasons() != null)
                .findFirst();
        if (own.isEmpty()) {
            return event.warningReasons();
        }
        var reasons = new ArrayList<>(own.get().getOwnWarningReasons());
        if (own.get().isIncludeGeneralReasons()) {
            reasons.addAll(event.warningReasons());
        }
        return clean(reasons);
    }

    static List<String> clean(List<String> reasons) {
        var unique = new LinkedHashMap<String, String>();
        reasons.stream()
                .map(String::strip)
                .filter(r -> !r.isEmpty())
                .forEach(r -> unique.putIfAbsent(r.toLowerCase(Locale.ROOT), r));
        return new ArrayList<>(unique.values());
    }
}
