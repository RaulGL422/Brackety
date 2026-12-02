-- Tests of an event (Trofeo de Navidad, docs/producto/competicion-2026-12-20.md): the modalities after the first,
-- each with its rules; a category fights its tests in order, with the same groups, and each match says its test.

-- A test may have no clock (the duel): 0 = untimed.
alter table modality_rules drop constraint modality_rules_match_seconds_check;
alter table modality_rules add constraint modality_rules_match_seconds_check check (match_seconds >= 0);

create table event_category_modality (
    category_id uuid    not null references event_category (id) on delete cascade,
    position    integer not null check (position >= 0),
    modality_id uuid    not null references modality (id),
    primary key (category_id, position),
    constraint event_category_modality_uk unique (category_id, modality_id)
);
create index event_category_modality_modality_idx on event_category_modality (modality_id);

-- Null: the event's first modality, as every match before tests existed.
alter table fight_match add column modality_id uuid references modality (id);
create index fight_match_modality_idx on fight_match (modality_id);
