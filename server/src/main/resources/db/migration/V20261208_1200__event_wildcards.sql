-- Wildcards (comodines) become an advanced option. Every event so far had them: its row, if any, keeps them on; an
-- event without a row keeps them on too (EventOptionsService). A new event says its own value, off unless asked.
alter table event_options add column wildcards boolean not null default true;
alter table event_options alter column wildcards set default false;
