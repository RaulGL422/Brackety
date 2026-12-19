package dev.rgal.brackety.ranking;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.time.Instant;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Component;

/** The warnings and notes of a group's competitors away from any match, those not removed. */
@Component
class GroupRemarks {

    enum Kind {
        WARNING,
        NOTE
    }

    record Stored(UUID id, UUID groupId, UUID competitorId, Kind kind, String text, UUID createdBy, Instant createdAt) {

        boolean warning() {
            return kind == Kind.WARNING;
        }
    }

    private static final String COLUMNS =
            "select r.id, r.group_id, r.competitor_id, r.kind, r.text, r.created_by, r.created_at from group_remark r";

    private final JdbcClient jdbc;

    GroupRemarks(JdbcClient jdbc) {
        this.jdbc = jdbc;
    }

    List<Stored> ofGroup(UUID groupId) {
        return jdbc.sql(COLUMNS + " where r.group_id = ? and r.removed_at is null order by r.created_at desc")
                .param(groupId)
                .query(GroupRemarks::stored)
                .list();
    }

    List<Stored> ofEvent(UUID eventId) {
        return jdbc.sql(COLUMNS + " join fight_group g on g.id = r.group_id"
                        + " where g.event_id = ? and r.removed_at is null order by r.created_at")
                .param(eventId)
                .query(GroupRemarks::stored)
                .list();
    }

    Optional<Stored> find(UUID id) {
        return jdbc.sql(COLUMNS + " where r.id = ? and r.removed_at is null")
                .param(id)
                .query(GroupRemarks::stored)
                .optional();
    }

    /** Once: a retry of the same id (sent again after a lost answer) changes nothing. */
    void add(Stored r) {
        jdbc.sql("insert into group_remark (id, group_id, competitor_id, kind, text, created_by, created_at)"
                        + " values (?, ?, ?, ?, ?, ?, ?) on conflict (id) do nothing")
                .params(
                        r.id(),
                        r.groupId(),
                        r.competitorId(),
                        r.kind().name(),
                        r.text(),
                        r.createdBy(),
                        Timestamp.from(r.createdAt()))
                .update();
    }

    void remove(UUID id, UUID by, Instant at) {
        jdbc.sql("update group_remark set removed_by = ?, removed_at = ? where id = ? and removed_at is null")
                .params(by, Timestamp.from(at), id)
                .update();
    }

    private static Stored stored(ResultSet rs, int row) throws SQLException {
        return new Stored(
                rs.getObject("id", UUID.class),
                rs.getObject("group_id", UUID.class),
                rs.getObject("competitor_id", UUID.class),
                Kind.valueOf(rs.getString("kind")),
                rs.getString("text"),
                rs.getObject("created_by", UUID.class),
                rs.getTimestamp("created_at").toInstant());
    }
}
