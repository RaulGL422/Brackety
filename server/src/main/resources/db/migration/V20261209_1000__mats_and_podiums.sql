-- Each category chooses how its matches go to the mats (docs/producto/panel-club-rediseno-2.md): OWN, every group on
-- a mat of its own; SHARED, its matches wait in the pool for the first free mat. Only with the event's shared_mats on;
-- off, every group gets a mat, team ones too. Until now team groups always went to the pool: events that have team
-- categories keep doing so (an event without a row: EventOptionsService).
alter table event_options add column shared_mats boolean not null default false;
alter table event_category add column mat_mode varchar(8) not null default 'OWN' check (mat_mode in ('OWN', 'SHARED'));
update event_category set mat_mode = 'SHARED' where format = 'TEAM';
update event_options o set shared_mats = true
where exists (select 1 from event_category c where c.event_id = o.event_id and c.format = 'TEAM');

-- Who gets which medal and what a tie does (Ajustes, «Podios y empates»): the event's, and a category's own when it
-- has one. Null: the default (1 first, 1 second, 2 thirds; points, then fewer warnings, then the referee decides).
alter table event_options add column podium jsonb;
alter table event_category add column podium jsonb;

-- A match to break a tie: it does not count in the group's standings, only orders the tied ones.
alter table fight_match add column tiebreak boolean not null default false;
