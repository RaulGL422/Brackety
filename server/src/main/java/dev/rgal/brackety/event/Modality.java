package dev.rgal.brackety.event;

import dev.rgal.brackety.event.EventCategory.Format;
import jakarta.persistence.CollectionTable;
import jakarta.persistence.ElementCollection;
import jakarta.persistence.Embeddable;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.MapKeyColumn;
import jakarta.persistence.MapKeyEnumerated;
import java.time.Duration;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Objects;
import java.util.Optional;
import java.util.UUID;
import java.util.stream.Collectors;
import org.hibernate.annotations.BatchSize;
import org.hibernate.annotations.JdbcTypeCode;
import org.hibernate.type.SqlTypes;

/**
 * What an event is fought in, with its rules (docs/producto/modelo-datos.md): the rest and the changeover between
 * matches, the length and points limit of a match per format, and how its sport scores. The only place match rules
 * live; a category may have its own length.
 */
@Entity
public class Modality {

    /** {@code pointsLimit}: 0 = no limit. */
    @Embeddable
    public record FormatRules(int matchSeconds, int pointsLimit) {}

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    private int position;
    private String name;
    private int minRestSeconds;
    private int changeoverSeconds;

    @ElementCollection(fetch = FetchType.EAGER)
    @CollectionTable(name = "modality_rules", joinColumns = @JoinColumn(name = "modality_id"))
    @MapKeyEnumerated(EnumType.STRING)
    @MapKeyColumn(name = "format")
    @BatchSize(size = 50)
    private Map<Format, FormatRules> rules = new HashMap<>();

    @JdbcTypeCode(SqlTypes.JSON)
    private ScoringRules scoring;

    /** A test's own warning reasons; null follows the event's list. */
    @JdbcTypeCode(SqlTypes.JSON)
    private List<String> warningReasons;

    /**
     * A category's own version of a test (docs/producto/asistente-eventos.md): the test it varies and the category
     * that plays it so. Same name, rest and reasons as its test; its own length, limit and actions.
     */
    private UUID variantOf;

    /** The sport this test is played in when the event has several; null: the event's. */
    private String sportCode;

    /** How a tie in a group of this test is broken; null follows the event's. */
    @JdbcTypeCode(SqlTypes.JSON)
    private PodiumRules tieRules;

    private UUID categoryId;

    protected Modality() {}

    Modality(
            int position,
            FormatRules individual,
            FormatRules team,
            int minRestSeconds,
            int changeoverSeconds,
            ScoringRules scoring) {
        this.position = position;
        this.minRestSeconds = minRestSeconds;
        this.changeoverSeconds = changeoverSeconds;
        this.scoring = scoring;
        rules.put(Format.INDIVIDUAL, individual);
        rules.put(Format.TEAM, team);
    }

    public static Modality of(
            int matchSeconds,
            int pointsLimit,
            int teamMatchSeconds,
            int teamPointsLimit,
            int minRestSeconds,
            int changeoverSeconds,
            ScoringRules scoring) {
        return new Modality(
                1,
                new FormatRules(matchSeconds, pointsLimit),
                new FormatRules(teamMatchSeconds, teamPointsLimit),
                minRestSeconds,
                changeoverSeconds,
                scoring);
    }

    /**
     * Adds a test to {@code event}, after the others (Trofeo de Navidad): its name, length, limit, scoring and rest
     * (null: the event's); the changeover and the team rules are the event's.
     */
    public static Modality addTest(
            Event event, String name, FormatRules individual, ScoringRules scoring, Integer minRestSeconds) {
        var own = event.modality();
        var test = new Modality(
                event.modalities().stream()
                                .mapToInt(Modality::getPosition)
                                .max()
                                .orElse(0)
                        + 1,
                individual,
                own.team(),
                Objects.requireNonNullElse(minRestSeconds, own.getMinRestSeconds()),
                own.getChangeoverSeconds(),
                scoring);
        test.name = name;
        event.modalities().add(test);
        return test;
    }

    /** The least rest before a match of {@code modalityId}: its test's own (each test has its own), else the event's. */
    public static Duration minRest(Event event, UUID modalityId) {
        var rules = event.modalities().stream()
                .filter(m -> m.getId().equals(modalityId))
                .findFirst()
                .orElse(event.modality());
        return Duration.ofSeconds(rules.minRestSeconds);
    }

    /** {@code minRestSeconds} null keeps the rest it had. */
    void updateTest(String name, FormatRules individual, ScoringRules scoring, Integer minRestSeconds) {
        this.name = name;
        this.minRestSeconds = Objects.requireNonNullElse(minRestSeconds, this.minRestSeconds);
        rules.put(Format.INDIVIDUAL, individual);
        this.scoring = scoring;
    }

    public PodiumRules getTieRules() {
        return tieRules;
    }

    public void setTieRules(PodiumRules tieRules) {
        this.tieRules = tieRules;
    }

    public String getSportCode() {
        return sportCode;
    }

    public void setSportCode(String sportCode) {
        this.sportCode = sportCode;
    }

    public List<String> getOwnWarningReasons() {
        return warningReasons == null ? null : List.copyOf(warningReasons);
    }

    /** Null: the event's list again. */
    public void setWarningReasons(List<String> reasons) {
        warningReasons = reasons == null ? null : ReasonList.clean(reasons);
    }

    /** The reasons a referee picks from in a match of {@code modalityId}: its test's own, else the event's. */
    public static List<String> warningReasons(Event event, UUID modalityId) {
        return event.modalities().stream()
                .skip(1)
                .filter(m -> m.getId().equals(modalityId) && m.warningReasons != null)
                .findFirst()
                .map(Modality::getOwnWarningReasons)
                .orElseGet(event::warningReasons);
    }

    /** {@code base}'s version for one category, after the event's other modalities. */
    public static Modality addVariant(
            Event event, Modality base, UUID categoryId, FormatRules rules, ScoringRules scoring) {
        var variant = addTest(event, base.name, rules, scoring, base.minRestSeconds);
        variant.variantOf = base.id;
        variant.categoryId = categoryId;
        variant.follow(base);
        return variant;
    }

    /** A variant keeps its test's name, rest and reasons; its rules are its own, the same for individuals and teams. */
    void updateVariant(Modality base, FormatRules rules, ScoringRules scoring) {
        this.scoring = scoring;
        rules(rules);
        follow(base);
    }

    private void follow(Modality base) {
        name = base.name;
        minRestSeconds = base.minRestSeconds;
        warningReasons = base.warningReasons;
        sportCode = base.sportCode;
        tieRules = base.tieRules;
    }

    /** One length and limit for the test, whatever the format: a category that differs has its variant. */
    void rules(FormatRules rules) {
        this.rules.put(Format.INDIVIDUAL, rules);
        this.rules.put(Format.TEAM, rules);
    }

    public boolean isVariant() {
        return variantOf != null;
    }

    public UUID getVariantOf() {
        return variantOf;
    }

    public UUID getCategoryId() {
        return categoryId;
    }

    /** Any modality of the event by id, variants included. */
    public static Optional<Modality> find(Event event, UUID modalityId) {
        return event.modalities().stream()
                .filter(m -> m.getId().equals(modalityId))
                .findFirst();
    }

    /** Each test's name by id, variants included (they carry their test's name). */
    public static Map<UUID, String> names(Event event) {
        return event.modalities().stream().skip(1).collect(Collectors.toMap(Modality::getId, Modality::getName));
    }

    /** The same rules, for the next phase of a league. */
    Modality copy() {
        return new Modality(position, individual(), team(), minRestSeconds, changeoverSeconds, scoring);
    }

    public UUID getId() {
        return id;
    }

    public int getPosition() {
        return position;
    }

    public String getName() {
        return name;
    }

    public int getMinRestSeconds() {
        return minRestSeconds;
    }

    public int getChangeoverSeconds() {
        return changeoverSeconds;
    }

    public FormatRules rules(boolean teams) {
        return teams ? team() : individual();
    }

    public int matchSeconds(boolean teams) {
        return rules(teams).matchSeconds();
    }

    /** 0 = no limit. */
    public int pointsLimit(boolean teams) {
        return rules(teams).pointsLimit();
    }

    public ScoringRules scoring() {
        return scoring;
    }

    public FormatRules individual() {
        return rules.get(Format.INDIVIDUAL);
    }

    public FormatRules team() {
        return rules.get(Format.TEAM);
    }

    void update(FormatRules individual, FormatRules team, int minRestSeconds, int superiorityGap) {
        rules.put(Format.INDIVIDUAL, individual);
        rules.put(Format.TEAM, team);
        this.minRestSeconds = minRestSeconds;
        scoring = scoring.withSuperiorityGap(superiorityGap);
    }
}
