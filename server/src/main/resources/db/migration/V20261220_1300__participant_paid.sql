-- Paid or not (docs/producto/ajustes-rediseno.md, sesión 4): the app only marks it; no payment goes through it.
-- Who and when it last changed, for the athlete's sheet; no history.
alter table participant add column paid boolean not null default false;
alter table participant add column paid_changed_by uuid references account (id) on delete set null;
alter table participant add column paid_changed_at timestamptz;
create index participant_paid_changed_by_idx on participant (paid_changed_by);
