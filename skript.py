import psycopg2
from faker import Faker
import random
from datetime import datetime, timedelta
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
        print("Подключение к БД установлено.")
        print(" Очистка старых тестовых данных...")
        cur.execute("TRUNCATE TABLE user_event, boss_event, event, entity, users CASCADE;")
        conn.commit()
        print("   Очистка завершена.")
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

            reg_date = fake.date_time_between(
                start_date=datetime(2025, 1, 1),
                end_date=datetime(2025, 12, 31)
            )

            cur.execute("""
                INSERT INTO users (email, nickname, region_id, users_type_id, fio_user, password_hash, date_create_account)
                VALUES (%s, %s, %s, %s, %s, %s, %s) RETURNING users_id
            """, (email, nickname, region_id, user_type_uuid, fio, pwd_hash, reg_date))
            return cur.fetchone()[0]

        user_ids.append(create_user(adm_id))
        for _ in range(5):
            user_ids.append(create_user(mod_id))
        fedor_user_id = create_user(usr_id, forced_nickname='fedor_1993')
        user_ids.append(fedor_user_id)

        for _ in range(140):
            user_ids.append(create_user(usr_id))

        print("Генерация персонажей...")
        cur.execute("SELECT server_id FROM server")
        servers = [row[0] for row in cur.fetchall()]

        cur.execute("SELECT race_id, fraction_id FROM race")
        race_fraction_map = {row[0]: row[1] for row in cur.fetchall()}
        races = list(race_fraction_map.keys())

        cur.execute("SELECT race_id, class_id FROM is_available_race_class WHERE is_available = true")
        race_classes = cur.fetchall()
        race_classes_map = {}
        for r_id, c_id in race_classes:
            race_classes_map.setdefault(r_id, []).append(c_id)

        entity_ids = []
        fedor_entities = []

        faction_entities = {frac_id: [] for frac_id in set(race_fraction_map.values())}

        for user_id in user_ids:
            num_chars = random.randint(1, 10)
            for _ in range(num_chars):
                server_id = random.choice(servers)
                race_id = random.choice(races)

                if race_id in race_classes_map and race_classes_map[race_id]:
                    class_id = random.choice(race_classes_map[race_id])
                else:
                    continue

                char_name = f"{fake.first_name()}_{random.randint(100, 9999)}"
                image = f"https://mygame.com/images/char_{random.randint(1000, 9999)}.png"
                level = random.randint(1, 60)
                gold = random.randint(0, 50000)

                cur.execute("""
                    INSERT INTO entity (name, users_id, server_id, race_id, class_id, image, gold, level)
                    VALUES (%s, %s, %s, %s, %s, %s, %s, %s) RETURNING entity_id
                """, (char_name, user_id, server_id, race_id, class_id, image, gold, level))

                new_entity_id = cur.fetchone()[0]
                entity_ids.append(new_entity_id)

                frac_id = race_fraction_map[race_id]
                faction_entities[frac_id].append(new_entity_id)

                if user_id == fedor_user_id:
                    fedor_entities.append(new_entity_id)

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

            start_time = fake.date_time_between(
                start_date=datetime(2025, 1, 1),
                end_date=datetime(2025, 12, 31)
            )
            end_time = start_time + timedelta(hours=random.randint(1, 3))

            creator = random.choice(user_ids[:6])

            cur.execute("""
                INSERT INTO event (event_type_id, server_id, status, time_start, time_end, difficulty, min_level, max_level, result, map, user_id_created)
                VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s) RETURNING event_id
            """, (e_type_id, e_server, status, start_time, end_time, random.randint(1, 5), 1, 60, 'win',
                  random.choice(maps), creator))
            event_id = cur.fetchone()[0]
            event_ids.append((event_id, e_code))

            if e_code in ('raid', 'underground'):
                for _ in range(random.randint(1, 3)):
                    boss_id, boss_name = random.choice(bosses)
                    cur.execute(
                        "INSERT INTO boss_event (event_id, boss_id, boss) VALUES (%s, %s, %s) ON CONFLICT DO NOTHING",
                        (event_id, boss_id, boss_name))
        print("Генерация статистики участников (с логикой убийств и смертей)...")
        cur.execute("SELECT class_id, role_id FROM class")
        class_role_map = {row[0]: row[1] for row in cur.fetchall()}

        faction_ids = list(faction_entities.keys())

        for event_id, e_code in event_ids:
            if len(faction_ids) >= 2:
                frac1, frac2 = random.sample(faction_ids, 2)
            else:
                frac1 = frac2 = faction_ids[0]

            pool1 = faction_entities[frac1]
            pool2 = faction_entities[frac2]
            if e_code == 'field_fight':
                team1 = random.sample(pool1, min(len(pool1), random.randint(3, 10))) if pool1 else []
                team2 = random.sample(pool2, min(len(pool2), random.randint(3, 10))) if pool2 else []
            else:
                team1 = random.sample(pool1, min(len(pool1), random.randint(3, 10))) if pool1 else []
                team2 = []
            winning_team = random.choice([1, 2])
            battle_stats = {}
            for ent in team1:
                battle_stats[ent] = {"kills": random.randint(0, 5), "health": 1000, "team": 1,
                                     "win": (winning_team == 1)}
            for ent in team2:
                battle_stats[ent] = {"kills": random.randint(0, 5), "health": 1000, "team": 2,
                                     "win": (winning_team == 2)}
            team1_total_kills = sum(stats["kills"] for stats in battle_stats.values() if stats["team"] == 1)
            team2_total_kills = sum(stats["kills"] for stats in battle_stats.values() if stats["team"] == 2)
            team1_deaths = min(team2_total_kills, len(team1))
            team2_deaths = min(team1_total_kills, len(team2))
            if team1_deaths > 0 and team1:
                dead_team1 = random.sample(team1, team1_deaths)
                for dead_ent in dead_team1:
                    battle_stats[dead_ent]["health"] = 0
            if team2_deaths > 0 and team2:
                dead_team2 = random.sample(team2, team2_deaths)
                for dead_ent in dead_team2:
                    battle_stats[dead_ent]["health"] = 0
            if random.random() < 0.7 and fedor_entities:
                forced_participant = random.choice(fedor_entities)
                cur.execute("SELECT race_id FROM entity WHERE entity_id = %s", (forced_participant,))
                f_race = cur.fetchone()[0]
                f_frac = race_fraction_map[f_race]
                f_team = 1 if f_frac == frac1 else 2
                f_win = (winning_team == f_team)
                if forced_participant not in battle_stats:
                    battle_stats[forced_participant] = {
                        "kills": random.randint(0, 5),
                        "health": random.choice([0, 1000]),  # Может умереть, может выжить
                        "team": f_team,
                        "win": f_win
                    }
            for entity_id, stats in battle_stats.items():
                cur.execute("SELECT class_id FROM entity WHERE entity_id = %s", (entity_id,))
                class_id = cur.fetchone()[0]
                role_id = class_role_map.get(class_id)
                final_health = stats["health"] if stats["health"] == 0 else random.randint(1, 1000)
                cur.execute("""
                    INSERT INTO user_event (event_id, entity_id, role_id, damage_dealt, damage_taken, healing, kills_count, team_id, is_winner, get_gold, get_exp, health)
                    VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s)
                    ON CONFLICT DO NOTHING
                """, (event_id, entity_id, role_id, random.randint(0, 20000), random.randint(0, 15000),
                      random.randint(0, 10000), stats["kills"], stats["team"], stats["win"],
                      random.randint(10, 1000), random.randint(100, 5000), final_health))
        conn.commit()
        print("ДАННЫЕ УСПЕШНО СГЕНЕРИРОВАНЫ! Теперь команды собираются строго по фракциям.")

    except Exception as e:
        print(f" Ошибка: {e}")
        if 'conn' in locals():
            conn.rollback()
    finally:
        if 'cur' in locals():
            cur.close()
        if 'conn' in locals():
            conn.close()


if __name__ == "__main__":
    generate_data()