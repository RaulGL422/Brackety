package dev.rgal.brackety.event;

import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import java.util.UUID;

/** An event's advanced options once set; see {@link EventOptionsService}. */
@Entity
@Table(name = "event_options")
class EventOptionsRow {

    @Id
    private UUID eventId;

    private boolean multipleTests;
    private boolean teamCategories;

    protected EventOptionsRow() {}

    EventOptionsRow(UUID eventId) {
        this.eventId = eventId;
    }

    EventOptions options() {
        return new EventOptions(multipleTests, teamCategories);
    }

    void set(EventOptions options) {
        multipleTests = options.multipleTests();
        teamCategories = options.teamCategories();
    }
}
