package dev.rgal.brackety.scoreboard;

import dev.rgal.brackety.event.Event;
import dev.rgal.brackety.event.EventCategory;
import dev.rgal.brackety.event.EventCategoryRepository;
import dev.rgal.brackety.event.Modality;
import dev.rgal.brackety.grouping.FightGroup;
import dev.rgal.brackety.grouping.FightGroupRepository;
import dev.rgal.brackety.grouping.Match;
import java.time.Duration;
import org.springframework.stereotype.Service;

/**
 * The one owner of the rules a match is fought by (docs/producto/modelo-datos.md). A match of a test (Trofeo de
 * Navidad) follows its test whole; any other, its category's length if it has one, else the event's per format, and
 * the event's points limit and scoring. Once started, the ones it started by ({@link Match#getRules}).
 */
@Service
class MatchRulesService {

    private final FightGroupRepository groups;
    private final EventCategoryRepository categories;

    MatchRulesService(FightGroupRepository groups, EventCategoryRepository categories) {
        this.groups = groups;
        this.categories = categories;
    }

    MatchRules of(Event event, Match match) {
        var started = match.getRules();
        if (started != null) {
            var test = match.getModalityId() == null
                    ? null
                    : modalityOf(event, match).getName();
            return new MatchRules(
                    Duration.ofSeconds(started.matchSeconds()), started.pointsLimit(), started.scoring(), test);
        }
        var teams = match.isTeamMatch();
        if (match.getModalityId() != null) {
            var test = modalityOf(event, match);
            return new MatchRules(
                    Duration.ofSeconds(test.matchSeconds(teams)),
                    test.pointsLimit(teams),
                    test.scoring(),
                    test.getName());
        }
        var modality = event.modality();
        var categoryLength = groups.findById(match.getGroupId())
                .map(FightGroup::getCategoryId)
                .flatMap(categories::findById)
                .map(EventCategory::getMatchSeconds);
        var seconds = categoryLength.orElse(modality.matchSeconds(teams));
        return new MatchRules(Duration.ofSeconds(seconds), modality.pointsLimit(teams), modality.scoring());
    }

    /** The match's test, or the event's own rules when it has none. */
    static Modality modalityOf(Event event, Match match) {
        return Modality.find(event, match.getModalityId()).orElse(event.modality());
    }
}
