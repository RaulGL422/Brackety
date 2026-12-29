package dev.rgal.brackety.admin;

import dev.rgal.brackety.admin.dto.AdminEventDtos.Cleared;
import dev.rgal.brackety.admin.dto.AdminEventDtos.EventChange;
import dev.rgal.brackety.admin.dto.AdminEventDtos.EventDetail;
import dev.rgal.brackety.admin.dto.AdminEventDtos.EventPage;
import dev.rgal.brackety.admin.dto.AdminEventDtos.ReasonRequest;
import dev.rgal.brackety.admin.dto.AdminMetrics;
import dev.rgal.brackety.auth.dto.DeletionResponse;
import dev.rgal.brackety.live.LiveHub;
import dev.rgal.brackety.live.LiveTopics;
import jakarta.validation.Valid;
import java.util.UUID;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

// Under /api/v1/admin: Cloudflare Access and the superadmin token, as the rest of the superadmin API.
@RestController
@RequestMapping("/api/v1/admin")
class AdminEventController {

    private final AdminEventService events;
    private final AdminMetricsService metrics;
    private final AdminEventLifecycle lifecycle;
    private final LiveHub hub;

    AdminEventController(
            AdminEventService events, AdminMetricsService metrics, AdminEventLifecycle lifecycle, LiveHub hub) {
        this.hub = hub;
        this.lifecycle = lifecycle;
        this.events = events;
        this.metrics = metrics;
    }

    @GetMapping("/metrics")
    AdminMetrics metrics() {
        return metrics.read();
    }

    @GetMapping("/events")
    EventPage list(@RequestParam(defaultValue = "0") int page, @RequestParam(defaultValue = "20") int size) {
        return events.list(page, size);
    }

    @GetMapping("/events/{eventId}")
    EventDetail detail(@PathVariable UUID eventId) {
        return events.detail(eventId);
    }

    @PutMapping("/events/{eventId}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    void change(@PathVariable UUID eventId, @Valid @RequestBody EventChange change) {
        lifecycle.change(eventId, change);
    }

    @PostMapping("/events/{eventId}/block")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    void block(@PathVariable UUID eventId, @Valid @RequestBody ReasonRequest request) {
        var paused = lifecycle.block(eventId, request.reason());
        // The path only names the event: the open scoreboards would go on counting down.
        hub.publish(paused.stream().map(LiveTopics::match).toList());
    }

    @PostMapping("/events/{eventId}/unblock")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    void unblock(@PathVariable UUID eventId, @Valid @RequestBody ReasonRequest request) {
        lifecycle.unblock(eventId, request.reason());
    }

    @PostMapping("/events/{eventId}/delete")
    DeletionResponse delete(@PathVariable UUID eventId, @Valid @RequestBody ReasonRequest request) {
        return new DeletionResponse(lifecycle.delete(eventId, request.reason()));
    }

    @PostMapping("/events/{eventId}/restore")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    void restore(@PathVariable UUID eventId, @Valid @RequestBody ReasonRequest request) {
        lifecycle.restore(eventId, request.reason());
    }

    @PostMapping("/matches/{matchId}/reset")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    void resetMatch(@PathVariable UUID matchId, @Valid @RequestBody ReasonRequest request) {
        events.resetMatch(matchId, request.reason());
    }

    @PostMapping("/groups/{groupId}/dissolve")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    void dissolveGroup(@PathVariable UUID groupId, @Valid @RequestBody ReasonRequest request) {
        events.dissolveGroup(groupId, request.reason());
    }

    @PostMapping("/events/{eventId}/clear-competition")
    Cleared clearCompetition(@PathVariable UUID eventId, @Valid @RequestBody ReasonRequest request) {
        return events.clearCompetition(eventId, request.reason());
    }

    @PostMapping("/events/{eventId}/finish")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    void forceFinish(@PathVariable UUID eventId, @Valid @RequestBody ReasonRequest request) {
        events.forceFinish(eventId, request.reason());
    }
}
