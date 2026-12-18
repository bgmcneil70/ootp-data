create temporary table games
(
    game_id         integer PRIMARY KEY,
    league_id       integer,
    home_team       integer,
    away_team       integer,
    attendance      integer,
    date            text,
    time            integer,
    game_type       integer,
    played          integer,
    innings         integer,
    runs0           integer,
    runs1           integer,
    hits0           integer,
    hits1           integer,
    errors0         integer,
    errors1         integer,
    winning_pitcher integer,
    losing_pitcher  integer,
    save_pitcher    integer,
    starter0        integer,
    starter1        integer
);

\copy games FROM '/Users/brianmcneil/Documents/Personal/ootp_stuff/ootp_sql/csv/ootp/games.csv' DELIMITER ',' NULL AS 'NULL' CSV HEADER encoding 'UTF-8';

DELETE FROM game.game_detail WHERE game_id NOT IN (SELECT distinct game_id from games);

WITH a as (SELECT DISTINCT ARRAY[save_pitcher,winning_pitcher,losing_pitcher, starter0, starter1] as player_id
FROM games)
INSERT INTO player.player (player_id)
SELECT unnest(player_id) FROM a
ON CONFLICT (player_id) DO NOTHING;

INSERT INTO game.game_detail (game_id, league_id, home_team_id, away_team_id, g_attendance, game_date, game_time, game_type_id, played_status, innings, g_runs_away, g_runs_home, g_hits_away, g_hits_home, g_errors_away, g_errors_home, winning_pitcher_id, losing_pitcher_id, save_pitcher_id, away_starter_id, home_starter_id)
SELECT
    game_id,
    g.league_id,
    home_team,
    away_team,
    attendance,
    date::date,
    to_timestamp(concat_ws(' ',date::varchar,to_char(time,'0000')),'YYYY-MM-DD HH24MI'),
    game_type,
    played::boolean,
    innings,
    runs0,
    runs1,
    hits0,
    hits1,
    errors0,
    errors1,
    case when winning_pitcher > 0 then winning_pitcher END,
    case when losing_pitcher > 0 then losing_pitcher END,
    case when save_pitcher > 0 then save_pitcher END,
    case when starter0 > 0 then starter0 END,
    case when starter1 > 0 then starter1 END
FROM games g JOIN league.league l on g.league_id = l.league_id and l.league_state_id IN (0,1,2,3,4)
EXCEPT
SELECT game_id, gd.league_id, home_team_id, away_team_id, g_attendance, game_date, game_time, game_type_id, played_status, innings, g_runs_away, g_runs_home, g_hits_away, g_hits_home, g_errors_away, g_errors_home, winning_pitcher_id, losing_pitcher_id, save_pitcher_id, away_starter_id, home_starter_id
FROM game.game_detail gd JOIN league.league l on gd.league_id = l.league_id and l.league_state_id IN (0,1,2,3,4)
ON CONFLICT (game_id) DO UPDATE
    SET
        league_id = EXCLUDED.league_id ,
        home_team_id = EXCLUDED.home_team_id ,
        away_team_id = EXCLUDED.away_team_id ,
        g_attendance = EXCLUDED.g_attendance ,
        game_date = EXCLUDED.game_date ,
        game_time = EXCLUDED.game_time ,
        game_type_id = EXCLUDED.game_type_id ,
        played_status = EXCLUDED.played_status ,
        innings = EXCLUDED.innings ,
        g_runs_away = EXCLUDED.g_runs_away ,
        g_runs_home = EXCLUDED.g_runs_home ,
        g_hits_away = EXCLUDED.g_hits_away ,
        g_hits_home = EXCLUDED.g_hits_home ,
        g_errors_away = EXCLUDED.g_errors_away ,
        g_errors_home = EXCLUDED.g_errors_home ,
        winning_pitcher_id = EXCLUDED.winning_pitcher_id ,
        losing_pitcher_id = EXCLUDED.losing_pitcher_id ,
        save_pitcher_id = EXCLUDED.save_pitcher_id ,
        away_starter_id = EXCLUDED.away_starter_id ,
        home_starter_id = EXCLUDED.home_starter_id ,
        modified_by = CURRENT_USER,
        modified_ts = NOW()
    ;

create temporary table players_game_batting_stats
(
    player_id    integer,
    year         integer,
    team_id      integer,
    game_id      integer,
    league_id    integer,
    level_id     integer,
    split_id     integer,
    position     integer,
    ab           integer,
    h            integer,
    k            integer,
    pa           integer,
    pitches_seen integer,
    g            integer,
    gs           integer,
    d            integer,
    t            integer,
    hr           integer,
    r            integer,
    rbi          integer,
    sb           integer,
    cs           integer,
    bb           integer,
    ibb          integer,
    gdp          integer,
    sh           integer,
    sf           integer,
    hp           integer,
    ci           integer,
    wpa          double precision,
    stint        integer,
    ubr          double precision
);

\copy players_game_batting_stats FROM '/Users/brianmcneil/Documents/Personal/ootp_stuff/ootp_sql/csv/ootp/players_game_batting.csv' DELIMITER ',' NULL AS 'NULL' CSV HEADER encoding 'UTF-8';

INSERT INTO game.game_detail(game_id,league_id)
SELECT DISTINCT game_id,s.league_id
FROM players_game_batting_stats s JOIN league.league as l ON s.league_id = l.league_id and s.year = l.season_year
EXCEPT
SELECT game_id,league_id
FROM game.game_detail
ON CONFLICT (game_id) DO NOTHING;

create temporary table games_score
(
    game_id integer,
    team    integer,
    inning  integer,
    score   integer,
    PRIMARY KEY (game_id, team, inning)
);

\copy games_score FROM '/Users/brianmcneil/Documents/Personal/ootp_stuff/ootp_sql/csv/ootp/games_score.csv' DELIMITER ',' NULL AS 'NULL' CSV HEADER encoding 'UTF-8';

DELETE FROM game.game_score WHERE game_id NOT IN (select game_id from games_score gs);

INSERT INTO game.game_score(game_id, home_status, inning, g_score)
SELECT
    gs.game_id,
    team::boolean,
    inning,
    score
FROM games_score gs JOIN games g ON g.game_id = gs.game_id JOIN league.league l on g.league_id = l.league_id and l.league_state_id in (1,2,3,4)
JOIN game.game_detail gd on gs.game_id = gd.game_id
EXCEPT
SELECT game_id, home_status, inning, g_score
FROM game.game_score
ON CONFLICT (game_id, home_status, inning,season) DO UPDATE
SET g_score = EXCLUDED.g_score
    ;

create temporary table projected_starting_pitchers
(
    team_id   integer PRIMARY KEY,
    starter_0 integer,
    starter_1 integer,
    starter_2 integer,
    starter_3 integer,
    starter_4 integer,
    starter_5 integer,
    starter_6 integer,
    starter_7 integer
);

\copy projected_starting_pitchers FROM '/Users/brianmcneil/Documents/Personal/ootp_stuff/ootp_sql/csv/ootp/projected_starting_pitchers.csv' DELIMITER ',' NULL AS 'NULL' CSV HEADER encoding 'UTF-8';

INSERT INTO game.projected_starting_pitcher (team_id, starter_player_id)
SELECT
    psp.team_id,
    array_remove(ARRAY[CASE WHEN starter_0 != 0 THEN starter_0 END,
        CASE WHEN starter_1 != 0 THEN starter_1 END,
        CASE WHEN starter_2 != 0 THEN starter_2 END,
        CASE WHEN starter_3 != 0 THEN starter_3 END,
        CASE WHEN starter_4 != 0 THEN starter_4 END,
        CASE WHEN starter_5 != 0 THEN starter_5 END,
        CASE WHEN starter_6 != 0 THEN starter_6 END,
        CASE WHEN starter_7 != 0 THEN starter_7 END],null)
FROM projected_starting_pitchers psp
EXCEPT
SELECT team_id, starter_player_id
FROM game.projected_starting_pitcher
ON CONFLICT (team_id) DO UPDATE
    SET
        starter_player_id = excluded.starter_player_id,
        modified_by = CURRENT_USER,
        modified_ts = now()
    ;
