CREATE EXTENSION IF NOT EXISTS tablefunc;

WITH ServerStats AS (
    SELECT
        s.server_id AS id_server,
        s.name AS server_name,
        r.full_name AS region_fullname,
        (SELECT COUNT(DISTINCT ent.entity_id) FROM entity ent JOIN user_event ue ON ue.entity_id = ent.entity_id JOIN event ev ON ev.event_id = ue.event_id WHERE ent.server_id = s.server_id AND EXTRACT(YEAR FROM ev.time_start)= 2025) AS total_entity,
        (SELECT COUNT(event_id) FROM event ev WHERE ev.server_id = s.server_id AND EXTRACT(YEAR FROM ev.time_start) = 2025) AS total_battles
    FROM server s
    JOIN region r ON s.region_id = r.region_id
    LEFT JOIN entity ent ON ent.server_id = s.server_id
    GROUP BY s.server_id, s.name, r.full_name
)
SELECT
    ss.server_name AS "Название_сервера",
    ss.id_server AS "ID_сервера",
    ss.region_fullname AS "Регион",
    ss.total_entity AS "Всего персонажей",
    ss.total_battles AS "Всего боев",

    ROUND(COALESCE(ct."Пн_00_03", 0),3) AS "Пн_00_03", ROUND(COALESCE(ct."Пн_03_06", 0),3) AS "Пн_03_06", ROUND(COALESCE(ct."Пн_06_09", 0),3) AS "Пн_06_09", ROUND(COALESCE(ct."Пн_09_12", 0),3) AS "Пн_09_12",
    ROUND(COALESCE(ct."Пн_12_15", 0),3) AS "Пн_12_15", ROUND(COALESCE(ct."Пн_15_18", 0),3) AS "Пн_15_18", ROUND(COALESCE(ct."Пн_18_21", 0),3) AS "Пн_18_21", ROUND(COALESCE(ct."Пн_21_24", 0),3) AS "Пн_21_24",
    ROUND(COALESCE(ct."Вт_00_03", 0),3) AS "Вт_00_03", ROUND(COALESCE(ct."Вт_03_06", 0),3) AS "Вт_03_06", ROUND(COALESCE(ct."Вт_06_09", 0),3) AS "Вт_06_09", ROUND(COALESCE(ct."Вт_09_12", 0),3) AS "Вт_09_12",
    ROUND(COALESCE(ct."Вт_12_15", 0),3) AS "Вт_12_15", ROUND(COALESCE(ct."Вт_15_18", 0),3) AS "Вт_15_18", ROUND(COALESCE(ct."Вт_18_21", 0),3) AS "Вт_18_21", ROUND(COALESCE(ct."Вт_21_24", 0),3) AS "Вт_21_24",
    ROUND(COALESCE(ct."Ср_00_03", 0),3) AS "Ср_00_03", ROUND(COALESCE(ct."Ср_03_06", 0),3) AS "Ср_03_06", ROUND(COALESCE(ct."Ср_06_09", 0),3) AS "Ср_06_09", ROUND(COALESCE(ct."Ср_09_12", 0),3) AS "Ср_09_12",
    ROUND(COALESCE(ct."Ср_12_15", 0),3) AS "Ср_12_15", ROUND(COALESCE(ct."Ср_15_18", 0),3) AS "Ср_15_18", ROUND(COALESCE(ct."Ср_18_21", 0),3) AS "Ср_18_21", ROUND(COALESCE(ct."Ср_21_24", 0),3) AS "Ср_21_24",
    ROUND(COALESCE(ct."Чт_00_03", 0),3) AS "Чт_00_03", ROUND(COALESCE(ct."Чт_03_06", 0),3) AS "Чт_03_06", ROUND(COALESCE(ct."Чт_06_09", 0),3) AS "Чт_06_09", ROUND(COALESCE(ct."Чт_09_12", 0),3) AS "Чт_09_12",
    ROUND(COALESCE(ct."Чт_12_15", 0),3) AS "Чт_12_15", ROUND(COALESCE(ct."Чт_15_18", 0),3) AS "Чт_15_18", ROUND(COALESCE(ct."Чт_18_21", 0),3) AS "Чт_18_21", ROUND(COALESCE(ct."Чт_21_24", 0),3) AS "Чт_21_24",
    ROUND(COALESCE(ct."Пт_00_03", 0),3) AS "Пт_00_03", ROUND(COALESCE(ct."Пт_03_06", 0),3) AS "Пт_03_06", ROUND(COALESCE(ct."Пт_06_09", 0),3) AS "Пт_06_09", ROUND(COALESCE(ct."Пт_09_12", 0),3) AS "Пт_09_12",
    ROUND(COALESCE(ct."Пт_12_15", 0),3) AS "Пт_12_15", ROUND(COALESCE(ct."Пт_15_18", 0),3) AS "Пт_15_18", ROUND(COALESCE(ct."Пт_18_21", 0),3) AS "Пт_18_21", ROUND(COALESCE(ct."Пт_21_24", 0),3) AS "Пт_21_24",
    ROUND(COALESCE(ct."Сб_00_03", 0),3) AS "Сб_00_03", ROUND(COALESCE(ct."Сб_03_06", 0),3) AS "Сб_03_06", ROUND(COALESCE(ct."Сб_06_09", 0),3) AS "Сб_06_09", ROUND(COALESCE(ct."Сб_09_12", 0),3) AS "Сб_09_12",
    ROUND(COALESCE(ct."Сб_12_15", 0),3) AS "Сб_12_15", ROUND(COALESCE(ct."Сб_15_18", 0),3) AS "Сб_15_18", ROUND(COALESCE(ct."Сб_18_21", 0),3) AS "Сб_18_21", ROUND(COALESCE(ct."Сб_21_24", 0),3) AS "Сб_21_24",
    ROUND(COALESCE(ct."Вс_00_03", 0),3) AS "Вс_00_03", ROUND(COALESCE(ct."Вс_03_06", 0),3) AS "Вс_03_06", ROUND(COALESCE(ct."Вс_06_09", 0),3) AS "Вс_06_09", ROUND(COALESCE(ct."Вс_09_12", 0),3) AS "Вс_09_12",
    ROUND(COALESCE(ct."Вс_12_15", 0),3) AS "Вс_12_15", ROUND(COALESCE(ct."Вс_15_18", 0),3) AS "Вс_15_18", ROUND(COALESCE(ct."Вс_18_21", 0),3) AS "Вс_18_21", ROUND(COALESCE(ct."Вс_21_24", 0),3) AS "Вс_21_24"

FROM ServerStats ss
LEFT JOIN crosstab(
    $crosstab$
    SELECT
        server_id,
        EXTRACT(ISODOW FROM time_start)::text || '_' || FLOOR(EXTRACT(HOUR FROM time_start) / 3)::text AS slot_name,
        COUNT(event_id)::numeric / 52.14 AS avg_battles
    FROM event
    WHERE EXTRACT(YEAR FROM time_start) = 2025 AND time_start IS NOT NULL
    GROUP BY server_id, slot_name
    ORDER BY server_id, slot_name
    $crosstab$,
    $crosstab$
    SELECT unnest(ARRAY[
        '1_0','1_1','1_2','1_3','1_4','1_5','1_6','1_7',
        '2_0','2_1','2_2','2_3','2_4','2_5','2_6','2_7',
        '3_0','3_1','3_2','3_3','3_4','3_5','3_6','3_7',
        '4_0','4_1','4_2','4_3','4_4','4_5','4_6','4_7',
        '5_0','5_1','5_2','5_3','5_4','5_5','5_6','5_7',
        '6_0','6_1','6_2','6_3','6_4','6_5','6_6','6_7',
        '7_0','7_1','7_2','7_3','7_4','7_5','7_6','7_7'
    ])
    $crosstab$
) AS ct(
    server_id uuid,
    "Пн_00_03" numeric, "Пн_03_06" numeric, "Пн_06_09" numeric, "Пн_09_12" numeric, "Пн_12_15" numeric, "Пн_15_18" numeric, "Пн_18_21" numeric, "Пн_21_24" numeric,
    "Вт_00_03" numeric, "Вт_03_06" numeric, "Вт_06_09" numeric, "Вт_09_12" numeric, "Вт_12_15" numeric, "Вт_15_18" numeric, "Вт_18_21" numeric, "Вт_21_24" numeric,
    "Ср_00_03" numeric, "Ср_03_06" numeric, "Ср_06_09" numeric, "Ср_09_12" numeric, "Ср_12_15" numeric, "Ср_15_18" numeric, "Ср_18_21" numeric, "Ср_21_24" numeric,
    "Чт_00_03" numeric, "Чт_03_06" numeric, "Чт_06_09" numeric, "Чт_09_12" numeric, "Чт_12_15" numeric, "Чт_15_18" numeric, "Чт_18_21" numeric, "Чт_21_24" numeric,
    "Пт_00_03" numeric, "Пт_03_06" numeric, "Пт_06_09" numeric, "Пт_09_12" numeric, "Пт_12_15" numeric, "Пт_15_18" numeric, "Пт_18_21" numeric, "Пт_21_24" numeric,
    "Сб_00_03" numeric, "Сб_03_06" numeric, "Сб_06_09" numeric, "Сб_09_12" numeric, "Сб_12_15" numeric, "Сб_15_18" numeric, "Сб_18_21" numeric, "Сб_21_24" numeric,
    "Вс_00_03" numeric, "Вс_03_06" numeric, "Вс_06_09" numeric, "Вс_09_12" numeric, "Вс_12_15" numeric, "Вс_15_18" numeric, "Вс_18_21" numeric, "Вс_21_24" numeric
) ON ss.id_server = ct.server_id
ORDER BY ss.server_name;

