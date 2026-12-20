create or replace procedure registration_new_entity(
    n_nickname varchar,
    n_name_entity varchar,
    n_role varchar,
    n_race varchar,
    n_class varchar
)
language plpgsql
as $$
declare
    v_user_id uuid;
    v_region_id uuid;
    v_role_id uuid;
    v_race_id uuid;
    v_fraction_id uuid;
    v_class_id uuid;
    v_class_role_id uuid;
    v_server_id uuid;
    v_cnt int;
begin

    select users_id,region_id
    into v_user_id,v_region_id
    from users


    where nickname = n_nickname and is_active;
    if not found then
            raise exception 'Игрока такого % нет',n_nickname;
    end if;

    select role_id
    into v_role_id
    from role
    where name = n_role;
    if not found then
            raise exception  'Role % not found!',n_role;
    end if;

    select race_id,fraction_id
    into v_race_id,v_fraction_id
    from race
    where name = n_race;
    if not found then
            raise exception  'Race % not found!',n_race;
    end if;

    select class_id,role_id
    into v_class_id,v_class_role_id
    from class
    where name = n_class;
    if not found then
            raise exception  'Class % not found!',n_class;
    end if;

    if v_class_role_id <> v_role_id then
        raise exception 'Роли нельзя быть таким классом роль-% класс-%',n_role,n_class;
    end if;

    if not exists(select 1 from is_available_race_class where race_id = v_race_id and class_id = v_class_id and is_available) then
        raise exception 'Раса не может быть классом раса-% класс-%',n_race,n_class;
    end if;

    if exists(select 1 from is_available_fraction_class where fraction_id = v_fraction_id and class_id = v_class_id and not is_available) then
        raise exception 'Фракция расы не может быть таким классом раса-%б класс-%',n_race,n_class;
    end if;


    if exists(select 1 from entity where name=n_name_entity) then
        raise exception 'Имя занято %',n_name_entity;
    end if;

    select count(*) into v_cnt from entity where users_id = v_user_id;
    if v_cnt >= 10 then
        raise exception 'Have more 10 entity user-%',v_user_id;
    end if;


    select t.server_id
    into v_server_id
    from (select s.server_id,s.name,
            case
                when s.region_id = v_region_id and count(e.entity_id) = 0 then 1
                when s.region_id = v_region_id and count(e.entity_id) <= 2 then 2
                when s.region_id <> v_region_id  then 3
            end as priorit
        from server as s
        left join entity as e on e.server_id = s.server_id and e.users_id = v_user_id
        group by s.server_id,s.name,s.region_id
                 ) as t
    where t.priorit is not null
    order by t.priorit,t.name desc
    limit 1;

    if v_server_id is null then
        raise exception  'Not found match server for user %',n_nickname;
    end if;
    insert into entity (name, users_id, server_id, race_id, class_id, image)
    values(n_name_entity, v_user_id, v_server_id, v_race_id, v_class_id, 'default.png');

    raise notice 'Персонаж % создан на сервере %', n_name_entity, v_server_id;
end;
$$;


begin;
insert into users (email, nickname, region_id, users_type_id, fio_user, password_hash)
values(
    'test_user1@mail.ru',
    'test_user1',
    (select region_id from region where short_name = 'RU'),
    (select users_type_id from users_type where cod = 'USR'),
    'Тестовый Пользователь 1',
    'test_hash_1'
),
(
    'test_user2@mail.ru',
    'test_user2',
    (select region_id from region where short_name = 'RU'),
    (select users_type_id from users_type where cod = 'USR'),
    'Тестовый Пользователь 2',
    'test_hash_2'
);

call registration_new_entity(
    'test_user1',
    'test_char_1',
    'Боец',
    'Лесные эльфы',
    'Лучник'
);
rollback;

select name, users_id, server_id, race_id, class_id
from entity
where name = 'test_char_1';



begin;
insert into users (email, nickname, region_id, users_type_id, fio_user, password_hash)
values(
    'test_user1@mail.ru',
    'test_user1',
    (select region_id from region where short_name = 'RU'),
    (select users_type_id from users_type where cod = 'USR'),
    'Тестовый Пользователь 1',
    'test_hash_1'
),
(
    'test_user2@mail.ru',
    'test_user2',
    (select region_id from region where short_name = 'RU'),
    (select users_type_id from users_type where cod = 'USR'),
    'Тестовый Пользователь 2',
    'test_hash_2'
);

call registration_new_entity(
    'no_such_user',
    'test_char_bad_user',
    'Боец',
    'Лесные эльфы',
    'Лучник'
);
rollback ;

begin;
insert into users (email, nickname, region_id, users_type_id, fio_user, password_hash)
values(
    'test_user1@mail.ru',
    'test_user1',
    (select region_id from region where short_name = 'RU'),
    (select users_type_id from users_type where cod = 'USR'),
    'Тестовый Пользователь 1',
    'test_hash_1'
),
(
    'test_user2@mail.ru',
    'test_user2',
    (select region_id from region where short_name = 'RU'),
    (select users_type_id from users_type where cod = 'USR'),
    'Тестовый Пользователь 2',
    'test_hash_2'
);
call registration_new_entity(
    'test_user1',
    'test_char_bad_race_class',
    'Боец',
    'Лесные эльфы',
    'Мечник'
);
rollback ;

begin;
insert into users (email, nickname, region_id, users_type_id, fio_user, password_hash)
values(
    'test_user1@mail.ru',
    'test_user1',
    (select region_id from region where short_name = 'RU'),
    (select users_type_id from users_type where cod = 'USR'),
    'Тестовый Пользователь 1',
    'test_hash_1'
),
(
    'test_user2@mail.ru',
    'test_user2',
    (select region_id from region where short_name = 'RU'),
    (select users_type_id from users_type where cod = 'USR'),
    'Тестовый Пользователь 2',
    'test_hash_2'
);
call registration_new_entity(
    'test_user1',
    'test_char_bad_role',
    'Лекарь',
    'Лесные эльфы',
    'Лучник'
);
rollback;


begin;
insert into users (email, nickname, region_id, users_type_id, fio_user, password_hash)
values(
    'test_user1@mail.ru',
    'test_user1',
    (select region_id from region where short_name = 'RU'),
    (select users_type_id from users_type where cod = 'USR'),
    'Тестовый Пользователь 1',
    'test_hash_1'
),
(
    'test_user2@mail.ru',
    'test_user2',
    (select region_id from region where short_name = 'RU'),
    (select users_type_id from users_type where cod = 'USR'),
    'Тестовый Пользователь 2',
    'test_hash_2'
);
call registration_new_entity(
    'test_user1',
    'test_char_bad_fraction',
    'Танк',
    'Высшие эльфы',
    'Конный'
);
rollback ;



begin;
insert into users (email, nickname, region_id, users_type_id, fio_user, password_hash)
values(
    'test_user1@mail.ru',
    'test_user1',
    (select region_id from region where short_name = 'RU'),
    (select users_type_id from users_type where cod = 'USR'),
    'Тестовый Пользователь 1',
    'test_hash_1'
),
(
    'test_user2@mail.ru',
    'test_user2',
    (select region_id from region where short_name = 'RU'),
    (select users_type_id from users_type where cod = 'USR'),
    'Тестовый Пользователь 2',
    'test_hash_2'
);
call registration_new_entity(
    'test_user2',
    'test_char_1',
    'Боец',
    'Лесные эльфы',
    'Лучник'
);
rollback;







