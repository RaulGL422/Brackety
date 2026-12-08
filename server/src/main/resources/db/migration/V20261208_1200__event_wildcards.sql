-- Wildcards (comodines) become an advanced option: a new event has them off. An event without a row keeps them on,
-- as it always had them (EventOptionsService).
alter table event_options add column wildcards boolean not null default false;
