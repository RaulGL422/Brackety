package dev.rgal.brackety.event;

import jakarta.persistence.Embeddable;

/**
 * Where the event is held (docs/producto/asistente-eventos.md); optional. Hibernate loads it as null while all its
 * columns are, so Event.setup() makes an empty one.
 */
@Embeddable
public class EventSetup {

    private String place;

    public String getPlace() {
        return place;
    }

    public void setPlace(String place) {
        this.place = place == null || place.isBlank() ? null : place.strip();
    }
}
