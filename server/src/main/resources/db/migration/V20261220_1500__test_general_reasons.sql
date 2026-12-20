-- A test with its own warning reasons may show the event's too.
alter table modality add column include_general_reasons boolean not null default false;
