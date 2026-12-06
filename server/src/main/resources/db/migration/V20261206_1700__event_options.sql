-- Advanced options of an event (docs/producto/montar-evento.md): tests per category and team categories are rare,
-- so each is a switch. An event without a row (older ones, or loaded from a package) has them on when it already
-- uses them (EventOptionsService).
create table event_options (
    event_id        uuid    primary key references event (id) on delete cascade,
    multiple_tests  boolean not null,
    team_categories boolean not null
);

-- «Todas las edades»: the category a new event is born with, so that everyone fights together until the club makes
-- its own; the first one it makes replaces it while it has no groups.
alter table event_category add column all_ages boolean not null default false;
