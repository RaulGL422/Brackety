package dev.rgal.brackety.scoreboard;

import dev.rgal.brackety.event.Event;
import dev.rgal.brackety.event.EventCategoryRepository;
import dev.rgal.brackety.event.EventOrganization;
import dev.rgal.brackety.event.EventOrganizationRepository;
import dev.rgal.brackety.grouping.Competitors;
import dev.rgal.brackety.grouping.FightGroup;
import dev.rgal.brackety.grouping.Match;
import dev.rgal.brackety.grouping.MatchRepository;
import dev.rgal.brackety.scoreboard.dto.MatchView.Progress;
import java.time.Duration;
import java.time.Instant;
import java.util.Collections;
import java.util.List;
import java.util.Map;
import java.util.Objects;
import java.util.Set;
import java.util.UUID;
import java.util.stream.Collectors;
import java.util.stream.Stream;
import org.springframework.stereotype.Component;

/**
 * What the scoreboard says around a match (the mobile design approved by Raul, 2026-11-30): which test of the
 * category and which match of the group it is, and for each fighter their club and their rest since their last
 * match.
 */
@Component
class MatchSurroundings {

    /** {@code lastMatchEnd}: when their last other match ended, or null; {@code readyAt}: when their rest ends. */
    record Fighter(String club, Instant lastMatchEnd, Instant readyAt) {}

    record Around(Progress progress, Fighter red, Fighter blue) {

        /** When both fighters have rested, if that is after {@code now}: the same as {@code MatchWriter.restedAt}. */
        Instant readyAt(Instant now) {
            return Stream.of(red.readyAt(), blue.readyAt())
                    .filter(Objects::nonNull)
                    .filter(now::isBefore)
                    .max(Instant::compareTo)
                    .orElse(null);
        }
    }

    private final MatchRepository matches;
    private final EventCategoryRepository categories;
    private final EventOrganizationRepository organizations;

    MatchSurroundings(
            MatchRepository matches, EventCategoryRepository categories, EventOrganizationRepository organizations) {
        this.matches = matches;
        this.categories = categories;
        this.organizations = organizations;
    }

    Around of(Match match, Event event, FightGroup group, Competitors competitors) {
        var others = matches.findByEventId(match.getEventId()).stream()
                .filter(m -> !m.getId().equals(match.getId()))
                .toList();
        var clubs = organizations.findWithOrganizationByEventId(match.getEventId()).stream()
                .collect(Collectors.toMap(
                        EventOrganization::getId, o -> o.getOrganization().getName()));
        var rest = match.isRestWaived()
                ? Duration.ZERO
                : Duration.ofSeconds(event.modality().getMinRestSeconds());
        return new Around(
                progress(match, group, others),
                fighter(competitors, match.getRedId(), others, clubs, rest),
                fighter(competitors, match.getBlueId(), others, clubs, rest));
    }

    // "Prueba 2 de 3" by the category's order; "Combate 4 de 6": those of the group and test already over, plus one.
    private Progress progress(Match match, FightGroup group, List<Match> others) {
        var sameTest = others.stream()
                .filter(m -> m.getGroupId().equals(match.getGroupId()))
                .filter(m -> Objects.equals(m.getModalityId(), match.getModalityId()))
                .toList();
        var before = sameTest.stream()
                .filter(m -> m.getFinishedAt() != null)
                .filter(m -> match.getFinishedAt() == null || m.getFinishedAt().isBefore(match.getFinishedAt()))
                .count();
        Integer test = null;
        Integer tests = null;
        if (match.getModalityId() != null) {
            var order = categories
                    .findById(group.getCategoryId())
                    .map(c -> c.getTestIds())
                    .orElse(List.of());
            test = order.indexOf(match.getModalityId()) + 1;
            tests = order.size();
        }
        return new Progress(test, tests, (int) before + 1, sameTest.size() + 1);
    }

    // Their rest counts every match any of them fought, alone or in a team: as MatchWriter.restedAt.
    private static Fighter fighter(
            Competitors competitors, UUID id, List<Match> others, Map<UUID, String> clubs, Duration rest) {
        var who = competitors.get(id);
        var people = Set.copyOf(who.participantIds());
        var lastEnd = others.stream()
                .filter(m -> m.getFinishedAt() != null)
                .filter(m -> !Collections.disjoint(competitors.participants(m.getRedId(), m.getBlueId()), people))
                .map(Match::getFinishedAt)
                .max(Instant::compareTo)
                .orElse(null);
        var club = who.organizationId() == null ? null : clubs.get(who.organizationId());
        return new Fighter(club, lastEnd, lastEnd == null ? null : lastEnd.plus(rest));
    }
}
