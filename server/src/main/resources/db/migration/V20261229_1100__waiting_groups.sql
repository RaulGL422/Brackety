-- TR-2 (Trofeo de Navidad, 2026-12-20): a group made waits, with no matches nor mat, until it is sent to one.
alter table fight_group add column waiting boolean not null default false;
