WITH EntityStats AS(
    SELECT
        e.entity_id,

        COUNT(ue.event_id) AS total_battles,
        COUNT(CASE WHEN ue.is_winner = true THEN 1 END) AS total_wins,
        COUNT(CASE WHEN ue.is_winner = false THEN 1 END) AS total_losses,

        COUNT(CASE WHEN te.code = 'underground' THEN 1 END) AS pve_battles,
        COUNT(CASE WHEN te.code = 'underground' AND ue.is_winner = true THEN 1 END) AS pve_wins,
        COUNT(CASE WHEN te.code = 'underground' AND ue.is_winner = false THEN 1 END) AS pve_losses,

        COUNT(CASE WHEN te.code = 'raid' THEN 1 END) AS raid_battles,
        COUNT(CASE WHEN te.code = 'raid' AND ue.is_winner = true THEN 1 END) AS raid_wins,
        COUNT(CASE WHEN te.code = 'raid' AND ue.is_winner = false THEN 1 END) AS raid_losses,

        COUNT(CASE WHEN te.code = 'field_fight' THEN 1 END) AS pvp_battles,
        COUNT(CASE WHEN te.code = 'field_fight' AND ue.is_winner = true THEN 1 END) AS pvp_wins,
        COUNT(CASE WHEN te.code = 'field_fight' AND ue.is_winner = false THEN 1 END) AS pvp_losses


    FROM entity e
    LEFT JOIN user_event ue ON e.entity_id = ue.entity_id
    LEFT JOIN event ev ON ue.event_id = ev.event_id
    LEFT JOIN type_event te ON ev.event_type_id = te.event_type_id
    WHERE e.users_id = (SELECT users_id FROM users WHERE nickname ='fedor_1993' LIMIT 1)
    GROUP BY e.entity_id
)
SELECT
    u.nickname AS user_nickname,
    e.name AS name_entity,
    u.date_create_account AS create_account,
    s.name AS server_name,
    r.short_name AS region_name,
    race.name AS race_name,
    fr.name AS fraction_name,

    es.total_battles AS all_battle,
    es.total_wins AS all_win,
    es.total_losses AS aLl_losses,
    ROUND((es.total_wins::numeric/NULLIF(es.total_battles,0))*100,1) AS "percent %",

    es.pve_battles AS all_battle_pve,
    es.pve_wins AS all_win_pve,
    es.pve_losses AS all_losses_pve,
    ROUND((es.pve_wins::numeric/NULLIF(es.pve_battles,0))*100,1) AS "percent %pve",

    es.raid_battles AS all_battle_raid,
    es.raid_wins AS all_win_raid,
    es.raid_losses AS all_losses_raid,
    ROUND((es.raid_wins::numeric/NULLIF(es.raid_battles,0))*100,1) AS "percent %raid",

    es.pvp_battles AS all_battle_pvp,
    es.pvp_wins AS all_win_pvp,
    es.pvp_losses AS all_losses_pvp,
    ROUND((es.pvp_wins::numeric/NULLIF(es.pvp_battles,0))*100,1) AS "percent %pvp"

FROM entity e
JOIN EntityStats es ON e.entity_id = es.entity_id
JOIN users u ON e.users_id = u.users_id
JOIN server s ON e.server_id = s.server_id
JOIN region r ON s.region_id = r.region_id
JOIN race ON e.race_id = race.race_id
JOIN fraction fr ON race.fraction_id = fr.fraction_id;


select COUNT(entity.entity_id),users.nickname FROM entity JOIN users ON entity.users_id = users.users_id  GROUP BY users.nickname;


