package dev.rgal.brackety.ranking;

import static dev.rgal.brackety.ranking.ExportField.number;
import static dev.rgal.brackety.ranking.ExportField.text;

import dev.rgal.brackety.grouping.Competitor;
import dev.rgal.brackety.grouping.FightGroup;
import dev.rgal.brackety.grouping.GroupMember;
import dev.rgal.brackety.ranking.ExportField.Kind;
import java.util.Comparator;
import java.util.List;
import org.springframework.stereotype.Component;

/** Grupos: one row per group member, in the order of the group, with their warnings away from any match. */
@Component
class GroupsSheet implements Sheet<GroupsSheet.Row> {

    record Row(
            FightGroup group,
            String category,
            Integer mat,
            String createdBy,
            GroupMember member,
            Competitor competitor,
            String club,
            List<String> offMatch) {}

    private static final List<ExportField<Row>> FIELDS = List.of(
            number("group", "Grupo", "Group", r -> r.group().getNumber()),
            text("category", "Categoría", "Category", Row::category),
            number("mat", "Tapiz", "Mat", Row::mat),
            ExportField.<Row>of(
                    "createdAt",
                    "Creado",
                    "Created",
                    Kind.DATE_TIME,
                    r -> r.group().getCreatedAt()),
            text("createdBy", "Creado por", "Created by", Row::createdBy),
            number(
                    "position",
                    "Orden en el grupo",
                    "Order in the group",
                    r -> r.member().getPosition() + 1),
            text(
                    "competitor",
                    "Alumno o equipo",
                    "Student or team",
                    r -> r.competitor().name()),
            text(
                    "teamMembers",
                    "Miembros del equipo",
                    "Team members",
                    r -> r.competitor().isTeam()
                            ? String.join(", ", r.competitor().memberNames())
                            : null),
            text("club", "Club", "Club", Row::club),
            text("wildcard", "Comodín", "Wildcard", r -> r.member().isGhost() ? "Sí (combate, no puntúa)" : "No"),
            number(
                    "offMatchWarnings",
                    "Advertencias fuera de combate",
                    "Warnings away from matches",
                    r -> r.offMatch().size()),
            text(
                    "offMatchReasons",
                    "Motivos fuera de combate",
                    "Reasons away from matches",
                    r -> r.offMatch().isEmpty() ? null : String.join("; ", r.offMatch())));

    private final SheetSource source;
    private final GroupRemarks remarks;

    GroupsSheet(SheetSource source, GroupRemarks remarks) {
        this.source = source;
        this.remarks = remarks;
    }

    @Override
    public String key() {
        return "groups";
    }

    @Override
    public String fileName() {
        return "grupos";
    }

    @Override
    public String es() {
        return "Grupos";
    }

    @Override
    public String en() {
        return "Groups";
    }

    @Override
    public List<ExportField<Row>> fields(SheetData data) {
        return FIELDS;
    }

    @Override
    public List<Row> rows(SheetData d) {
        var creators = source.usernames(d.groups().values().stream().map(FightGroup::getCreatedBy));
        var warnings = remarks.ofEvent(d.event().getId()).stream()
                .filter(GroupRemarks.Stored::warning)
                .toList();
        return d.members().stream()
                .sorted(Comparator.comparingInt((GroupMember m) -> d.groupNumber(m.getGroupId()))
                        .thenComparingInt(GroupMember::getPosition))
                .map(m -> {
                    var g = d.groups().get(m.getGroupId());
                    var c = d.competitors().get(m.getCompetitorId());
                    return new Row(
                            g,
                            d.categoryNames().get(g.getCategoryId()),
                            d.matNumbers().get(g.getMatId()),
                            creators.get(g.getCreatedBy()),
                            m,
                            c,
                            d.clubOf(c),
                            warnings.stream()
                                    .filter(w -> w.groupId().equals(g.getId())
                                            && w.competitorId().equals(m.getCompetitorId()))
                                    .map(GroupRemarks.Stored::text)
                                    .toList());
                })
                .toList();
    }
}
