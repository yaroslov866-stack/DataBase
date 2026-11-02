CREATE EXTENSION IF NOT EXISTS pgcrypto;

CREATE TABLE region(
    region_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    full_name varchar(20) NOT NULL UNIQUE ,
    short_name char(2)
);

CREATE TABLE users_type(
    users_type_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    cod varchar(10) NOT NULL UNIQUE ,
    name varchar(30) NOT NULL UNIQUE ,
    CONSTRAINT chk_cod CHECK (cod in ('USR','MOD','ADM')),
    CONSTRAINT chk_name CHECK (name in ('User','Moderator','Administrator'))


);

CREATE TABLE users(
    users_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    email varchar(50) NOT NULL UNIQUE ,
    nickname varchar(20) NOT NULL UNIQUE ,
    region_id uuid NOT NULL,
    users_type_id uuid NOT NULL ,
    fio_user varchar(60) NOT NULL ,
    date_create_account timestamp DEFAULT now(),
    is_active boolean DEFAULT true,
    password_hash text NOT NULL,
    CONSTRAINT fk_region_users_id
        FOREIGN KEY (region_id) REFERENCES region(region_id)
        ON DELETE RESTRICT ,
    CONSTRAINT fk_user_type_id
        FOREIGN KEY (users_type_id) REFERENCES users_type(users_type_id)
        ON DELETE RESTRICT
);

CREATE TABLE server(
    server_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    name varchar(30) NOT NULL UNIQUE ,
    region_id uuid NOT NULL ,
    type_server varchar(5) NOT NULL,
    CONSTRAINT fk_region_server_id
        FOREIGN KEY (region_id) REFERENCES region(region_id)
        ON DELETE RESTRICT,
    CONSTRAINT type_server_chk
        CHECK ( type_server in ('PvP','PvE','RP'))

);

CREATE TABLE fraction(
    fraction_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    name varchar(20) NOT NULL UNIQUE,
    description text NOT NULL ,
    short_description varchar(50) NOT NULL
);

CREATE TABLE role(
    role_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    name varchar(20) NOT NULL UNIQUE ,
    description text NOT NULL
);


CREATE TABLE class(
    class_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    role_id uuid NOT NULL,
    name varchar(20) NOT NULL UNIQUE ,
    description text NOT NULL,
    CONSTRAINT fk_role_id
        FOREIGN KEY (role_id) REFERENCES role(role_id)
        ON DELETE RESTRICT
);


CREATE TABLE race(
    race_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    fraction_id uuid NOT NULL ,
    name varchar(20) NOT NULL UNIQUE,
    description text NOT NULL ,
    CONSTRAINT fk_fraction_id
        FOREIGN KEY (fraction_id) REFERENCES fraction(fraction_id)
        ON DELETE RESTRICT
);

CREATE TABLE is_available_fraction_class(
    fraction_id uuid NOT NULL ,
    class_id uuid NOT NULL ,
    is_available boolean NOT NULL DEFAULT true,
    PRIMARY KEY (fraction_id,class_id),
    CONSTRAINT fk_fraction_class
        FOREIGN KEY (fraction_id) REFERENCES fraction(fraction_id)
        ON DELETE CASCADE ,
    CONSTRAINT fk_class_fraction
        FOREIGN KEY (class_id) REFERENCES class(class_id)
        ON DELETE CASCADE

);

CREATE TABLE is_available_race_class(
    race_id uuid NOT NULL ,
    class_id uuid NOT NULL ,
    is_available boolean NOT NULL DEFAULT true,
    PRIMARY KEY (race_id,class_id),
    CONSTRAINT fk_race_class
        FOREIGN KEY (race_id) REFERENCES race(race_id)
        ON DELETE CASCADE ,
    CONSTRAINT fk_class_race
        FOREIGN KEY (class_id) REFERENCES class(class_id)
        ON DELETE CASCADE

);

CREATE TABLE type_event(
    event_type_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    name varchar(20) NOT NULL ,
    description text NOT NULL ,
    code varchar(20) NOT NULL UNIQUE ,
    CONSTRAINT chk_code CHECK ( code in ('underground','raid','field_fight'))
);

CREATE TABLE boss(
    boss_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    name varchar(20) NOT NULL UNIQUE ,
    level smallint DEFAULT 1,
    health int DEFAULT 1000
);



CREATE TABLE event(
    event_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    event_type_id uuid NOT NULL ,
    server_id uuid NOT NULL ,
    status varchar(20) NOT NULL DEFAULT 'created',
    time_start timestamptz,
    time_end timestamptz,
    difficulty int DEFAULT 1 NOT NULL ,
    min_level smallint DEFAULT 1 NOT NULL ,
    max_level smallint NOT NULL,
    result varchar(10) ,
    map text NOT NULL ,
    user_id_created uuid NOT NULL ,
    CONSTRAINT fk_event_type
        FOREIGN KEY (event_type_id) REFERENCES type_event(event_type_id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_event_server
        FOREIGN KEY (server_id) REFERENCES server(server_id)
        ON DELETE CASCADE,

    CONSTRAINT fk_event_creator
        FOREIGN KEY (user_id_created) REFERENCES users(users_id)
        ON DELETE RESTRICT ,

    CONSTRAINT chk_event_status
        CHECK (status IN ('created', 'in_progress', 'finished')),
    CONSTRAINT chk_event_dates
        CHECK (time_end IS NULL OR time_end >= time_start),
    CONSTRAINT chk_event_levels
        CHECK (min_level IS NULL OR max_level IS NULL OR min_level <= max_level)
);




CREATE TABLE boss_event(
    event_id uuid NOT NULL ,
    boss_id uuid NOT NULL ,
    boss text NOT NULL ,
    PRIMARY KEY (event_id,boss_id),
    CONSTRAINT fk_boss_id
        FOREIGN KEY (boss_id) REFERENCES boss(boss_id)
        ON DELETE RESTRICT,
    CONSTRAINT fk_event_id
        FOREIGN KEY (event_id) REFERENCES event(event_id)
        ON DELETE RESTRICT
);
CREATE TABLE entity(
    entity_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    name varchar(20) NOT NULL UNIQUE ,
    users_id uuid NOT NULL,
    server_id uuid NOT NULL ,
    race_id uuid NOT NULL ,
    class_id uuid NOT NULL ,
    image text NOT NULL,
    gold int DEFAULT 0,
    level int DEFAULT 0,
    ban boolean DEFAULT false,
    reason_ban varchar(15),
    user_id_who_give_ban uuid,
    CONSTRAINT fk_users_id
        FOREIGN KEY (users_id) REFERENCES users(users_id)
        ON DELETE CASCADE,
    CONSTRAINT fk_server_id
        FOREIGN KEY (server_id) REFERENCES server(server_id)
        ON DELETE RESTRICT,
    CONSTRAINT fk_race_id
        FOREIGN KEY (race_id) REFERENCES race(race_id)
        ON DELETE RESTRICT,
    CONSTRAINT fk_class_id
        FOREIGN KEY (class_id) REFERENCES class(class_id)
        ON DELETE RESTRICT ,
    CONSTRAINT fk_moder_ban
        FOREIGN KEY (user_id_who_give_ban) REFERENCES users(users_id)
        ON DELETE SET NULL ,
    CONSTRAINT chk_ban CHECK ( (ban = true AND reason_ban IS NOT NULL ) OR (ban = false AND reason_ban IS NULL) ),
    CONSTRAINT chk_stats CHECK ( gold >=0 AND level >=0)
);



CREATE TABLE user_event(
    event_id uuid NOT NULL ,
    entity_id uuid NOT NULL ,
    role_id uuid NOT NULL ,

    damage_dealt int DEFAULT 0,
    damage_taken int DEFAULT 0,
    healing int DEFAULT 0,
    kills_count smallint DEFAULT 0,
    team_id smallint NOT NULL ,
    is_winner boolean NOT NULL DEFAULT false,
    get_gold int NOT NULL DEFAULT 0,
    get_exp int NOT NULL DEFAULT 0,
    health int,
    CONSTRAINT pk_event_member PRIMARY KEY (event_id, entity_id),
    CONSTRAINT fk_em_event
        FOREIGN KEY (event_id) REFERENCES event(event_id)
        ON DELETE CASCADE,
    CONSTRAINT fk_em_character
        FOREIGN KEY (entity_id) REFERENCES entity(entity_id)
        ON DELETE CASCADE,
    CONSTRAINT fk_em_role
        FOREIGN KEY (role_id) REFERENCES role(role_id)
        ON DELETE RESTRICT,
    CONSTRAINT chk_stats_positive CHECK (
        damage_dealt >= 0 AND
        damage_taken >= 0 AND
        healing >= 0 AND
        kills_count >= 0 AND
        get_gold >= 0 AND
        get_exp >= 0
    ),
    CONSTRAINT chk_team_id CHECK (team_id IN (1, 2))
);