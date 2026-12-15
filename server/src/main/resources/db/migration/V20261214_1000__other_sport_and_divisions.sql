-- «Otro deporte»: an event whose sport is not listed; each test brings its rules (Raul, 2026-12-14).
insert into sport_template (id, code, position) values
    ('5e0a7000-0000-4000-8000-000000000099', 'OTHER', 99);

insert into sport_template_version (id, template_id, version, rules) values
    ('5e0a7001-0000-4000-8000-000000000099', '5e0a7000-0000-4000-8000-000000000099', 1, '{
      "names": {"es": "Otro deporte", "en": "Other sport"},
      "scoreboard": true,
      "weight": "OPTIONAL",
      "height": "OPTIONAL",
      "warningReasons": ["Conducta antideportiva"],
      "individual": {"matchSeconds": 120, "pointsLimit": 0},
      "team": {"matchSeconds": 120, "pointsLimit": 0},
      "minRestSeconds": 30,
      "changeoverSeconds": 30,
      "scoring": {"actions": [{"value": 1, "label": "Punto"}], "warningPoints": [0, 1], "warningsToDisqualify": 0,
        "superiorityGap": 0, "pointsAfterTime": true, "disqualificationScores": true, "oneHandWarnings": true,
        "finishes": [], "tiebreaks": [], "classification": []}
    }');

-- Weight or height classes inside a category's ages (CategoryDivision).
alter table event_category add column division jsonb;
