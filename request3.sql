WITH PlayersWinRates AS(
    SELECT
        ue.entity_id,
        e.event_type_id,
        COALESCE((SUM(CASE WHEN ue.is_winner THEN 1 ELSE 0 END) * 100.0 / NULLIF(COUNT(*), 0)),0) AS win_rate
    FROM user_event ue
    JOIN  event e on ue.event_id = e.event_id
    GROUP BY ue.entity_id,e.event_type_id
),
EventUser AS(
    SELECT
        ue.event_id,
        string_agg(CASE WHEN ue.team_id =1 THEN e.name END,', ') AS team1_names,
        string_agg(CASE WHEN ue.team_id =2 THEN e.name END,', ') AS team2_names,
        COUNT(CASE WHEN ue.team_id = 1 and ue.health >0 THEN 1 END) AS team1_alive,
        COUNT(CASE WHEN ue.team_id = 2 and ue.health >0 THEN 1 END) AS team2_alive
    FROM user_event ue
    JOIN entity e on ue.entity_id = e.entity_id
    GROUP BY ue.event_id
),
BossUser AS (
    SELECT
        be.event_id,
        string_agg(b.name,', ') as boss_names
    FROM boss_event be
    JOIN boss b on be.boss_id = b.boss_id
    GROUP BY be.event_id
),
QountData AS(
    SELECT
        ue.event_id,
        SUM(CASE WHEN ue.team_id = 1 and ue.health >0 THEN pwr.win_rate ELSE 0 END) AS team1_win_sum,
        SUM(CASE WHEN ue.team_id = 2 and ue.health >0 THEN pwr.win_rate ELSE 0 END) AS team2_win_sum,
        SUM(CASE WHEN ue.health >0 THEN pwr.win_rate ELSE 0 END) AS total_win_sum
    FROM user_event ue
    JOIN event e on e.event_id = ue.event_id
    JOIN PlayersWinRates pwr on pwr.entity_id = ue.entity_id and e.event_type_id = pwr.event_type_id
    where e.status = 'in_progress' and ue.health >0
    GROUP BY ue.event_id
)
SELECT
    e.event_id as "ID боя",
    e.time_start as "Время и дата начала",
    to_char(age(now(),e.time_start),'MM "мес." DD "д." HH24 "ч." MI "мин."') AS "Длительность",
    te.name as "Тип ивента",
    COALESCE(evus.team1_names,'Not data') as "Список участников 1 команды",
    concat_ws(', ',NULLIF(evus.team2_names,''),NULLIF(bu.boss_names,'')) as "Список участников или боссов 2 команды",
    COALESCE(evus.team1_alive,0) as "Живых участников 1 команды",
    COALESCE(evus.team2_alive,0) as "Живых участников 2 команды",
    CASE WHEN qd.total_win_sum IS NULL OR qd.total_win_sum = 0 THEN 'не определено' ELSE ROUND((qd.team1_win_sum/qd.total_win_sum)*100,2)::text || '%' END AS "Прогноз на победу команды 1",
    CASE WHEN qd.total_win_sum IS NULL OR qd.total_win_sum = 0 THEN 'не определено' ELSE ROUND((qd.team2_win_sum/qd.total_win_sum)*100,2)::text || '%' END AS "Прогноз на победу команды 2"
FROM event e
JOIN type_event te on e.event_type_id = te.event_type_id
LEFT JOIN  EventUser evus on evus.event_id = e.event_id
LEFT JOIN BossUser bu on bu.event_id = e.event_id
LEFT JOIN  QountData qd on qd.event_id = e.event_id
WHERE e.status = 'in_progress'
ORDER BY e.time_start DESC;

