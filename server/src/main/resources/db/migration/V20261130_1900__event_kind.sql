-- League or competition (TN-1, docs/producto/competicion-2026-12-20.md): a competition is a single event, not a phase.
-- Until now only «Nuevo evento» made events outside a league, with one phase and no attendance points; an event
-- with more phases in its league, or points for attending, belongs to a league.
alter table event add column kind varchar(16);

update event e
set kind = case
    when e.phase_number > 1
        or e.attendance_points > 0
        or exists (select 1 from event o where o.league_id = e.league_id and o.id <> e.id)
        then 'LEAGUE'
    else 'COMPETITION'
end;

alter table event
    alter column kind set not null,
    add constraint event_kind_ck check (kind in ('LEAGUE', 'COMPETITION'));
