package dev.rgal.brackety.event.dto;

import dev.rgal.brackety.event.EventKind;
import dev.rgal.brackety.event.EventPermission;
import dev.rgal.brackety.event.EventRole;
import dev.rgal.brackety.event.MeasureRequirement;
import dev.rgal.brackety.event.PhaseState;
import java.time.LocalDate;
import java.util.Set;
import java.util.UUID;

/**
 * An event where the caller has a role; {@code permissions}: what they may do there (F1-7 C). {@code matId} is set for a mat manager with a mat.
 * {@code leagueId}, {@code leagueName} and {@code phaseNumber}: the league the event is a phase of; {@code kind}: a
 * competition is a single event, a league of one phase only on the inside.
 * {@code weightRequirement} and {@code heightRequirement}: whether the event asks for them (its own or its sport's).
 * {@code phaseState}: whether the club has started or finished this phase, so the app can sort the events.
 * {@code wildcards}: whether a group may be filled in with wildcards, so the helper only sees the option then.
 */
public record MyEventResponse(
        UUID id,
        String name,
        LocalDate date,
        Set<EventRole> roles,
        Set<EventPermission> permissions,
        UUID matId,
        Integer matNumber,
        UUID leagueId,
        String leagueName,
        EventKind kind,
        int phaseNumber,
        MeasureRequirement weightRequirement,
        MeasureRequirement heightRequirement,
        PhaseState phaseState,
        boolean wildcards) {}
