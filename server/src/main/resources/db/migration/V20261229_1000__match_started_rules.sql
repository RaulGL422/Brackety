-- The rules a match was started by, so editing them mid-competition only changes the matches still to start.
alter table fight_match add column rules jsonb;

update fight_match m
set rules = jsonb_build_object(
    'matchSeconds', case when m.modality_id is null then coalesce(c.match_seconds, r.match_seconds) else r.match_seconds end,
    'pointsLimit', r.points_limit,
    'scoring', mo.scoring)
from fight_group g
    join event_category c on c.id = g.category_id,
    modality mo
    join modality_rules r on r.modality_id = mo.id
where m.status <> 'PENDING'
  and g.id = m.group_id
  and mo.event_id = m.event_id
  and (mo.id = m.modality_id or (m.modality_id is null and mo.position = 1))
  and r.format = case when m.red_team_id is null then 'INDIVIDUAL' else 'TEAM' end;
