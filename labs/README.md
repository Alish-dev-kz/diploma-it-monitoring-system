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

### 7. Интерфейс

Figma: [ITMon прототипі](FIGMA_LINK_HERE)

Сценарий (3-жұмыстағы Activity бойынша): жүйеге кіру → ескертуді көру → құрылғыны ашу → қашықтан команда → нәтиже → командалар кезегі → журнал.

| | |
|---|---|
| ![01](diagrams/ui/01-login.png) 01 Кіру | ![02](diagrams/ui/02-dashboard.png) 02 Басқару тақтасы |
| ![03](diagrams/ui/03-alerts.png) 03 Ескертулер | ![04](diagrams/ui/04-device.png) 04 Құрылғы |
| ![05](diagrams/ui/05-command-pending.png) 05 Команда жіберілді | ![06](diagrams/ui/06-command-done.png) 06 Команда нәтижесі |
| ![07](diagrams/ui/07-commands.png) 07 Командалар кезегі | ![08](diagrams/ui/08-audit.png) 08 Журнал |
| ![09](diagrams/ui/09-devices.png) 09 Құрылғылар | ![10](diagrams/ui/10-thresholds.png) 10 Шекті мәндер |
| ![11](diagrams/ui/11-reports.png) 11 Есептер | ![12](diagrams/ui/12-users.png) 12 Пайдаланушылар |

Дизайн-жүйе:

![Дизайн-жүйе](diagrams/ui/13-design-system.png)

### 8. Сапа

Тест-кейстер: [tests.md](docs/tests.md)

Жобалау үлгісі (State, Strategy), SOLID, қауіпсіздік (STRIDE), өнімділік: [quality.md](docs/quality.md)

Үлгі коды: [code/](code/) (тексеру: `cd labs/code && python -m unittest -v`)
