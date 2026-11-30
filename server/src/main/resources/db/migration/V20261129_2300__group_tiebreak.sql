-- The referee's choice for a tie in a group's standings that nothing else settles (Trofeo de Navidad,
-- docs/producto/competicion-2026-12-20.md): the tied competitors in the chosen order, who chose and when. One choice
-- per group; a new one replaces it.
create table group_tiebreak (
    group_id      uuid        not null references fight_group (id) on delete cascade,
    -- A participant or a team, as the group's members.
    competitor_id uuid        not null,
    rank          integer     not null check (rank >= 0),
    decided_by    uuid references account (id) on delete set null,
    decided_at    timestamptz not null,
    primary key (group_id, competitor_id)
);
create index group_tiebreak_decided_by_idx on group_tiebreak (decided_by);
