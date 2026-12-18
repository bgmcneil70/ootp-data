create temporary table league_rule5_draft_log
(
    draft_id   integer,
    league_id  integer,
    draft_date varchar(8),
    draft_text text,
    season     integer
);

\copy league_rule5_draft_log FROM '/Users/brianmcneil/Documents/Personal/ootp_stuff/ootp_sql/csv/temp/league_rule5_draft_log.csv' DELIMITER ',' CSV HEADER encoding 'ISO-8859-1';

INSERT INTO draft.league_rule5_draft (season, league_id, round, pick, team_id, player_id, draft_text)
SELECT
    l3.season, l3.league_id, l3.round, l3.pick, l3.team_id, l3.player_id, l3.draft_text
FROM (
         SELECT
             season,
             draft_id,
             max(draft_id) OVER (partition by season,league_id,round,pick) as max_draft_id,
             league_id,
             round,
             pick,
             team_id,
             player_id,
             draft_text
         FROM (SELECT season,
                      draft_id,
                      league_id,
                      draft_date::date as draft_date,
                      split_part(split_part(trim(regexp_replace(trim(draft_text, '  '),
                                                                '<a href="|../teams/team_#?[0-9]+|../players/player_#?[0-9]+|.html">+|</a>',
                                                                '', 'g'), '"'), ', ', 1), ' ', 2)::int2 as round,
                      split_part(split_part(trim(regexp_replace(trim(draft_text, '  '),
                                                                '<a href="|../teams/team_#?[0-9]+|../players/player_#?[0-9]+|.html">+|</a>',
                                                                '', 'g'), '"'), ', ', 2), ' ', 2)::int2 as pick,
                      nullif(split_part(split_part(draft_text, 'team_', 2), '.', 1), '')::integer       as team_id,
                      nullif(split_part(split_part(draft_text, 'player_', 2), '.', 1), '')::integer     as player_id,
                      trim(regexp_replace(trim(draft_text, '    '),
                                          '<a href="|../teams/team_#?[0-9]+|../players/player_#?[0-9]+|.html">+|</a>', '', 'g'),
                           '"')                                                                         as draft_text
               FROM league_rule5_draft_log l) l2) l3
         JOIN league.league l ON l3.league_id = l.league_id
--WHERE draft_id = max_draft_id
EXCEPT
SELECT season, league_id, round, pick, team_id, player_id, draft_text
FROM draft.league_rule5_draft
ON CONFLICT (season,league_id,round,pick) DO UPDATE
    SET team_id = excluded.team_id,
        player_id = excluded.player_id,
        draft_text = excluded.draft_text,
        modified_by =  CURRENT_USER,
        modified_ts = now()
    ;

create temporary table league_draft_log
(
    draft_id   integer,
    league_id  integer,
    draft_date varchar(8),
    draft_text text,
    season     integer
);

\copy league_draft_log FROM '/Users/brianmcneil/Documents/Personal/ootp_stuff/ootp_sql/csv/temp/league_draft_log.csv' DELIMITER ',' CSV HEADER encoding 'ISO-8859-1';

INSERT INTO draft.league_draft (season, league_id, round, supplemental_status,pick, team_id, player_id, draft_text)
SELECT
    l3.season, l3.league_id,l3.round, l3.is_supplemental,l3.pick, l3.team_id, l3.player_id, l3.draft_text
FROM (
         SELECT
             season,
             draft_id,
             max(draft_id) OVER (partition by season,league_id,round,pick, is_supplemental) as max_draft_id,
             league_id,
             draft_date,
             round,
             COALESCE(is_supplemental,false) as is_supplemental,
             pick,
             team_id,
             player_id,
             draft_text
         FROM (SELECT season,
                      draft_id,
                      league_id,
                      draft_date::date as draft_date,
                      split_part(split_part(trim(regexp_replace(trim(draft_text, '  '),
                                                                '<a href="|../teams/team_#?[0-9]+|../players/player_#?[0-9]+|.html">+|</a>',
                                                                '', 'g'), '"'), ', ', 1), ' ', 2)::int2 as round,
                      replace(nullif(split_part(split_part(draft_text,'(Suppl.)' ,2), ' ', 2),''),'Pick','1')::boolean as is_supplemental,
                      split_part(split_part(trim(regexp_replace(trim(draft_text, '  '),
                                                                '<a href="|../teams/team_#?[0-9]+|../players/player_#?[0-9]+|.html">+|</a>',
                                                                '', 'g'), '"'), ', ', 2), ' ', 2)::int2 as pick,
                      nullif(split_part(split_part(draft_text, 'team_', 2), '.', 1), '')::integer       as team_id,
                      nullif(split_part(split_part(draft_text, 'player_', 2), '.', 1), '')::integer     as player_id,
                      trim(regexp_replace(trim(draft_text, '    '),
                                          '<a href="|../teams/team_#?[0-9]+|../players/player_#?[0-9]+|.html">+|</a>', '', 'g'),
                           '"')                                                                         as draft_text
               FROM league_draft_log l) l2) l3
         JOIN league.league l ON l3.league_id = l.league_id
--WHERE draft_id = max_draft_id
EXCEPT
SELECT season, league_id, round, supplemental_status,pick, team_id, player_id, draft_text
FROM draft.league_draft
ORDER BY season,league_id,round,pick
ON CONFLICT (season,league_id,round,pick,supplemental_status) DO UPDATE
    SET team_id = excluded.team_id,
        player_id = excluded.player_id,
        draft_text = excluded.draft_text,
        modified_by =  CURRENT_USER,
        modified_ts = now()
    ;

create temporary table league_expansion_draft_log
(
    draft_id   integer,
    league_id  integer,
    draft_date varchar(8),
    draft_text text,
    season     integer
);

\copy league_expansion_draft_log FROM '/Users/brianmcneil/Documents/Personal/ootp_stuff/ootp_sql/csv/temp/league_expansion_draft_log.csv' DELIMITER ',' CSV HEADER encoding 'ISO-8859-1';

INSERT INTO draft.league_expansion_draft (season, league_id, draft_date, round, pick, team_id, player_id, draft_text)
SELECT
    l3.season, l3.league_id, l3.draft_date, l3.round, l3.pick, l3.team_id, l3.player_id, l3.draft_text
FROM (
         SELECT
             season,
             draft_id,
             max(draft_id) OVER (partition by season,league_id,round,pick) as max_draft_id,
             league_id,
             draft_date,
             round,
             pick,
             team_id,
             player_id,
             draft_text
         FROM (SELECT season,
                      draft_id,
                      league_id,
                      draft_date::date as draft_date,
                      split_part(split_part(trim(regexp_replace(trim(draft_text, '  '),
                                                                '<a href="|../teams/team_#?[0-9]+|../players/player_#?[0-9]+|.html">+|</a>',
                                                                '', 'g'), '"'), ', ', 1), ' ', 2)::int2 as round,
                      split_part(split_part(trim(regexp_replace(trim(draft_text, '  '),
                                                                '<a href="|../teams/team_#?[0-9]+|../players/player_#?[0-9]+|.html">+|</a>',
                                                                '', 'g'), '"'), ', ', 2), ' ', 2)::int2 as pick,
                      nullif(split_part(split_part(draft_text, 'team_', 2), '.', 1), '')::integer       as team_id,
                      nullif(split_part(split_part(draft_text, 'player_', 2), '.', 1), '')::integer     as player_id,
                      trim(regexp_replace(trim(draft_text, '    '),
                                          '<a href="|../teams/team_#?[0-9]+|../players/player_#?[0-9]+|.html">+|</a>', '', 'g'),
                           '"')                                                                         as draft_text
               FROM league_expansion_draft_log l) l2) l3
         JOIN league.league l ON l3.league_id = l.league_id
--WHERE draft_id = max_draft_id
EXCEPT
SELECT season, league_id, draft_date, round, pick, team_id, player_id, draft_text
FROM draft.league_expansion_draft
ORDER BY season,league_id,round,pick
ON CONFLICT (season,league_id,round,pick) DO UPDATE
    SET team_id = excluded.team_id,
        player_id = excluded.player_id,
        draft_text = excluded.draft_text,
        modified_by =  CURRENT_USER,
        modified_ts = now()
    ;

