-- «Premios entregados» at the medal table (Raul, 2026-12-10): shared by everyone who sees the podiums, undoable.
alter table fight_group
    add column delivered_at timestamptz,
    add column delivered_by uuid references account (id) on delete set null;
create index fight_group_delivered_by_idx on fight_group (delivered_by);
