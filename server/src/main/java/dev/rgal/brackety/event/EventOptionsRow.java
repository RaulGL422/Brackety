package dev.rgal.brackety.event;

import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import java.util.UUID;
import org.hibernate.annotations.JdbcTypeCode;
import org.hibernate.type.SqlTypes;

/** An event's advanced options once set; see {@link EventOptionsService}. */
@Entity
@Table(name = "event_options")
class EventOptionsRow {

    @Id
    private UUID eventId;

    private boolean multipleTests;
    private boolean teamCategories;
    private boolean wildcards;
    private boolean sharedMats;
    private boolean severalSports;

    /** Null: the default. */
    @JdbcTypeCode(SqlTypes.JSON)
    private PodiumRules podium;

    protected EventOptionsRow() {}

    EventOptionsRow(UUID eventId) {
        this.eventId = eventId;
    }

    UUID eventId() {
        return eventId;
    }

    EventOptions options() {
        return new EventOptions(multipleTests, teamCategories, wildcards, sharedMats, podium, severalSports);
    }

    void set(EventOptions options) {
        multipleTests = options.multipleTests();
        teamCategories = options.teamCategories();
        wildcards = options.wildcards();
        sharedMats = options.sharedMats();
        severalSports = options.severalSports();
        podium = options.podium().equals(PodiumRules.DEFAULT) ? null : options.podium();
    }
}
