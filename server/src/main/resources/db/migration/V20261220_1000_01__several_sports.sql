-- «Varios deportes dentro del mismo evento» (docs/producto/ajustes-rediseno.md, sesión 1): the event option, and the
-- sport each test is played in (null: the event's own).
alter table event_options add column several_sports boolean not null default false;
alter table modality add column sport_code varchar(40);
