package dev.rgal.brackety.league;

import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.IdClass;
import java.io.Serializable;
import java.time.LocalDate;
import java.util.UUID;

/**
 * A phase of the league still to prepare, with what the club already knows of it (docs/producto/asistente-eventos.md).
 * Preparing it makes its event and drops the plan. Phase 1 is never planned: it is the league's first event.
 */
@Entity
@IdClass(LeaguePhasePlan.Key.class)
public class LeaguePhasePlan {

    record Key(UUID leagueId, int number) implements Serializable {
        Key() {
            this(null, 0);
        }
    }

    @Id
    private UUID leagueId;

    @Id
    private int number;

    private String name;
    private LocalDate eventDate;
    private String place;
    private String discipline;
    private Integer mats;

    protected LeaguePhasePlan() {}

    public LeaguePhasePlan(
            UUID leagueId,
            int number,
            String name,
            LocalDate eventDate,
            String place,
            String discipline,
            Integer mats) {
        this.leagueId = leagueId;
        this.number = number;
        this.name = name;
        this.eventDate = eventDate;
        this.place = place;
        this.discipline = discipline;
        this.mats = mats;
    }

    public int getNumber() {
        return number;
    }

    public String getName() {
        return name;
    }

    public LocalDate getEventDate() {
        return eventDate;
    }

    public String getPlace() {
        return place;
    }

    public String getDiscipline() {
        return discipline;
    }

    public Integer getMats() {
        return mats;
    }
}
