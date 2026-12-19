-- Warnings and notes put on a group's competitor away from any match, from «Clasificación». A warning counts for
-- «fewer warnings» in the group; a note changes nothing. Removing one keeps its row, so who and when stay.
create table group_remark (
    id            uuid primary key,
    group_id      uuid         not null references fight_group (id) on delete cascade,
    -- A participant or a team, as the group's members.
    competitor_id uuid         not null,
    kind          varchar(10)  not null check (kind in ('WARNING', 'NOTE')),
    text          varchar(200) not null,
    created_by    uuid references account (id) on delete set null,
    created_at    timestamptz  not null,
    removed_by    uuid references account (id) on delete set null,
    removed_at    timestamptz
);
create index group_remark_group_idx on group_remark (group_id);
create index group_remark_created_by_idx on group_remark (created_by);
create index group_remark_removed_by_idx on group_remark (removed_by);
