-- «Árbitro» is now «Encargado» (mat manager) in the app, the code and the data (Raul, 2026-12-08). Installed apps
-- must update: nothing answers to the old names.
alter table event_staff drop constraint event_staff_role_check;
update event_staff set role = 'MAT_MANAGER' where role = 'REFEREE';
alter table event_staff add constraint event_staff_role_check check (role in ('CLUB', 'GROUPER', 'MAT_MANAGER'));

alter table staff_invitation drop constraint staff_invitation_role_check;
update staff_invitation set role = 'MAT_MANAGER' where role = 'REFEREE';
alter table staff_invitation add constraint staff_invitation_role_check check (role in ('GROUPER', 'MAT_MANAGER'));

update temporary_access set role = 'MAT_MANAGER' where role = 'REFEREE';

alter table mat rename column referee_account_id to mat_manager_account_id;
alter table mat rename column disabled_referee_account_id to disabled_mat_manager_account_id;
alter table mat rename constraint mat_event_referee_uk to mat_event_mat_manager_uk;
alter index mat_referee_account_id_idx rename to mat_mat_manager_account_id_idx;
alter index mat_disabled_referee_account_id_idx rename to mat_disabled_mat_manager_account_id_idx;

update match_event set type = 'MAT_MANAGER_DECISION' where type = 'REFEREE_DECISION';
update offline_rejected_op set type = 'MAT_MANAGER_DECISION' where type = 'REFEREE_DECISION';
update fight_match set end_reason = 'MAT_MANAGER' where end_reason = 'REFEREE';

-- The tiebreak «the mat manager names the winner», inside the sports' rules.
update modality set scoring = replace(scoring::text, '"REFEREE"', '"MAT_MANAGER"')::jsonb
where scoring::text like '%"REFEREE"%';
update sport_template_version set rules = replace(rules::text, '"REFEREE"', '"MAT_MANAGER"')::jsonb
where rules::text like '%"REFEREE"%';
