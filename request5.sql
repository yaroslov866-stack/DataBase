with ServerStats as(
    select
        s.server_id,
        r.full_name as region_name,
        count(e.entity_id) as total_players
    from server as s
    join region as r on r.region_id = s.region_id
    left join entity as e on e.server_id = s.server_id
    group by s.server_id,r.full_name
)
select
    ss.server_id as "Id server",
    ss.region_name as "name region",
    ss.total_players as "total players",
    round(coalesce(ct.race_1,0)/nullif(ss.total_players,0)*100,2) as "Высшие эльфы",
    round(coalesce(ct.race_2,0)/nullif(ss.total_players,0)*100,2) as "Зеленокожие орки",
    round(coalesce(ct.race_3,0)/nullif(ss.total_players,0)*100,2) as "Кровавые орки",
    round(coalesce(ct.race_4,0)/nullif(ss.total_players,0)*100,2) as "Лесные эльфы",
    round(coalesce(ct.race_5,0)/nullif(ss.total_players,0)*100,2) as "Лунные эльфы",
    round(coalesce(ct.race_6,0)/nullif(ss.total_players,0)*100,2) as "Пепельные орки",
    round(coalesce(ct.race_7,0)/nullif(ss.total_players,0)*100,2) as "Пещерные орки",
    round(coalesce(ct.race_8,0)/nullif(ss.total_players,0)*100,2) as "Темные эльфы"

from ServerStats as ss
left join crosstab(
        $crosstab$
        select
            e.server_id,
            r.name as race_name,
            count(e.entity_id)::numeric AS percent
        from entity as e
        join race as r on e.race_id = r.race_id
        group by e.server_id,r.name
        order by e.server_id,r.name
        $crosstab$

) as ct(
    server_id uuid,
    race_1 numeric,
    race_2 numeric,
    race_3 numeric,
    race_4 numeric,
    race_5 numeric,
    race_6 numeric,
    race_7 numeric,
    race_8 numeric
) on ss.server_id = ct.server_id;



