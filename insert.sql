INSERT INTO region (full_name, short_name) VALUES
('Россия', 'RU'),
('Великобритания', 'GB'),
('Германия', 'DE'),
('Китай', 'CH'),
('Белорусь', 'BE');

INSERT INTO users_type (cod, name) VALUES ('USR','User'),('MOD','Moderator'),('ADM','Administrator');

INSERT INTO server (name, region_id, type_server) VALUES
('RU1',(SELECT region_id FROM region WHERE short_name='RU'),'PvP'),
('RU2',(SELECT region_id FROM region WHERE short_name='RU'),'PvP'),
('RU3',(SELECT region_id FROM region WHERE short_name='RU'),'PvE'),

('BE1',(SELECT region_id FROM region WHERE short_name='BE'),'PvP'),
('CH1',(SELECT region_id FROM region WHERE short_name='CH'),'RP'),
('GR1',(SELECT region_id FROM region WHERE short_name='DE'),'PvE');


INSERT INTO fraction (name, description, short_description) VALUES
('Эльфы','В далёких краях, где леса шепчут древние тайны, а звёзды поют свои песни, живут эльфы народец волшебный, лёгкий, словно утренний ветерок.
Они хранители леса: знают язык птиц и трав, слышат, как растёт каждый листок и как течёт вода под корнями старых дубов. Их глаза видят то, что скрыто от людских взоров, а шаги не тревожат ни травинки будто сами тени скользят меж стволов.
У эльфов уши острые, как кончики лунных лучей, а голоса будто звон хрустальных колокольчиков. Они плетут песни из шёпота ветра и рисуют узоры из лунного света. Живут они долго, помнят сказки, что родились ещё до первых городов, и берегут их, как самое дорогое сокровище.
Не всякий человек может встретить эльфа: они показываются лишь тем, чьё сердце чисто, а душа открыта чуду. И если повезёт можно услышать одну их песню… и потом всю жизнь помнить этот миг, будто кусочек волшебства остался с тобой навсегда','Эльфы-волшебный лесной народ, хранители тайн.'),
('Орки','Орки-могучие, грозные воины: в их жилах течёт пламя битвы, а сердца бьются в ритме грома. Они строят крепости из камня и стали, славятся несокрушимой силой и верностью клану. Свирепые в бою, они чтят честь и силу, а их рёв разносится над долинами, заставляя дрожать даже самых отважных врагов. В их мире слабость не прощают, а доблесть — возводят в культ. ','Орки — суровые воины, сила и ярость степей.');

INSERT INTO role (name, description) VALUES
('Танк', 'Принимает на себя урон, защищая группу.'),
('Лекарь', 'Восстанавливает здоровье союзников.'),
('Боец', 'Наносит основной урон по врагам.');

INSERT INTO class (role_id, name, description) VALUES
((SELECT  role_id FROM role WHERE name='Танк'),'Мечник','Тяжелая броня и щит.'),
((SELECT role_id FROM role WHERE name = 'Танк'), 'Конный', 'Всадник, сокрушающий врагов.'),
((SELECT role_id FROM role WHERE name = 'Боец'), 'Лучник', 'Дальний физический урон.'),
((SELECT role_id FROM role WHERE name = 'Боец'), 'Маг', 'Дальний магический урон.'),
((SELECT role_id FROM role WHERE name = 'Лекарь'), 'Медик', 'Прямое исцеление.'),
((SELECT role_id FROM role WHERE name = 'Лекарь'), 'Друид', 'Групповое исцеление и баффы.');

INSERT INTO race (fraction_id, name, description) VALUES
((SELECT fraction_id FROM fraction WHERE name='Эльфы'),'Лесные эльфы','Идеальные охотники и лучники.'),
((SELECT fraction_id FROM fraction WHERE name = 'Эльфы'), 'Высшие эльфы', 'Обладают врожденной склонностью к магии.'),
((SELECT fraction_id FROM fraction WHERE name = 'Эльфы'), 'Темные эльфы', 'Изгнанники, использующие яды.'),
((SELECT fraction_id FROM fraction WHERE name = 'Эльфы'), 'Лунные эльфы', 'Загадочные мистики.'),

((SELECT fraction_id FROM fraction WHERE name = 'Орки'), 'Зеленокожие орки', 'Универсальные воины.'),
((SELECT fraction_id FROM fraction WHERE name = 'Орки'), 'Пещерные орки', 'Мутанты с огромной силой.'),
((SELECT fraction_id FROM fraction WHERE name = 'Орки'), 'Кровавые орки', 'Впадают в ярость при виде крови.'),
((SELECT fraction_id FROM fraction WHERE name = 'Орки'), 'Пепельные орки', 'Магия вулканов и огня.');


INSERT INTO is_available_race_class (race_id, class_id) VALUES
((SELECT race_id FROM race WHERE name = 'Лесные эльфы'), (SELECT class_id FROM class WHERE name = 'Лучник')),
((SELECT race_id FROM race WHERE name = 'Лесные эльфы'), (SELECT class_id FROM class WHERE name = 'Медик')),
((SELECT race_id FROM race WHERE name = 'Лесные эльфы'), (SELECT class_id FROM class WHERE name = 'Маг')),
((SELECT race_id FROM race WHERE name = 'Лесные эльфы'), (SELECT class_id FROM class WHERE name = 'Друид')),

((SELECT race_id FROM race WHERE name = 'Высшие эльфы'), (SELECT class_id FROM class WHERE name = 'Мечник')),
((SELECT race_id FROM race WHERE name = 'Высшие эльфы'), (SELECT class_id FROM class WHERE name = 'Медик')),
((SELECT race_id FROM race WHERE name = 'Высшие эльфы'), (SELECT class_id FROM class WHERE name = 'Маг')),
((SELECT race_id FROM race WHERE name = 'Высшие эльфы'), (SELECT class_id FROM class WHERE name = 'Друид')),

((SELECT race_id FROM race WHERE name = 'Темные эльфы'), (SELECT class_id FROM class WHERE name = 'Мечник')),
((SELECT race_id FROM race WHERE name = 'Темные эльфы'), (SELECT class_id FROM class WHERE name = 'Лучник')),
((SELECT race_id FROM race WHERE name = 'Темные эльфы'), (SELECT class_id FROM class WHERE name = 'Медик')),
((SELECT race_id FROM race WHERE name = 'Темные эльфы'), (SELECT class_id FROM class WHERE name = 'Маг')),

((SELECT race_id FROM race WHERE name = 'Лунные эльфы'), (SELECT class_id FROM class WHERE name = 'Лучник')),
((SELECT race_id FROM race WHERE name = 'Лунные эльфы'), (SELECT class_id FROM class WHERE name = 'Медик')),
((SELECT race_id FROM race WHERE name = 'Лунные эльфы'), (SELECT class_id FROM class WHERE name = 'Маг')),
((SELECT race_id FROM race WHERE name = 'Лунные эльфы'), (SELECT class_id FROM class WHERE name = 'Друид')),

((SELECT race_id FROM race WHERE name = 'Зеленокожие орки'), (SELECT class_id FROM class WHERE name = 'Мечник')),
((SELECT race_id FROM race WHERE name = 'Зеленокожие орки'), (SELECT class_id FROM class WHERE name = 'Конный')),
((SELECT race_id FROM race WHERE name = 'Зеленокожие орки'), (SELECT class_id FROM class WHERE name = 'Лучник')),
((SELECT race_id FROM race WHERE name = 'Зеленокожие орки'), (SELECT class_id FROM class WHERE name = 'Медик')),

((SELECT race_id FROM race WHERE name = 'Пещерные орки'), (SELECT class_id FROM class WHERE name = 'Мечник')),
((SELECT race_id FROM race WHERE name = 'Пещерные орки'), (SELECT class_id FROM class WHERE name = 'Конный')),
((SELECT race_id FROM race WHERE name = 'Пещерные орки'), (SELECT class_id FROM class WHERE name = 'Лучник')),
((SELECT race_id FROM race WHERE name = 'Пещерные орки'), (SELECT class_id FROM class WHERE name = 'Медик')),

((SELECT race_id FROM race WHERE name = 'Кровавые орки'), (SELECT class_id FROM class WHERE name = 'Мечник')),
((SELECT race_id FROM race WHERE name = 'Кровавые орки'), (SELECT class_id FROM class WHERE name = 'Конный')),
((SELECT race_id FROM race WHERE name = 'Кровавые орки'), (SELECT class_id FROM class WHERE name = 'Лучник')),
((SELECT race_id FROM race WHERE name = 'Кровавые орки'), (SELECT class_id FROM class WHERE name = 'Друид')),

((SELECT race_id FROM race WHERE name = 'Пепельные орки'), (SELECT class_id FROM class WHERE name = 'Мечник')),
((SELECT race_id FROM race WHERE name = 'Пепельные орки'), (SELECT class_id FROM class WHERE name = 'Конный')),
((SELECT race_id FROM race WHERE name = 'Пепельные орки'), (SELECT class_id FROM class WHERE name = 'Медик')),
((SELECT race_id FROM race WHERE name = 'Пепельные орки'), (SELECT class_id FROM class WHERE name = 'Друид'));


INSERT INTO is_available_fraction_class (fraction_id, class_id, is_available) VALUES
((SELECT fraction_id FROM fraction WHERE name = 'Орки'),(SELECT class_id FROM class WHERE name = 'Маг'),FALSE),
((SELECT fraction_id FROM fraction WHERE name = 'Эльфы'), (SELECT class_id FROM class WHERE name = 'Конный'),FALSE);

INSERT INTO type_event (name, description, code) VALUES
('Подземелье', 'Группа игроков сражается против боссов.', 'underground'),
('Рейд', 'Большая группа игроков против толпы боссов.', 'raid'),
('Поле боя', 'Сражение двух равных команд PvP.', 'field_fight');


INSERT INTO boss (name, level, health) VALUES
('Древний Дракон', 50, 100000),
('Король Лич', 60, 150000),
('Повелитель Бездны', 70, 200000),
('Гоблин-Шаман', 10, 5000),
('Огр-Крушитель', 20, 20000);