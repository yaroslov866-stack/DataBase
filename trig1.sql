create or replace function trig_check_lim()
returns trigger
language plpgsql
as $$
declare
    v_total int;
    v_on_server int;
begin
    select
        count(*),
        count(*) filter(where server_id = new.server_id)
    into v_total,v_on_server
    from entity
    where users_id = new.users_id;

    if v_total >= 10 then
        raise exception 'Слишком много персонажей';
    end if;

    if v_on_server >= 3 then
        raise exception 'У игрока много персонажей на сервере одном';
    end if;

    return new;
end;
$$;
create trigger check_lim
    before insert on entity
    for each row
        execute function trig_check_lim();


insert into users(email, nickname, region_id, users_type_id, fio_user, password_hash)
select n || '@test.ru',
       n,
       (select region_id from region where short_name = 'RU'),
       (select users_type_id from users_type where cod = 'USR'),
       'Тест',
       'h'
from unnest(array ['trg_user1', 'trg_user2']) as n;


insert into entity(name, users_id, server_id, race_id, class_id, image)
select 'trgA' || g,
       (select users_id from users where nickname = 'trg_user1'),
       (select server_id from server where name = 'RU1'),
       (select race_id from race limit 1),
       (select class_id from class limit 1),
       'img'
from generate_series(1, 3) as g;


insert into entity(name, users_id, server_id, race_id, class_id, image)
values ('trgA4',
        (select users_id from users where nickname = 'trg_user1'),
        (select server_id from server where name = 'RU1'),
        (select race_id from race limit 1),
        (select class_id from class limit 1),
        'img');





insert into entity(name, users_id, server_id, race_id, class_id, image)
values
    ('trgB1',
        (select users_id from users where nickname = 'trg_user1'),
        (select server_id from server where name = 'RU2'),
        (select race_id from race limit 1),
        (select class_id from class limit 1),
        'img'
    ),
    ('trgB2',
        (select users_id from users where nickname = 'trg_user1'),
        (select server_id from server where name = 'RU2'),
        (select race_id from race limit 1),
        (select class_id from class limit 1),
        'img'
    ),
    ('trgB3',
        (select users_id from users where nickname = 'trg_user1'),
        (select server_id from server where name = 'RU2'),
        (select race_id from race limit 1),
        (select class_id from class limit 1),
        'img'
    );
insert into entity(name, users_id, server_id, race_id, class_id, image)
values
    ('trgC1',
        (select users_id from users where nickname = 'trg_user1'),
        (select server_id from server where name = 'RU3'),
        (select race_id from race limit 1),
        (select class_id from class limit 1),
        'img'
    ),
    ('trgC2',
        (select users_id from users where nickname = 'trg_user1'),
        (select server_id from server where name = 'RU3'),
        (select race_id from race limit 1),
        (select class_id from class limit 1),
        'img'
    ),
    ('trgC3',
        (select users_id from users where nickname = 'trg_user1'),
        (select server_id from server where name = 'RU3'),
        (select race_id from race limit 1),
        (select class_id from class limit 1),
        'img'
    );
insert into entity(entity.name, entity.users_id, entity.server_id, entity.race_id, entity.class_id, entity.image)
values
    ('trgD1',
        (select users_id from users where users.nickname = 'trg_user1'),
        (select server_id from server where name = 'BE1'),
        (select race_id from race limit 1),
        (select class_id from class limit 1),
        'img'
    );


insert into entity(name, users_id, server_id, race_id, class_id, image)
values ('trgE1',
        (select users_id from users where nickname = 'trg_user1'),
        (select server_id from server where name = 'CH1'),
        (select race_id from race limit 1),
        (select class_id from class limit 1),
        'img');


insert into entity(name, users_id, server_id, race_id, class_id, image)
values ('trgF1',
        (select users_id from users where nickname = 'trg_user2'),
        (select server_id from server where name = 'RU1'),
        (select race_id from race limit 1),
        (select class_id from class limit 1),
        'img');


select u.nickname, s.name as server, count(*) as chars
from entity e
join users u  on u.users_id = e.users_id
join server s on s.server_id = e.server_id
where u.nickname like 'trg_user%'
group by u.nickname, s.name
order by u.nickname, s.name;




delete from entity
where name like 'trg%';

delete from users
where nickname like 'trg_user%';

select
    (select count(*) from users  where nickname like 'trg_user%') as test_users,
    (select count(*) from entity where name like 'trg%') as test_chars;