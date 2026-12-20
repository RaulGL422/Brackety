-- Documents are shared with kinds of helper instead of the two roles: a helper's documents reach every kind that
-- is not a mat manager's.
update event_document
set audience = replace(replace(audience, 'MAT_MANAGER', 'MAT'),
                       'GROUPER', 'ADMIN,CONTROL_DESK,GROUP_MAKER,ENTRIES,PODIUM_HELPER,VIEWER')
where audience <> 'ALL';
