package dev.rgal.brackety.participant;

import dev.rgal.brackety.event.CategoryDivision;
import dev.rgal.brackety.event.Event;
import dev.rgal.brackety.event.EventCategory;
import dev.rgal.brackety.event.Sex;
import jakarta.persistence.CascadeType;
import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import java.math.BigDecimal;
import java.time.Instant;
import java.time.LocalDate;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

/** A person's entry in one event: what belongs to the entry; who they are lives in {@link Person}. */
@Entity
public class Participant {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    private UUID eventId;

    @ManyToOne(fetch = FetchType.EAGER, optional = false, cascade = CascadeType.PERSIST)
    @JoinColumn(name = "person_id")
    private Person person;

    /** Measured for this event; the person keeps the latest. */
    private Integer heightCm;

    private BigDecimal weightKg;

    private boolean guardianConsent;
    private boolean paid;
    private UUID paidChangedBy;
    private Instant paidChangedAt;
    private UUID categoryId;
    private UUID organizationId;
    private Instant createdAt;

    protected Participant() {}

    /** A new person. */
    public Participant(UUID eventId, Instant now) {
        this(eventId, new Person(UUID.randomUUID(), now), now);
    }

    /** {@code person}: the same person in another phase of the league, or a new one. */
    public Participant(UUID eventId, Person person, Instant now) {
        this.eventId = eventId;
        this.person = person;
        this.createdAt = now;
    }

    public UUID getId() {
        return id;
    }

    public UUID getEventId() {
        return eventId;
    }

    public Person getPerson() {
        return person;
    }

    /** The same person in every phase of a league: their points add up. */
    public UUID getPersonId() {
        return person.getId();
    }

    public UUID getOrganizationId() {
        return organizationId;
    }

    public void setOrganizationId(UUID organizationId) {
        this.organizationId = organizationId;
    }

    public String getFirstName() {
        return person.getFirstName();
    }

    public String getLastName() {
        return person.getLastName();
    }

    public LocalDate getBirthDate() {
        return person.getBirthDate();
    }

    public Sex getSex() {
        return person.getSex();
    }

    /** Measured for this event, or null. */
    public Integer getHeightCm() {
        return heightCm;
    }

    /** Measured for this event, or null. */
    public BigDecimal getWeightKg() {
        return weightKg;
    }

    /** Null keeps the sex they have: someone from F1 may still have none. */
    public void setSex(Sex sex) {
        if (sex != null) {
            person.setSex(sex);
        }
    }

    /** This event's height and weight; the person keeps them as their latest. */
    public void measure(Integer heightCm, BigDecimal weightKg) {
        this.heightCm = heightCm;
        this.weightKg = weightKg;
        person.measured(heightCm, weightKg);
    }

    public boolean hasGuardianConsent() {
        return guardianConsent;
    }

    public void setGuardianConsent(boolean guardianConsent) {
        this.guardianConsent = guardianConsent;
    }

    public boolean isPaid() {
        return paid;
    }

    public UUID getPaidChangedBy() {
        return paidChangedBy;
    }

    public Instant getPaidChangedAt() {
        return paidChangedAt;
    }

    /** Marked by {@code accountId}; the app never takes a payment. */
    public void markPaid(boolean paid, UUID accountId, Instant now) {
        this.paid = paid;
        this.paidChangedBy = accountId;
        this.paidChangedAt = now;
    }

    /** The category chosen for them, or null to follow their age. */
    public UUID getCategoryId() {
        return categoryId;
    }

    /**
     * The one place that says which category a participant competes in: the chosen one, or the one their age on the
     * event day falls in and, among those of the same ages, the one whose sex, weight or height classes they fit.
     * Without a measure a class asks for, none: see {@link #missingMeasure}.
     */
    public Optional<EventCategory> categoryIn(Event event, List<EventCategory> categories) {
        if (categoryId != null) {
            return categories.stream().filter(c -> c.getId().equals(categoryId)).findFirst();
        }
        return byAge(event, categories).stream()
                .filter(c -> c.fits(heightCm, weightKg, getSex()))
                .findFirst();
    }

    /** What is still to write down for them to fit a class of their ages; empty when they compete or no class asks. */
    public Optional<CategoryDivision.Measure> missingMeasure(Event event, List<EventCategory> categories) {
        if (categoryIn(event, categories).isPresent()) {
            return Optional.empty();
        }
        return byAge(event, categories).stream()
                .flatMap(c -> c.missing(heightCm, weightKg, getSex()).stream())
                .findFirst();
    }

    private List<EventCategory> byAge(Event event, List<EventCategory> categories) {
        var age = event.ageOf(getBirthDate());
        return categories.stream().filter(c -> c.contains(age)).toList();
    }

    public void update(
            String firstName, String lastName, LocalDate birthDate, Integer heightCm, boolean guardianConsent) {
        update(firstName, lastName, birthDate, heightCm, guardianConsent, null);
    }

    /**
     * The name and birth date change for the person, so in every phase they are in; {@code heightCm} is this event's
     * (see {@link #measure}, which also takes the weight).
     */
    public void update(
            String firstName,
            String lastName,
            LocalDate birthDate,
            Integer heightCm,
            boolean guardianConsent,
            UUID categoryId) {
        person.update(firstName, lastName, birthDate);
        measure(heightCm, weightKg);
        this.guardianConsent = guardianConsent;
        this.categoryId = categoryId;
    }
}
