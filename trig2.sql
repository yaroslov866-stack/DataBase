create or replace function trig_check_pvp()
returns trigger
language plpgsql
as $$
declare
    v_event_id uuid;
    v_avg1 numeric;
    v_avg2 numeric;
begin
    for v_event_id in
        select
            distinct n.event_id
        from new_rows as n
        join event as e on e.event_id = n.event_id
        join type_event as te on te.event_type_id = e.event_type_id
        where te.code = 'field_fight' and n.team_id = 2
    loop
        with mem as(
            select
                entity_id,
                team_id
            from user_event
            where event_id = v_event_id
        ),
        history as(
            select
                ue.entity_id,
                ue.is_winner
            from user_event as ue
            join event as e on e.event_id = ue.event_id
            join type_event as te on te.event_type_id = e.event_type_id
            where te.code='field_fight' and e.status = 'finished' and ue.event_id <> v_event_id
        ),
        rates as(
            select
                m.team_id,
                m.entity_id,
                coalesce(100.0 * count(h.entity_id)filter(where h.is_winner)/nullif(count(h.entity_id),0),0) as pct
            from mem as m
            left join history as h on h.entity_id = m.entity_id
            group by m.team_id, m.entity_id
        )
        select
            avg(pct)filter (where team_id = 1),
            avg(pct)filter (where team_id = 2)
        into v_avg1,v_avg2
        from rates;

        if v_avg1 is null then
            raise exception 'Not found first team';
        end if;

        if abs(v_avg1-v_avg2) >= 5 then
            raise exception 'Средний процент различается %',round(abs(v_avg1-v_avg2),2);
        end if;


    end loop;
    return null;
end;
$$;

create trigger check_pvp
after insert on user_event
referencing new table as new_rows
for each statement
    execute function trig_check_pvp();
    
drop trigger check_pvp on user_event;
--создал 10 юзеров
insert into users(email, nickname, region_id, users_type_id, fio_user, password_hash)
select 'pvp' || g || n || '@test.ru', 'u_pvp' || g || n,
       (select region_id from region where short_name = 'RU'),
       (select users_type_id from users_type where cod = 'USR'),
       'Тест', 'h'
from unnest(array['A', 'B', 'D', 'E', 'F']) as g,
     generate_series(1, 2) as n;
-- для каждого юзера поперсонажу
insert into entity(name, users_id, server_id, race_id, class_id, image)
select replace(u.nickname, 'u_', ''),
       u.users_id,
       (select server_id from server where name = 'RU1'),
       (select race_id from race limit 1),
       (select class_id from class limit 1),
       'img'
from users u
where u.nickname like 'u_pvp%';

-- создал 20 ивентов
insert into event(event_type_id, server_id, status, time_start, time_end,
                  min_level, max_level, map, user_id_created)
select (select event_type_id from type_event where code = 'field_fight'),
       (select server_id from server where name = 'RU1'),
       'finished', now() - interval '1 day', now(),
       0, 10, 'hist_' || g,
       (select users_id from users where nickname = 'u_pvpA1')
from generate_series(1, 20) as g;


--история боев для созданных персонажей
insert into user_event(event_id, entity_id, role_id, team_id, is_winner)
select ev.event_id, en.entity_id, c.role_id, 1,
       substr(ev.map, 6)::int <= case en.name
           when 'pvpD1' then 16 when 'pvpD2' then 16
           when 'pvpE1' then 11 when 'pvpE2' then 11
           when 'pvpF2' then 11
           else 10
       end
from event ev
cross join entity en
join class c on c.class_id = en.class_id
where ev.map like 'hist_%'
  and en.name like 'pvp%';


select en.name,
       round(100.0 * count(*) filter (where ue.is_winner) / count(*), 1) as win_pct
from user_event ue
join entity en on en.entity_id = ue.entity_id
join event ev  on ev.event_id = ue.event_id
where ev.status = 'finished'
group by en.name
order by en.name;
--создал ивенты 5 штук
insert into event(event_type_id, server_id, min_level, max_level, map, user_id_created)
select (select event_type_id from type_event where code = 'field_fight'),
       (select server_id from server where name = 'RU1'),
       0, 10, m,
       (select users_id from users where nickname = 'u_pvpA1')
from unnest(array['test_B', 'test_F', 'test_D', 'test_E', 'test_noteam1']) as m;
--проверка на другой карте где,разница винрейта 30
insert into event(event_type_id, server_id, min_level, max_level, map, user_id_created)
values ((select event_type_id from type_event where code = 'underground'),
        (select server_id from server where name = 'RU1'),
        0, 10, 'test_ug',
        (select users_id from users where nickname = 'u_pvpA1'));

--в пять ивентов запихиваем всех игроков 1 команды
insert into user_event(event_id, entity_id, role_id, team_id)
select ev.event_id, en.entity_id, c.role_id, 1
from event ev
cross join entity en
join class c on c.class_id = en.class_id
where ev.map in ('test_B', 'test_F', 'test_D', 'test_E', 'test_ug')
  and en.name like 'pvpA%';


insert into user_event(event_id, entity_id, role_id, team_id)
select ev.event_id, en.entity_id, c.role_id, 2
from event ev, entity en, class c
where c.class_id = en.class_id and ev.map = 'test_B' and en.name like 'pvpB%';

select ev.event_id, en.entity_id, c.role_id, 2
from event ev, entity en, class c
where c.class_id = en.class_id and ev.map = 'test_B' and en.name like 'pvpB%';



insert into user_event(event_id, entity_id, role_id, team_id)
select ev.event_id, en.entity_id, c.role_id, 2
from event ev, entity en, class c
where c.class_id = en.class_id and ev.map = 'test_D' and en.name like 'pvpD%';

select ev.event_id, en.entity_id, c.role_id, 2
from event ev, entity en, class c
where c.class_id = en.class_id and ev.map = 'test_D' and en.name like 'pvpD%';


insert into user_event(event_id, entity_id, role_id, team_id)
select ev.event_id, en.entity_id, c.role_id, 2
from event ev, entity en, class c
where c.class_id = en.class_id and ev.map = 'test_E' and en.name like 'pvpE%';

insert into user_event(event_id, entity_id, role_id, team_id)
select ev.event_id, en.entity_id, c.role_id, 2
from event ev, entity en, class c
where c.class_id = en.class_id and ev.map = 'test_noteam1' and en.name like 'pvpB%';

insert into user_event(event_id, entity_id, role_id, team_id)
select ev.event_id, en.entity_id, c.role_id, 2
from event ev, entity en, class c
where c.class_id = en.class_id and ev.map = 'test_ug' and en.name like 'pvpD%';


select ev.map, ue.team_id, count(*) as players
from event ev
left join user_event ue on ue.event_id = ev.event_id
where ev.map like 'test_%'
group by ev.map, ue.team_id
order by ev.map, ue.team_id;


delete from event
where map like 'hist_%' or map like 'test_%';

delete from users
where nickname like 'u_pvp%' or nickname like 'trg_user%';