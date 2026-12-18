create temporary table team_history_financials
(
    team_id                         integer,
    year                            integer,
    league_id                       integer,
    sub_league_id                   integer,
    division_id                     integer,
    gate_revenue                    integer,
    gate_share_gained               integer,
    gate_share_lost                 integer,
    season_ticket_revenue           integer,
    media_revenue                   integer,
    merchandising_revenue           integer,
    revenue_sharing                 integer,
    luxury_sharing                  integer,
    playoff_revenue                 integer,
    cash                            integer,
    cash_owner                      integer,
    cash_trades                     integer,
    previous_balance                integer,
    player_expenses                 integer,
    staff_expenses                  integer,
    stadium_expenses                integer,
    season_tickets                  integer,
    attendance                      integer,
    fan_interest                    integer,
    fan_loyalty                     integer,
    fan_modifier                    integer,
    fan_interest_visible            integer,
    ticket_price                    double precision,
    local_media_contract            integer,
    local_media_contract_expires    integer,
    national_media_contract         integer,
    national_media_contract_expires integer,
    scouting_budget                 integer,
    development_budget              integer,
    draft_budget                    integer,
    draft_expenses                  integer,
    intl_fa_budget                  integer,
    spent_in_intl                   integer,
    budget                          integer,
    market                          integer,
    owner_expectation               integer,
    total_revenue                   integer,
    total_expenses                  integer,
    financial_balance               integer,
    budget_balance                  integer,
    PRIMARY KEY (team_id, year)
);

\copy team_history_financials FROM '/Users/brianmcneil/Documents/Personal/ootp_stuff/ootp_sql/csv/ootp/team_history_financials.csv' DELIMITER ',' NULL AS 'NULL' CSV HEADER encoding 'UTF-8';

INSERT INTO league.league (league_id)
SELECT DISTINCT league_id
FROM team_history_financials
ON CONFLICT (league_id) DO NOTHING;

INSERT INTO league.sub_league (league_id, sub_league_id)
SELECT DISTINCT league_id, sub_league_id
FROM team_history_financials
ON CONFLICT (league_id, sub_league_id) DO NOTHING;

INSERT INTO league.division (league_id, sub_league_id, division_id)
SELECT DISTINCT league_id, sub_league_id, division_id
FROM team_history_financials
ON CONFLICT (league_id, sub_league_id, division_id) DO NOTHING;

INSERT INTO team.team_financial_season(team_id, season, league_id, sub_league_id, division_id, t_gate_revenue, t_gate_share_gained, t_gate_share_lost, t_season_ticket_revenue, t_media_revenue, t_merchandising_revenue, t_revenue_sharing, t_luxury_sharing, t_playoff_revenue, t_cash, t_cash_owner, t_cash_trades, t_previous_balance, t_player_expenses, t_staff_expenses, t_stadium_expenses, t_season_tickets, t_attendance, t_fan_interest, t_fan_loyalty, t_fan_modifier, t_fan_interest_visible, t_ticket_price, t_local_media_contract, t_local_media_contract_expires, t_national_media_contract, t_national_media_contract_expires, t_scouting_budget, t_development_budget, t_draft_budget, t_draft_expenses, t_international_fa_budget, t_spent_in_international, t_budget, market_id, owner_expectation_id, t_total_revenue, t_total_expenses, t_financial_balance, t_budget_balance)
SELECT
    team_id,
    year,
    tf.league_id,
    tf.sub_league_id,
    tf.division_id,
    gate_revenue,
    gate_share_gained,
    gate_share_lost,
    season_ticket_revenue,
    media_revenue,
    merchandising_revenue,
    revenue_sharing,
    luxury_sharing,
    playoff_revenue,
    cash,
    cash_owner,
    cash_trades,
    previous_balance,
    player_expenses,
    staff_expenses,
    stadium_expenses,
    season_tickets,
    attendance,
    fan_interest,
    fan_loyalty,
    fan_modifier,
    fan_interest_visible,
    ticket_price,
    local_media_contract,
    local_media_contract_expires,
    national_media_contract,
    national_media_contract_expires,
    scouting_budget,
    development_budget,
    draft_budget,
    draft_expenses,
    intl_fa_budget,
    spent_in_intl,
    budget,
    market,
    owner_expectation,
    total_revenue,
    total_expenses,
    financial_balance,
    budget_balance
FROM team_history_financials tf
EXCEPT SELECT team_id, season, league_id, sub_league_id, division_id, t_gate_revenue, t_gate_share_gained, t_gate_share_lost, t_season_ticket_revenue, t_media_revenue, t_merchandising_revenue, t_revenue_sharing, t_luxury_sharing, t_playoff_revenue, t_cash, t_cash_owner, t_cash_trades, t_previous_balance, t_player_expenses, t_staff_expenses, t_stadium_expenses, t_season_tickets, t_attendance, t_fan_interest, t_fan_loyalty, t_fan_modifier, t_fan_interest_visible, t_ticket_price, t_local_media_contract, t_local_media_contract_expires, t_national_media_contract, t_national_media_contract_expires, t_scouting_budget, t_development_budget, t_draft_budget, t_draft_expenses, t_international_fa_budget, t_spent_in_international, t_budget, market_id, owner_expectation_id, t_total_revenue, t_total_expenses, t_financial_balance, t_budget_balance
       FROM team.team_financial_season
ON CONFLICT (team_id, season) DO UPDATE
    SET
t_gate_revenue = EXCLUDED.t_gate_revenue ,
t_gate_share_gained = EXCLUDED.t_gate_share_gained ,
t_gate_share_lost = EXCLUDED.t_gate_share_lost ,
t_season_ticket_revenue = EXCLUDED.t_season_ticket_revenue ,
t_media_revenue = EXCLUDED.t_media_revenue ,
t_merchandising_revenue = EXCLUDED.t_merchandising_revenue ,
t_revenue_sharing = EXCLUDED.t_revenue_sharing ,
t_luxury_sharing = EXCLUDED.t_luxury_sharing ,
t_playoff_revenue = EXCLUDED.t_playoff_revenue ,
t_cash = EXCLUDED.t_cash ,
t_cash_owner = EXCLUDED.t_cash_owner ,
t_cash_trades = EXCLUDED.t_cash_trades ,
t_previous_balance = EXCLUDED.t_previous_balance ,
t_player_expenses = EXCLUDED.t_player_expenses ,
t_staff_expenses = EXCLUDED.t_staff_expenses ,
t_stadium_expenses = EXCLUDED.t_stadium_expenses ,
t_season_tickets = EXCLUDED.t_season_tickets ,
t_attendance = EXCLUDED.t_attendance ,
t_fan_interest = EXCLUDED.t_fan_interest ,
t_fan_loyalty = EXCLUDED.t_fan_loyalty ,
t_fan_modifier = EXCLUDED.t_fan_modifier ,
t_fan_interest_visible = EXCLUDED.t_fan_interest_visible ,
t_ticket_price = EXCLUDED.t_ticket_price ,
t_local_media_contract = EXCLUDED.t_local_media_contract ,
t_local_media_contract_expires = EXCLUDED.t_local_media_contract_expires ,
t_national_media_contract = EXCLUDED.t_national_media_contract ,
t_national_media_contract_expires = EXCLUDED.t_national_media_contract_expires ,
t_scouting_budget = EXCLUDED.t_scouting_budget ,
t_development_budget = EXCLUDED.t_development_budget ,
t_draft_budget = EXCLUDED.t_draft_budget ,
t_draft_expenses = EXCLUDED.t_draft_expenses ,
t_international_fa_budget = EXCLUDED.t_international_fa_budget ,
t_spent_in_international = EXCLUDED.t_spent_in_international ,
t_budget = EXCLUDED.t_budget ,
market_id = EXCLUDED.market_id ,
owner_expectation_id = EXCLUDED.owner_expectation_id ,
t_total_revenue = EXCLUDED.t_total_revenue ,
t_total_expenses = EXCLUDED.t_total_expenses ,
t_financial_balance = EXCLUDED.t_financial_balance ,
t_budget_balance = EXCLUDED.t_budget_balance ,
modified_ts = now()
    ;


create temporary table team_injuries
(
    injury_id   integer,
    team_id     integer,
    injury_date varchar(8),
    injury_text text,
    season      integer
);

\copy team_injuries FROM '/Users/brianmcneil/Documents/Personal/ootp_stuff/ootp_sql/csv/temp/team_injuries.csv' DELIMITER ',' CSV HEADER encoding 'ISO-8859-1';

INSERT INTO team.team_injury (season, injury_date, team_id, player_id, injury_text, injury_seq_num)
SELECT
    l3.season, l3.injury_date, l3.team_id, l3.player_id, l3.injury_text,row_number() over (partition by l3.season,l3.team_id,injury_date,l3.player_id)
FROM (
         SELECT
             season,
             injury_id,
             max(injury_id) OVER (partition by season,injury_date,team_id,player_id,injury_text) as max_injury_id,
             injury_date,
             team_id,
             player_id,
             injury_text
         FROM (SELECT season,
                      injury_id,
                      team_id,
                      to_date(injury_date,'yyyymmdd') as injury_date,
                      nullif(split_part(split_part(injury_text, 'player_', 2), '.', 1), '')::integer     as player_id,
                      trim(regexp_replace(trim(injury_text, '   '),
                                          '<a href="|../team.team/team_#?[0-9]+|../players/player_#?[0-9]+|.html">+|</a>', '', 'g'),
                           '"')                                                                         as injury_text
               FROM team_injuries l) l2) l3
         JOIN team.team t ON l3.team_id = t.team_id
         JOIN league.league l ON l.league_id = t.league_id
         JOIN player.player as p ON l3.player_id = p.player_id
WHERE l3.injury_id = max_injury_id
ON CONFLICT (season,team_id,injury_date,injury_text) DO NOTHING
    ;

create temporary table team_news
(
    news_id   integer,
    team_id   integer,
    news_date varchar(8),
    news_text text,
    season    integer
);

\copy team_news FROM '/Users/brianmcneil/Documents/Personal/ootp_stuff/ootp_sql/csv/temp/team_news.csv' DELIMITER ',' CSV HEADER encoding 'ISO-8859-1';

INSERT INTO team.team_news (season, team_id,news_date, player_id, news_text, news_id, news_seq_num)
SELECT
    l3.season, l3.team_id,l3.news_date, p.player_id, l3.news_text,l3.news_id,row_number() over (partition by l3.season,news_date,l3.team_id)
FROM (
         SELECT
             season,
             team_id,
             news_id,
             max(news_id) OVER (partition by season,news_date,player_id,news_text) as max_news_id,
             news_date,
             CASE WHEN player_id > 0 THEN player_id END as player_id,
             news_text
         FROM (SELECT l.season,
                      l.news_id,
                      l.team_id,
                      to_date(l.news_date,'yyyymmdd') as news_date,
                      COALESCE(nullif(split_part(split_part(news_text, 'player_', 2), '.', 1), '')::integer,
                               nullif(split_part(split_part(news_text, 'player#', 2), '>', 1), '')::integer)     as player_id,
                      regexp_replace(trim(regexp_replace(trim(news_text, '  '),
                                                         '<a href="|../team.team/team_#?[0-9]+|../players/player_#?[0-9]+|.html">+|</a>', '', 'g'),
                                          '"'), '<|:team#?[0-9]+|:player#?[0-9]+|:manager#?[0-9]+|:coach#?[0-9]+|>','','g')                                                                         as news_text
               FROM team_news l
               ) l2) l3
         JOIN team.team t ON l3.team_id = t.team_id
         JOIN league.league l ON l.league_id = t.league_id
         LEFT JOIN player.player as p ON l3.player_id = p.player_id
WHERE news_id = max_news_id
ON CONFLICT (season,team_id,news_date,news_id) DO NOTHING
;

create temporary table team_transactions
(
    transaction_id   integer,
    team_id          integer,
    transaction_date varchar(8),
    transaction_type integer,
    transaction_text text,
    season           integer
);

\copy team_transactions FROM '/Users/brianmcneil/Documents/Personal/ootp_stuff/ootp_sql/csv/temp/team_transactions.csv' DELIMITER ',' CSV HEADER encoding 'ISO-8859-1';

INSERT INTO team.team_transaction (season, team_id,transaction_date, transaction_text, transaction_type_id)
SELECT
   l3.season, l3.team_id,l3.transaction_date, l3.transaction_text, l3.transaction_type_id
FROM (
         SELECT
             l2.season,
             l2.team_id,
             l2.transaction_date,
             l2.transaction_text,
                         CASE
                WHEN lower(transaction_text) LIKE '%traded %' THEN 21
                WHEN lower(transaction_text) LIKE '%retired %' THEN 20
                WHEN lower(transaction_text) LIKE '%becomes %' THEN 22
                WHEN lower(transaction_text) LIKE '%designated %' THEN 6
                WHEN lower(transaction_text) LIKE '%returns from his rehab %' THEN 23
                WHEN lower(transaction_text) LIKE '%was added %' THEN 24
                WHEN lower(transaction_text) LIKE '%has met the vesting criteria %' THEN 25
                WHEN lower(transaction_text) LIKE '%has failed to meet the vesting criteria %' THEN 26
                WHEN lower(transaction_text) LIKE '%leaves %' THEN 27
                WHEN lower(transaction_text) LIKE '%signed %' THEN 3
                WHEN lower(transaction_text) LIKE '%received a 1-year contract through %' THEN 28
                WHEN lower(transaction_text) LIKE '%exercised his contract opt-out%' THEN 29
                WHEN lower(transaction_text) LIKE '%drafted %' THEN 1
                WHEN lower(transaction_text) LIKE '%designated %' THEN 6
                WHEN lower(transaction_text) LIKE '%declines his contract option%' THEN 30
                WHEN lower(transaction_text) LIKE '%retires%' THEN 20
                WHEN lower(transaction_text) LIKE '%added %' THEN 24
                WHEN lower(transaction_text) LIKE '%returns %' THEN 23
                WHEN lower(transaction_text) LIKE '%released %' THEN 2
                WHEN lower(transaction_text) LIKE '%activated %' THEN 5
                WHEN lower(transaction_text) LIKE '%placed %' THEN 4
                WHEN lower(transaction_text) LIKE '%fired %' THEN 8
                WHEN lower(transaction_text) LIKE '%promoted %' THEN 31
                WHEN lower(transaction_text) LIKE '%claimed %' THEN 7
                WHEN lower(transaction_text) LIKE '%received %' THEN 14
                WHEN lower(transaction_text) LIKE '%sent %' THEN 9
                WHEN lower(transaction_text) LIKE '%failed to sign %' THEN 10
                WHEN lower(transaction_text) LIKE '%granted %' THEN 15
                WHEN lower(transaction_text) LIKE '%transferred %' THEN 13
                WHEN lower(transaction_text) LIKE '%appointed %' THEN 12
                WHEN lower(transaction_text) LIKE '%lost %' THEN 11
                WHEN lower(transaction_text) LIKE '%purchased %' THEN 18
                WHEN lower(transaction_text) LIKE '%sold %' THEN 17
                WHEN lower(transaction_text) LIKE '%voided %' THEN 17
                WHEN lower(transaction_text) LIKE '%executed %' THEN 16
                WHEN lower(transaction_text) LIKE '%has decided not to opt out %' THEN 32
                WHEN lower(transaction_text) LIKE '%demoted %' THEN 33
                WHEN lower(transaction_text) LIKE '%optioned %' THEN 34
                WHEN lower(transaction_text) LIKE '%recalled %' THEN 35
                WHEN lower(transaction_text) LIKE '%did not elect for %' THEN 36
                END AS transaction_type_id
         FROM (SELECT l.transaction_id,
                      l.season,
                      l.team_id,
                      to_date(l.transaction_date,'yyyymmdd') as transaction_date,
                      regexp_replace(trim(regexp_replace(trim(transaction_text, '   '),
                                                         '<a href="|../team.team/team_#?[0-9]+|../players/player_#?[0-9]+|../coaches/coach_#?[0-9]+|.html">+|</a>', '', 'g'),
                                          '"'), '<|:team#?[0-9]+|:player#?[0-9]+|:manager#?[0-9]+|:coach#?[0-9]+|>','','g')                                                                         as transaction_text,
                      MIN(l.transaction_id) OVER (PARTITION BY l.season,l.team_id,l.transaction_date,l.transaction_text) as first_trxn
               FROM team_transactions l
                        JOIN team.team t on l.team_id = t.team_id
                        JOIN league.league as ll on t.league_id = ll.league_id and COALESCE(ll.season_year, (SELECT min(season_year) FROM league.league as l4)) = l.season
              )
                  l2
         WHERE l2.transaction_id = l2.first_trxn
     ) l3
EXCEPT SELECT season, team_id,transaction_date, transaction_text, transaction_type_id
       FROM team.team_transaction
ON CONFLICT (season, team_id,transaction_date, transaction_text) DO UPDATE
SET transaction_type_id = excluded.transaction_type_id
    ;

create temporary table team_history
(
    team_id              integer,
    year                 integer,
    league_id            integer,
    sub_league_id        integer,
    division_id          integer,
    name                 text,
    abbr                 text,
    nickname             text,
    best_hitter_id       integer,
    best_pitcher_id      integer,
    best_rookie_id       integer,
    manager_id           integer,
    made_playoffs        integer,
    won_playoffs         integer,
    fired                integer,
    position_in_division integer,
    PRIMARY KEY (team_id, year)
);

\copy team_history FROM '/Users/brianmcneil/Documents/Personal/ootp_stuff/ootp_sql/csv/ootp/team_history.csv' DELIMITER ',' NULL AS 'NULL' CSV HEADER encoding 'UTF-8';

INSERT INTO player.player (player_id)
WITH a AS (SELECT ARRAY[best_hitter_id,best_pitcher_id, best_rookie_id ] as player_id
FROM team_history),
b as (SELECT DISTINCT UNNEST(player_id) as player_id
FROM a)
SELECT b.player_id
from b
ON CONFLICT (player_id) DO NOTHING
;

INSERT INTO team.team_season (team_id, season, best_hitter_id, best_pitcher_id, best_rookie_id, manager_id, made_playoffs_status, won_playoffs_status, fired_status, t_standing_position, league_id, sub_league_id, division_id, name_text, name_abbr, nickname)
SELECT
team_id,
year,
CASE WHEN best_hitter_id != 0 THEN th.best_hitter_id END,
CASE WHEN best_pitcher_id != 0 THEN th.best_pitcher_id END,
CASE WHEN best_rookie_id != 0 THEN th.best_rookie_id END,
CASE WHEN manager_id != 0 ThEN th.manager_id END,
made_playoffs::boolean,
won_playoffs::boolean,
fired::boolean,
position_in_division,
league_id,
sub_league_id,
division_id,
name,
abbr,
nickname
FROM team_history th
EXCEPT SELECT team_id, season, best_hitter_id, best_pitcher_id, best_rookie_id, manager_id, made_playoffs_status, won_playoffs_status, fired_status, t_standing_position, league_id, sub_league_id, division_id, name_text, name_abbr, nickname
FROM team.team_season
ON CONFLICT (team_id, season) DO UPDATE
SET
    best_hitter_id = EXCLUDED.best_hitter_id,
    best_pitcher_id = EXCLUDED.best_pitcher_id,
    best_rookie_id = EXCLUDED.best_rookie_id,
    manager_id = EXCLUDED.manager_id,
    made_playoffs_status = EXCLUDED.made_playoffs_status,
    won_playoffs_status = EXCLUDED.won_playoffs_status,
    fired_status = EXCLUDED.fired_status,
    t_standing_position = EXCLUDED.t_standing_position,
    league_id = excluded.league_id,
    sub_league_id = excluded.sub_league_id,
    division_id = excluded.division_id,
    name_text = excluded.name_text,
    name_abbr = excluded.name_abbr,
    nickname = excluded.nickname
;

TRUNCATE team.team_affiliation;
\copy team.team_affiliation FROM '/Users/brianmcneil/Documents/Personal/ootp_stuff/ootp_sql/csv/ootp/team_affiliations.csv' DELIMITER ',' NULL AS 'NULL' CSV HEADER encoding 'UTF-8';

truncate team.team_financial;
\copy team.team_financial FROM '/Users/brianmcneil/Documents/Personal/ootp_stuff/ootp_sql/csv/ootp/team_financials.csv' DELIMITER ',' NULL AS 'NULL' CSV HEADER encoding 'UTF-8';

truncate team.team_financial_last;
\copy team.team_financial_last FROM '/Users/brianmcneil/Documents/Personal/ootp_stuff/ootp_sql/csv/ootp/team_last_financials.csv' DELIMITER ',' NULL AS 'NULL' CSV HEADER encoding 'UTF-8';

truncate team.team_league;
\copy team.team_league FROM '/Users/brianmcneil/Documents/Personal/ootp_stuff/ootp_sql/csv/ootp/team_relations.csv' DELIMITER ',' NULL AS 'NULL' CSV HEADER encoding 'UTF-8';



