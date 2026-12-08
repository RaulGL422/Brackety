-- Grappling: one action per thing the referee saw (art. 38), so each point says why it was scored ("+4 Espalda")
-- instead of "Montada o espalda" (Raul, 2026-12-08). Version 2 of the template, and the events made with version 1
-- move to it; a modality whose actions the organiser changed keeps them.
insert into sport_template_version (id, template_id, version, rules)
select '5e0a7002-0000-4000-8000-000000000002', template_id, 2, jsonb_set(rules, '{scoring,actions}', '[
      {"value": 1, "label": "Salida"}, {"value": 1, "label": "Ataque"},
      {"value": 2, "label": "Derribo"}, {"value": 2, "label": "Inversión"}, {"value": 2, "label": "Derribo rápido"},
      {"value": 3, "label": "Montada lateral"}, {"value": 3, "label": "Derribo de amplitud"},
      {"value": 4, "label": "Montada"}, {"value": 4, "label": "Espalda"}]')
from sport_template_version
where id = '5e0a7001-0000-4000-8000-000000000002';

update modality m
set scoring = jsonb_set(m.scoring, '{actions}', v2.rules -> 'scoring' -> 'actions')
from event e,
     sport_template_version v1,
     sport_template_version v2
where e.id = m.event_id
  and e.sport_version_id = v1.id
  and v1.id = '5e0a7001-0000-4000-8000-000000000002'
  and v2.id = '5e0a7002-0000-4000-8000-000000000002'
  and m.scoring -> 'actions' = v1.rules -> 'scoring' -> 'actions';

update event
set sport_version_id = '5e0a7002-0000-4000-8000-000000000002'
where sport_version_id = '5e0a7001-0000-4000-8000-000000000002';
