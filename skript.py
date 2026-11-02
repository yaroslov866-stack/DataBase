import psycopg2
from faker import Faker
import random
from datetime import datetime, timedelta

# Настройки подключения к БД (ЗАМЕНИТЕ ПАРОЛЬ, ЕСЛИ ОН ДРУГОЙ!)
DB_CONFIG = {
    "dbname": "find_your_place",
    "user": "postgres",
    "password": "2006",
    "host": "localhost",
    "port": "5432"
}

fake = Faker('ru_RU')


def generate_data():
    try:
        conn = psycopg2.connect(**DB_CONFIG)
        cur = conn.cursor()
        print("✅ Подключение к БД установлено.")

        # --- ОЧИСТКА СТАРЫХ ДАННЫХ (чтобы скрипт можно было запускать много раз) ---
        print("🧹 Очистка старых тестовых данных...")
        cur.execute("TRUNCATE TABLE user_event, boss_event, event, entity, users CASCADE;")
        conn.commit()
        print("   Очистка завершена.")

        # --- 1. ПОЛЬЗОВАТЕЛИ ---
        print("Генерация пользователей...")
        cur.execute("SELECT region_id FROM region")
        regions = [row[0] for row in cur.fetchall()]

        cur.execute("SELECT users_type_id, cod FROM users_type")
        types = {row[1]: row[0] for row in cur.fetchall()}
        adm_id, mod_id, usr_id = types['ADM'], types['MOD'], types['USR']

        user_ids = []
        fedor_user_id = None

        def create_user(user_type_uuid, forced_nickname=None):
            email = fake.unique.email()
            nickname = forced_nickname if forced_nickname else fake.unique.user_name()[:20]
            fio = fake.name()[:30]
            region_id = random.choice(regions)
            pwd_hash = fake.sha256()

            # Исправлено: используем datetime для парсинга дат
            reg_date = fake.date_time_between(
                start_date=datetime(2025, 1, 1),
                end_date=datetime(2025, 12, 31)
            )

            cur.execute("""
                INSERT INTO users (email, nickname, region_id, users_type_id, fio_user, password_hash, date_create_account)
                VALUES (%s, %s, %s, %s, %s, %s, %s) RETURNING users_id
            """, (email, nickname, region_id, user_type_uuid, fio, pwd_hash, reg_date))
            return cur.fetchone()[0]

        # Создаем Админа и Модеров
        user_ids.append(create_user(adm_id))
        for _ in range(5):
            user_ids.append(create_user(mod_id))

        # Создаем гарантированного юзера для тестов и остальных
        fedor_user_id = create_user(usr_id, forced_nickname='fedor_1993')
        user_ids.append(fedor_user_id)

        for _ in range(140):
            user_ids.append(create_user(usr_id))

        # --- 2. ПЕРСОНАЖИ (ENTITY) ---
        print("Генерация персонажей...")
        cur.execute("SELECT server_id FROM server")
        servers = [row[0] for row in cur.fetchall()]

        cur.execute("SELECT race_id FROM race")
        races = [row[0] for row in cur.fetchall()]

        race_classes_map = {}
        for race in races:
            cur.execute("SELECT class_id FROM is_available_race_class WHERE race_id = %s AND is_available = true",
                        (race,))
            race_classes_map[race] = [row[0] for row in cur.fetchall()]

        entity_ids = []
        fedor_entities = []  # Персонажи fedor_1993

        for user_id in user_ids:
            num_chars = random.randint(1, 10)  # До 10 персонажей
            for _ in range(num_chars):
                server_id = random.choice(servers)
                race_id = random.choice(races)

                if race_classes_map[race_id]:
                    class_id = random.choice(race_classes_map[race_id])
                else:
                    continue

                char_name = f"{fake.first_name()}_{random.randint(100, 9999)}"
                image = f"https://mygame.com/images/char_{random.randint(1000, 9999)}.png"
                level = random.randint(1, 60)
                gold = random.randint(0, 50000)

                # Вставляем БЕЗ created_at (как вы просили)
                cur.execute("""
                    INSERT INTO entity (name, users_id, server_id, race_id, class_id, image, gold, level)
                    VALUES (%s, %s, %s, %s, %s, %s, %s, %s) RETURNING entity_id
                """, (char_name, user_id, server_id, race_id, class_id, image, gold, level))

                new_entity_id = cur.fetchone()[0]
                entity_ids.append(new_entity_id)
                if user_id == fedor_user_id:
                    fedor_entities.append(new_entity_id)

        # --- 3. ИВЕНТЫ (РАСТЯНУТЫ НА 2025 ГОД) ---
        print("Генерация 400 ивентов за 2025 год...")
        cur.execute("SELECT event_type_id, code FROM type_event")
        event_types = cur.fetchall()

        cur.execute("SELECT boss_id, name FROM boss")
        bosses = cur.fetchall()
        statuses = ['created', 'in_progress', 'finished']
        maps = ['Forest', 'Desert', 'Castle', 'Dungeon_01', 'Arena']

        event_ids = []
        for _ in range(400):
            e_type_id, e_code = random.choice(event_types)
            e_server = random.choice(servers)
            status = random.choice(statuses)

            # Исправлено: используем datetime для парсинга дат
            start_time = fake.date_time_between(
                start_date=datetime(2025, 1, 1),
                end_date=datetime(2025, 12, 31)
            )
            end_time = start_time + timedelta(hours=random.randint(1, 3))

            creator = random.choice(user_ids[:6])  # Создают админы/модеры

            cur.execute("""
                INSERT INTO event (event_type_id, server_id, status, time_start, time_end, difficulty, min_level, max_level, result, map, user_id_created)
                VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s) RETURNING event_id
            """, (e_type_id, e_server, status, start_time, end_time, random.randint(1, 5), 1, 60, 'win',
                  random.choice(maps), creator))
            event_id = cur.fetchone()[0]
            event_ids.append((event_id, e_code))

            # Боссы на ивент
            for _ in range(random.randint(1, 3)):
                boss_id, boss_name = random.choice(bosses)
                cur.execute(
                    "INSERT INTO boss_event (event_id, boss_id, boss) VALUES (%s, %s, %s) ON CONFLICT DO NOTHING",
                    (event_id, boss_id, boss_name))

        # --- 4. УЧАСТНИКИ ИВЕНТОВ ---
        print("Генерация статистики участников...")
        cur.execute("SELECT class_id, role_id FROM class")
        class_role_map = {row[0]: row[1] for row in cur.fetchall()}

        for event_id, e_code in event_ids:
            # Гарантируем участие fedor_1993 в 70% ивентов
            if random.random() < 0.7 and fedor_entities:
                forced_participant = random.choice(fedor_entities)
                participants = [forced_participant]
                participants.extend(random.sample(entity_ids, min(len(entity_ids), random.randint(5, 20))))
                participants = list(set(participants))  # Убираем дубликаты
            else:
                participants = random.sample(entity_ids, min(len(entity_ids), random.randint(5, 20)))

            for entity_id in participants:
                cur.execute("SELECT class_id FROM entity WHERE entity_id = %s", (entity_id,))
                class_id = cur.fetchone()[0]
                role_id = class_role_map.get(class_id)

                is_winner = random.choice([True, False])

                cur.execute("""
                    INSERT INTO user_event (event_id, entity_id, role_id, damage_dealt, damage_taken, healing, kills_count, team_id, is_winner, get_gold, get_exp, health)
                    VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s)
                    ON CONFLICT DO NOTHING
                """, (event_id, entity_id, role_id, random.randint(0, 20000), random.randint(0, 15000),
                      random.randint(0, 10000), random.randint(0, 30), random.choice([1, 2]), is_winner,
                      random.randint(10, 1000), random.randint(100, 5000), random.randint(0, 1000)))

        conn.commit()
        print("🎉 ДАННЫЕ УСПЕШНО СГЕНЕРИРОВАНЫ! Теперь у 'fedor_1993' есть статистика за 2025 год.")

    except Exception as e:
        print(f"❌ Ошибка: {e}")
        if 'conn' in locals():
            conn.rollback()
    finally:
        if 'cur' in locals():
            cur.close()
        if 'conn' in locals():
            conn.close()


if __name__ == "__main__":
    generate_data()