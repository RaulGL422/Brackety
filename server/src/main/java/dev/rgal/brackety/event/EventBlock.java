package dev.rgal.brackety.event;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.util.Map;
import java.util.Set;
import java.util.UUID;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Component;
import org.springframework.web.method.HandlerMethod;
import org.springframework.web.servlet.HandlerInterceptor;
import org.springframework.web.servlet.HandlerMapping;

/**
 * An event the superadmin blocked is only looked at: every write to it is refused here, before its controller, so no
 * endpoint can forget. Whoever has no role in the event goes on to the endpoint's own 404.
 */
@Component
public class EventBlock implements HandlerInterceptor {

    private static final Set<String> READS = Set.of("GET", "HEAD", "OPTIONS");

    private final JdbcClient jdbc;

    EventBlock(JdbcClient jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public boolean preHandle(HttpServletRequest request, HttpServletResponse response, Object handler) {
        if (READS.contains(request.getMethod())
                || !(handler instanceof HandlerMethod method)
                || method.hasMethodAnnotation(AllowedWhenBlocked.class)
                || request.getUserPrincipal() == null
                || !(request.getAttribute(HandlerMapping.URI_TEMPLATE_VARIABLES_ATTRIBUTE)
                        instanceof Map<?, ?> variables)) {
            return true;
        }
        var eventId = uuid(variables.get("eventId"));
        var matchId = uuid(variables.get("matchId"));
        if (eventId != null || matchId != null) {
            requireOpen(eventId, matchId, uuid(request.getUserPrincipal().getName()));
        }
        return true;
    }

    // A deleted one too, by its own code: it may be restored, and the devices keep what waits to be sent.
    private void requireOpen(UUID eventId, UUID matchId, UUID accountId) {
        jdbc
                .sql("""
                        select e.deleted_at is not null from event e
                        where (e.blocked_at is not null or e.deleted_at is not null)
                          and exists (select 1 from event_staff s
                                      where s.event_id = e.id and s.account_id = cast(:account as uuid))
                          and (e.id = cast(:event as uuid)
                               or e.id = (select event_id from fight_match where id = cast(:match as uuid)))""")
                .param("account", accountId)
                .param("event", eventId)
                .param("match", matchId)
                .query(Boolean.class)
                .stream()
                .findFirst()
                .ifPresent(deleted -> {
                    throw deleted ? EventException.conflict("EVENT_DELETED", "The event is deleted.") : blocked();
                });
    }

    /** For the writes whose path does not name the event. */
    public void requireNotBlocked(Event event) {
        if (event.isBlocked()) {
            throw blocked();
        }
    }

    private static EventException blocked() {
        return EventException.conflict("EVENT_BLOCKED", "The event is blocked: it can only be looked at.");
    }

    private static UUID uuid(Object value) {
        try {
            return value == null ? null : UUID.fromString(value.toString());
        } catch (IllegalArgumentException e) {
            return null; // The endpoint answers its own 400.
        }
    }
}
