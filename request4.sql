with EndFightPlayer as(
    select
        ue.event_id,
        ue.team_id,
        ue.entity_id,
        r.name as race_name,
        ue.health,
        ue.kills_count,
        ue.is_winner
    from user_event as ue
    join entity as ent on ent.entity_id = ue.entity_id
    join race as r on r.race_id = ent.race_id
    join event as e on e.event_id=ue.event_id
    where e.status = 'finished'

),
Pairs as(
    select
        p1.event_id,
        p1.race_name as race1,
        p2.race_name as race2,
        p1.kills_count as kills1,
        p2.kills_count as kills2,
        p1.health as health1,
        p2.health as health2,
        p1.is_winner
    from EndFightPlayer as p1
   left join EndFightPlayer as p2 on p2.event_id = p1.event_id and p2.team_id = p1.team_id
    and p1.entity_id<p2.entity_id

    where p1.entity_id<p2.entity_id
),
EventRaceStats as(
    select
        event_id,
        race1,
        race2,
        max(is_winner::int) as is_win,
        sum(kills1+kills2) as total_kills,
        sum(case when health1<= 0 then 1 else 0 end)+sum(case when health2<= 0 then 1 else 0 end) as total_dead,
        max(case when health1>0 then 1 else 0 end) as race1_live,
        max(case when health2>0 then 1 else 0 end) as race2_live
    from Pairs
    group by event_id, race1, race2
)
select
    race1 as "Раса 1",
    race2 as "Раса 2",
    count(event_id) as "Число боёв",
    round(avg(is_win)*100,2) as "Процент побед",
    sum(total_kills) as "Убито",
    sum(total_dead) as "Собственных смертей",
    round(avg(race1_live)*100,2) as "Выживаемость расы 1%",
    round(avg(race2_live)*100,2) as "Выживаемость расы 2%"

from EventRaceStats
group by race1,race2
order by "Процент побед" DESC,"Число боёв" DESC;