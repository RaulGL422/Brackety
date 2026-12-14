-- DEVICE_IMPORT is now part of REVIEWS (Raul, 2026-12-14).
update event_staff_permissions
set permissions = array_to_string(array(select distinct case p when 'DEVICE_IMPORT' then 'REVIEWS' else p end
                                        from unnest(string_to_array(permissions, ',')) p where p <> ''), ',')
where permissions like '%DEVICE_IMPORT%';

update staff_invitation
set permissions = array_to_string(array(select distinct case p when 'DEVICE_IMPORT' then 'REVIEWS' else p end
                                        from unnest(string_to_array(permissions, ',')) p where p <> ''), ',')
where permissions like '%DEVICE_IMPORT%';

update event_draft
set content = replace(content::text, '"DEVICE_IMPORT"', '"REVIEWS"')::jsonb
where content::text like '%"DEVICE_IMPORT"%';

-- PODIUMS always comes with VIEW (Raul, 2026-12-14): the medal table also sees groups and mats.
update event_staff_permissions
set permissions = permissions || ',VIEW'
where (',' || permissions || ',') like '%,PODIUMS,%' and (',' || permissions || ',') not like '%,VIEW,%';
