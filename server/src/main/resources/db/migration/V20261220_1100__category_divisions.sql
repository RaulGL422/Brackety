-- A category's divisions are a list (sex › weight › height), outer first; the single class becomes a list of one.
alter table event_category add column divisions jsonb not null default '[]';
update event_category set divisions = jsonb_build_array(division) where division is not null;
alter table event_category drop column division;
