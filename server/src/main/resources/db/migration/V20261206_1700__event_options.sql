-- Advanced options of an event (docs/producto/montar-evento.md): tests per category and team categories are rare,
-- so each is a switch the club turns on. Events that already use them keep them on.
alter table event
    add column multiple_tests boolean not null default false,
    add column team_categories boolean not null default false;

update event e
set multiple_tests = exists (select 1 from modality m where m.event_id = e.id and m.position > 1),
    team_categories = exists (select 1 from event_category c where c.event_id = e.id and c.format = 'TEAM');

-- «Todas las edades»: the category a new event is born with, so that everyone fights together until the club makes
-- its own; the first one it makes replaces it while it has no groups.
alter table event_category add column all_ages boolean not null default false;
