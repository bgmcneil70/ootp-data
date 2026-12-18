create temporary table human_managers
(
    human_manager_id            integer PRIMARY KEY,
    is_commish                  integer,
    first_name                  text,
    last_name                   text,
    nick_name                   text,
    age                         integer,
    date_of_birth               date,
    city_of_birth_id            integer,
    nation_id                   integer,
    second_nation_id            integer,
    weight                      integer,
    height                      integer,
    retired                     integer,
    free_agent                  integer,
    league_id                   integer,
    last_league_id              integer,
    team_id                     integer,
    last_team_id                integer,
    organization_id             integer,
    last_organization_id        integer,
    language_ids0               integer,
    language_ids1               integer,
    uniform_number              integer,
    experience                  integer,
    person_type                 integer,
    bats                        integer,
    throws                      integer,
    personality_greed           integer,
    personality_loyalty         integer,
    personality_play_for_winner integer,
    personality_work_ethic      integer,
    personality_intelligence    integer,
    personality_leader          integer
);

\copy human_managers FROM '/Users/brianmcneil/Documents/Personal/ootp_stuff/ootp_sql/csv/ootp/human_managers.csv' DELIMITER ',' NULL AS 'NULL' CSV HEADER encoding 'UTF-8';

INSERT INTO gm.human_manager (human_manager_id, is_commissioner_status, first_name, last_name, nick_name, date_of_birth, city_of_birth_id, nation_id, retired_status, free_agent_status, league_id, last_league_id, team_id, last_team_id, organization_id, last_organization_id, experience)
SELECT
    hm.human_manager_id,
    is_commish::boolean,
    first_name,
    last_name,
    nick_name,
    date_of_birth,
    CASE WHEN city_of_birth_id != 0 then city_of_birth_id END,
    nation_id,
    retired::boolean,
    free_agent::boolean,
    CASE WHEN league_id != 0 THEN league_id END,
    CASE WHEN last_league_id != 0 then last_league_id END,
    CASE WHEN team_id != 0 then team_id END,
    CASE WHEN last_team_id != 0 then last_team_id END,
    CASE WHEN organization_id != 0 THEN organization_id END,
    CASE WHEN last_organization_id != 0 THEN last_organization_id END,
    experience
FROM human_managers hm
EXCEPT
SELECT human_manager_id, is_commissioner_status, first_name, last_name, nick_name, date_of_birth, city_of_birth_id, nation_id, retired_status, free_agent_status, league_id, last_league_id, team_id, last_team_id, organization_id, last_organization_id, experience
FROM gm.human_manager
ON CONFLICT (human_manager_id) DO UPDATE
    SET
        is_commissioner_status = EXCLUDED.is_commissioner_status ,
        first_name = EXCLUDED.first_name ,
        last_name = EXCLUDED.last_name ,
        nick_name = EXCLUDED.nick_name ,
        date_of_birth = EXCLUDED.date_of_birth ,
        city_of_birth_id = EXCLUDED.city_of_birth_id ,
        nation_id = EXCLUDED.nation_id ,
        retired_status = EXCLUDED.retired_status ,
        free_agent_status = EXCLUDED.free_agent_status ,
        league_id = EXCLUDED.league_id ,
        last_league_id = EXCLUDED.last_league_id ,
        team_id = EXCLUDED.team_id ,
        last_team_id = EXCLUDED.last_team_id ,
        organization_id = EXCLUDED.organization_id ,
        last_organization_id = EXCLUDED.last_organization_id ,
        experience = EXCLUDED.experience ,
        modified_by = CURRENT_USER,
        modified_ts = now()
;

create temporary table human_manager_history_financials
(
    human_manager_id      integer,
    team_id               integer,
    year                  integer,
    league_id             integer,
    sub_league_id         integer,
    division_id           integer,
    gate_revenue          integer,
    media_revenue         integer,
    merchandising_revenue integer,
    other_revenue         integer,
    revenue_sharing       integer,
    luxury_sharing        integer,
    playoff_revenue       integer,
    cash                  integer,
    player_expenses       integer,
    staff_expenses        integer,
    stadium_expenses      integer,
    attendance            integer,
    fan_interest          integer,
    fan_loyalty           integer,
    fan_modifier          integer,
    ticket_price          double precision,
    budget                integer,
    market                integer,
    owner_expectation     integer,
    PRIMARY KEY (human_manager_id, team_id, year, league_id, sub_league_id, division_id)
);

\copy human_manager_history_financials FROM '/Users/brianmcneil/Documents/Personal/ootp_stuff/ootp_sql/csv/ootp/human_manager_history_financials.csv' DELIMITER ',' NULL AS 'NULL' CSV HEADER encoding 'UTF-8';

INSERT INTO gm.human_manager_financial_history (human_manager_id, team_id, season, league_id, sub_league_id, division_id, t_gate_revenue, t_media_revenue, t_merchandising_revenue, t_other_revenue, t_revenue_sharing, t_playoff_revenue, t_cash, t_player_expenses, t_staff_expenses, t_stadium_expenses, t_attendance, t_fan_interest, t_fan_loyalty, t_fan_modifier, t_ticket_price, t_budget, market, owner_expectation_id)
SELECT
    f.human_manager_id,
    team_id,
    f.year,
    f.league_id,
    sub_league_id,
    division_id,
    gate_revenue,
    media_revenue,
    merchandising_revenue,
    other_revenue,
    revenue_sharing,
    playoff_revenue,
    cash,
    player_expenses,
    staff_expenses,
    stadium_expenses,
    attendance,
    fan_interest,
    fan_loyalty,
    fan_modifier,
    ticket_price,
    budget,
    market,
    CASE WHEN owner_expectation != 0 then owner_expectation END
FROM human_manager_history_financials f
EXCEPT
SELECT human_manager_id, team_id, season, league_id, sub_league_id, division_id, t_gate_revenue, t_media_revenue, t_merchandising_revenue, t_other_revenue, t_revenue_sharing, t_playoff_revenue, t_cash, t_player_expenses, t_staff_expenses, t_stadium_expenses, t_attendance, t_fan_interest, t_fan_loyalty, t_fan_modifier, t_ticket_price, t_budget, market, owner_expectation_id
FROM gm.human_manager_financial_history
ON CONFLICT (human_manager_id, team_id, season, league_id, sub_league_id, division_id) DO UPDATE
    SET
        t_gate_revenue = EXCLUDED.t_gate_revenue ,
        t_media_revenue = EXCLUDED.t_media_revenue ,
        t_merchandising_revenue = EXCLUDED.t_merchandising_revenue ,
        t_other_revenue = EXCLUDED.t_other_revenue ,
        t_revenue_sharing = EXCLUDED.t_revenue_sharing ,
        t_playoff_revenue = EXCLUDED.t_playoff_revenue ,
        t_cash = EXCLUDED.t_cash ,
        t_player_expenses = EXCLUDED.t_player_expenses ,
        t_staff_expenses = EXCLUDED.t_staff_expenses ,
        t_stadium_expenses = EXCLUDED.t_stadium_expenses ,
        t_attendance = EXCLUDED.t_attendance ,
        t_fan_interest = EXCLUDED.t_fan_interest ,
        t_fan_loyalty = EXCLUDED.t_fan_loyalty ,
        t_fan_modifier = EXCLUDED.t_fan_modifier ,
        t_ticket_price = EXCLUDED.t_ticket_price ,
        t_budget = EXCLUDED.t_budget ,
        market = EXCLUDED.market ,
        owner_expectation_id = excluded.owner_expectation_id,
        modified_by = CURRENT_USER,
        modified_ts = now()
;

create temporary table human_manager_history
(
    human_manager_id     integer,
    team_id              integer,
    year                 integer,
    league_id            integer,
    sub_league_id        integer,
    division_id          integer,
    best_hitter_id       integer,
    best_pitcher_id      integer,
    best_rookie_id       integer,
    manager_id           integer,
    made_playoffs        integer,
    won_playoffs         integer,
    fired                integer,
    position_in_division integer,
    PRIMARY KEY (human_manager_id, team_id, year, league_id, sub_league_id, division_id)
);

\copy human_manager_history FROM '/Users/brianmcneil/Documents/Personal/ootp_stuff/ootp_sql/csv/ootp/human_manager_history.csv' DELIMITER ',' NULL AS 'NULL' CSV HEADER encoding 'UTF-8';

INSERT INTO gm.human_manager_history (human_manager_id, team_id, season, league_id, sub_league_id, division_id, best_hitter_id, best_pitcher_id, best_rookie_id, manager_id, made_playoffs_status, won_playoffs_status, fired_status, r_standing_position_division)
SELECT
    human_manager_id,
    team_id,
    h.year,
    h.league_id,
    sub_league_id,
    division_id,
    CASE WHEN best_hitter_id != 0 THEN best_hitter_id END,
    CASE WHEN best_pitcher_id != 0 THEN best_pitcher_id END,
    CASE WHEN best_rookie_id != 0 THEN best_rookie_id END,
    manager_id,
    made_playoffs::boolean,
    won_playoffs::boolean,
    fired::boolean,
    position_in_division
FROM human_manager_history h
EXCEPT
SELECT human_manager_id, team_id, season, league_id, sub_league_id, division_id, best_hitter_id, best_pitcher_id, best_rookie_id, manager_id, made_playoffs_status, won_playoffs_status, fired_status, r_standing_position_division
FROM gm.human_manager_history
ON CONFLICT (human_manager_id, team_id, season, league_id, sub_league_id, division_id) DO UPDATE
    SET
        best_hitter_id = EXCLUDED.best_hitter_id ,
        best_pitcher_id = EXCLUDED.best_pitcher_id ,
        best_rookie_id = EXCLUDED.best_rookie_id ,
        manager_id = EXCLUDED.manager_id ,
        made_playoffs_status = EXCLUDED.made_playoffs_status ,
        won_playoffs_status = EXCLUDED.won_playoffs_status ,
        fired_status = EXCLUDED.fired_status ,
        r_standing_position_division = EXCLUDED.r_standing_position_division ,
        modified_by = CURRENT_USER,
        modified_ts = now()
;

