package dev.rgal.brackety.event;

import dev.rgal.brackety.participant.Participant;
import jakarta.persistence.CollectionTable;
import jakarta.persistence.Column;
import jakarta.persistence.ElementCollection;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.OrderColumn;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import org.hibernate.annotations.BatchSize;
import org.hibernate.annotations.JdbcTypeCode;
import org.hibernate.type.SqlTypes;

/**
 * {@code teamSize} is null in an individual category. A group has {@code minGroupSize} to {@code maxGroupSize}
 * participants or teams; with {@code returnLeg} everyone fights everyone twice.
 */
@Entity
public class EventCategory {

    public enum Format {
        INDIVIDUAL,
        TEAM
    }

    /**
     * How its matches go to the mats, when the event lets each category choose (EventOptions.sharedMats): OWN, each
     * group on a mat of its own; SHARED, its matches wait for the first free mat.
     */
    public enum MatMode {
        OWN,
        SHARED
    }

    /** A category's groups before sizes could be chosen: of 4, one leg (old event packages). */
    public static final int GROUP_SIZE = 4;

    /** A category the club makes now: groups of 3 to 5, always, in case some are left over (Raul, 2026-11-30). */
    public static final int NEW_MIN_GROUP_SIZE = 3;

    public static final int NEW_MAX_GROUP_SIZE = 5;

    /** The oldest age a category takes (CategoryRequest). */
    public static final int MAX_AGE = 120;

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    private UUID eventId;
    private String name;
    private int minAge;
    private int maxAge;

    @Enumerated(EnumType.STRING)
    private Format format;

    private Integer teamSize;
    private int minGroupSize = GROUP_SIZE;
    private int maxGroupSize = GROUP_SIZE;
    private boolean returnLeg;

    /** The one a new event is born with (docs/producto/montar-evento.md); renamed or re-aged, it is the club's. */
    private boolean allAges;

    /** Its own match length; null follows its modality. */
    private Integer matchSeconds;

    /** Its tests in order (event modalities after the first); empty: one round on the event's own rules. */
    @ElementCollection
    @BatchSize(size = 50)
    @CollectionTable(name = "event_category_modality", joinColumns = @JoinColumn(name = "category_id"))
    @OrderColumn(name = "position")
    @Column(name = "modality_id")
    private List<UUID> testIds = new ArrayList<>();

    @Enumerated(EnumType.STRING)
    private MatMode matMode = MatMode.OWN;

    /** Its own medals and ties; null follows the event's. */
    @JdbcTypeCode(SqlTypes.JSON)
    private PodiumRules podium;

    /** Its sex, weight or height classes inside its ages, outer first; empty: everyone of those ages. */
    @JdbcTypeCode(SqlTypes.JSON)
    private List<CategoryDivision> divisions = new ArrayList<>();

    protected EventCategory() {}

    public EventCategory(UUID eventId, String name, int minAge, int maxAge) {
        this(eventId, name, minAge, maxAge, null);
    }

    /** A team category when {@code teamSize} is not null. */
    public EventCategory(UUID eventId, String name, int minAge, int maxAge, Integer teamSize) {
        this.eventId = eventId;
        update(name, minAge, maxAge, teamSize);
    }

    /** Everyone together, until the club makes its own categories. */
    public static EventCategory forAllAges(UUID eventId, String name) {
        var category = new EventCategory(eventId, name, 0, MAX_AGE);
        category.setGroups(NEW_MIN_GROUP_SIZE, NEW_MAX_GROUP_SIZE, false);
        category.allAges = true;
        return category;
    }

    public void update(String name, int minAge, int maxAge, Integer teamSize) {
        if (!name.equals(this.name) || minAge != this.minAge || maxAge != this.maxAge || teamSize != null) {
            allAges = false;
        }
        this.name = name;
        this.minAge = minAge;
        this.maxAge = maxAge;
        this.format = teamSize == null ? Format.INDIVIDUAL : Format.TEAM;
        this.teamSize = teamSize;
    }

    public void setGroups(int minSize, int maxSize, boolean returnLeg) {
        this.minGroupSize = minSize;
        this.maxGroupSize = maxSize;
        this.returnLeg = returnLeg;
    }

    /** The same category in another phase of the league; tests are the event's own, so they stay behind. */
    public EventCategory copyFor(UUID otherEventId) {
        var copy = new EventCategory(otherEventId, name, minAge, maxAge, teamSize);
        copy.matchSeconds = matchSeconds;
        copy.setGroups(minGroupSize, maxGroupSize, returnLeg);
        copy.matMode = matMode;
        copy.podium = podium;
        copy.divisions = new ArrayList<>(divisions);
        return copy;
    }

    public void setMatchSeconds(Integer matchSeconds) {
        this.matchSeconds = matchSeconds;
    }

    public MatMode getMatMode() {
        return matMode;
    }

    public void setMatMode(MatMode matMode) {
        this.matMode = matMode;
    }

    /** Null: the event's. */
    public PodiumRules getPodium() {
        return podium;
    }

    public void setPodium(PodiumRules podium) {
        this.podium = podium;
    }

    public Integer getMatchSeconds() {
        return matchSeconds;
    }

    public List<UUID> getTestIds() {
        return List.copyOf(testIds);
    }

    public void setTestIds(List<UUID> testIds) {
        this.testIds.clear();
        this.testIds.addAll(testIds);
    }

    public UUID getId() {
        return id;
    }

    public boolean isAllAges() {
        return allAges;
    }

    public UUID getEventId() {
        return eventId;
    }

    public String getName() {
        return name;
    }

    public int getMinAge() {
        return minAge;
    }

    public int getMaxAge() {
        return maxAge;
    }

    public Format getFormat() {
        return format;
    }

    public boolean isTeam() {
        return format == Format.TEAM;
    }

    public Integer getTeamSize() {
        return teamSize;
    }

    public int getMinGroupSize() {
        return minGroupSize;
    }

    public int getMaxGroupSize() {
        return maxGroupSize;
    }

    public boolean isReturnLeg() {
        return returnLeg;
    }

    public List<CategoryDivision> getDivisions() {
        return List.copyOf(divisions);
    }

    public void setDivisions(List<CategoryDivision> divisions) {
        this.divisions = new ArrayList<>(divisions);
    }

    /** Fits every level; with none, everyone of its ages does. */
    public boolean fits(Participant participant) {
        return divisions.stream()
                .allMatch(d -> d.fits(participant.getHeightCm(), participant.getWeightKg(), participant.getSex()));
    }

    /** The first level that cannot say yet whether the participant fits, for «falta el peso». */
    public Optional<CategoryDivision.Measure> missing(Participant participant) {
        return divisions.stream()
                .filter(d -> !d.known(participant.getHeightCm(), participant.getWeightKg(), participant.getSex()))
                .map(CategoryDivision::measure)
                .findFirst();
    }

    public boolean contains(int age) {
        return age >= minAge && age <= maxAge;
    }
}
