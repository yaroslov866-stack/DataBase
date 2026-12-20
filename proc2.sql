create or replace procedure create_event(
    p_name1 varchar,
    p_name2 varchar,
    p_name3 varchar,
    p_name4 varchar,
    p_name5 varchar
)
language plpgsql
as $$
declare
    v_name varchar[]:= array[p_name1,p_name2,p_name3,p_name4,p_name5];
    v_distinct int;
    v_cnt int;
    v_servers int;
    v_users int;
    v_min int;
    v_max int;
    v_difficulty int;
    v_banned int;
    v_server uuid;
    v_creator uuid;
    v_type_id uuid;
    v_event_id uuid;
    v_map text;
    v_maps text[]:=array['UndergroundNEW','NewEra','FireWorld','Mars','SuperStar'];
begin
    select count(distinct n) into v_distinct
    from unnest(v_name) as n
    where n is not null ;

    if v_distinct <> 5 then
        raise exception 'Not find 5 entity';
    end if;

    select count(*),count(distinct server_id),count(distinct users_id),min(level),max(level),count(*) filter (where ban)
    into v_cnt,v_servers,v_users,v_min,v_max,v_banned
    from entity
    where name = any(v_name);

    if v_cnt <> 5 then
        raise exception 'не все персонажи есть найдено %',v_cnt;
    end if;
    if v_servers <> 1 then
        raise exception 'Персонажи должны быть с одного сервера';
    end if;
    if v_max - v_min > 5 then
        raise exception 'Разброс уровней % больше 5', v_max - v_min;
    end if;
    if v_banned > 0 then
        raise exception 'Среди персонажей есть забаненные';
    end if;
    if v_users <> 5 then
        raise exception 'Персонажи должны принадлежать пяти разным пользователям';
    end if;

    select server_id,users_id
    into v_server,v_creator
    from entity
    where name = any(v_name)
    order by array_position(v_name,name)
    limit 1;

    select event_type_id
    into v_type_id
    from type_event where code='underground';
    if not found then
        raise exception 'Не найден такой тип ивента';
    end if;

    v_map := v_maps[1+floor(random()*array_length(v_maps,1))::int];
    v_difficulty := 1 + floor(random() * 5)::int;


    insert into event(event_type_id,server_id,time_start,difficulty,min_level,max_level,map,user_id_created)
    values(v_type_id,v_server,now(),v_difficulty,v_min,v_max,v_map,v_creator)
    returning event_id into v_event_id;

    insert into boss_event(event_id,boss_id,boss)
    select v_event_id,b.boss_id,b.name
    from boss as b
    order by random()
    limit 3;

    insert into user_event(event_id,entity_id,role_id,team_id)
    select v_event_id,e.entity_id,c.role_id,1
    from entity as e
    join class as c on c.class_id = e.class_id
    where e.name = any(v_name);

    raise notice 'Event created id - %',v_event_id;
end;

$$;

insert into users (email, nickname, region_id, users_type_id, fio_user, password_hash)
select 't_user' || g || '@test.ru',
       't_user' || g,
       (select region_id from region where short_name = 'RU'),
       (select users_type_id from users_type where cod = 'USR'),
       'Тест', 'h'
from generate_series(1, 5) as g;

insert into entity (name, users_id, server_id, race_id, class_id, image, level, ban)
select 't_char' || g,
       u.users_id,
       (select server_id from server where name = 'RU1'),
       (select race_id  from race  limit 1),
       (select class_id from class limit 1),
       'img', 10, false
from generate_series(1, 5) as g
join users u on u.nickname = 't_user' || g;


begin;
call create_event('t_char1','t_char2','t_char3','t_char4','t_char5');
select e.min_level, e.max_level, e.map, e.difficulty,
       (select count(*) from boss_event b where b.event_id = e.event_id) as bosses,
       (select count(*) from user_event u where u.event_id = e.event_id) as members
from event e
where e.user_id_created = (select users_id from users where nickname = 't_user1');
rollback;


begin;
call create_event('t_char1','t_char1','t_char3','t_char4','t_char5');
rollback;


begin;
call create_event('t_char1','t_char2','t_char3','t_char4', null);
rollback;


begin;
call create_event('t_char1','t_char2','t_char3','t_char4','no_such_char');
rollback;


begin;
update entity set server_id = (select server_id from server where name = 'BE1')
where name = 't_char5';
call create_event('t_char1','t_char2','t_char3','t_char4','t_char5');
rollback;


begin;
update entity set level = 16 where name = 't_char5';
call create_event('t_char1','t_char2','t_char3','t_char4','t_char5');
rollback;


begin;
update entity set level = 15 where name = 't_char5';
call create_event('t_char1','t_char2','t_char3','t_char4','t_char5');
select e.min_level, e.max_level
from event e
where e.user_id_created = (select users_id from users where nickname = 't_user1');
rollback;


begin;
update entity set ban = true, reason_ban = 'test ban' where name = 't_char5';
call create_event('t_char1','t_char2','t_char3','t_char4','t_char5');
rollback;


begin;
update entity set users_id = (select users_id from users where nickname = 't_user1')
where name = 't_char5';
call create_event('t_char1','t_char2','t_char3','t_char4','t_char5');
rollback;

delete from entity where name     like 't\_char%';
delete from users  where nickname like 't\_user%';