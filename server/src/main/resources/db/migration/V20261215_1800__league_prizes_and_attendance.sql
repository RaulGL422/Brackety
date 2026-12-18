-- docs/producto/premios.md, A. Points for attending are the league's (a phase may have its own); each starts
-- with what its first phase had.
alter table league add column attendance_points int not null default 0;
update league l
set attendance_points = coalesce(
        (select e.attendance_points from event e where e.league_id = l.id order by e.phase_number limit 1), 0);

-- League prizes handed out, per category of the final standings. {@code podium}: who had a medal then, one
-- "medal name" per line, to warn if the podium changes afterwards.
create table league_prize_delivery (
    league_id     uuid        not null references league (id) on delete cascade,
    category_name varchar(40) not null,
    delivered_at  timestamptz not null,
    delivered_by  uuid references account (id) on delete set null,
    podium        text        not null,
    primary key (league_id, category_name)
);
create index league_prize_delivery_delivered_by_idx on league_prize_delivery (delivered_by);
