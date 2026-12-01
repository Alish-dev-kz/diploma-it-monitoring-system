# ITMon – 5 және 6-жұмыс

Тақырып: компьютерлік техниканы орталықтандырылған мониторингтеу, диагностикалау және қашықтан әкімшілендірудің интеллектуалды жүйесі (ITMon).
Орындаған: Исмагамбетов Алишер, ВТ(КИ)к-24-1а.

5 және 6-жұмыстардың барлық файлдары осы `labs/` қалтасында. Жобаның жұмыс істейтін коды репозиторий түбірінде: [`../code/prototype`](../code/prototype).

| Қалта / файл | Мазмұны |
|---|---|
| `diagrams/` | 01–05 диаграммалар: `.drawio` (draw.io-да ашылады) және `.png` |
| `db/schema.sql` | 16 кесте (3NF), PK, FK, NOT NULL, әр кестеде кемінде 5 тест жазба |
| `db/queries.sql` | 8 сұрау, әрқайсысының үстінде прецедент көрсетілген |
| `db/run_demo.py` | ДҚ-ны құрып, барлық сұрауларды орындайды (sqlite3 CLI қажет емес) |

### 1. Use Case диаграммасы
![Use Case](diagrams/01-usecase.png)

### 2. Class диаграммасы
![Class](diagrams/02-class.png)

### 3. Activity диаграммалары
![Activity 1](diagrams/03-activity.png)

![Activity 2](diagrams/03-activity-2.png)

### 4. Sequence диаграммалары
![Sequence 1](diagrams/04-sequence.png)

![Sequence 2](diagrams/04-sequence-2.png)

### 5. ER диаграммасы
![ER](diagrams/05-er.png)

Деректер қоры: [db/schema.sql](db/schema.sql), [db/queries.sql](db/queries.sql). ДҚБЖ – SQLite 3.

16 кесте; «көпке көп» байланысы: `roles` ↔ `permissions` аралық `role_permissions` кестесі арқылы.

Іске қосу:

```bash
cd labs
python db/run_demo.py                 # Windows-та sqlite3 болмаса
# немесе:
sqlite3 diploma.db < db/schema.sql
sqlite3 diploma.db < db/queries.sql
```

### 6. Архитектура (C4)
![Context](diagrams/05-c4-context.png)

![Container](diagrams/05-c4-container.png)
