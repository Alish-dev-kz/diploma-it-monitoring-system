-- ITMon: жүйенің негізгі сұраулары (SQLite 3.35+)
-- Әр сұраудың үстінде ол қажет прецедент (Use Case) көрсетілген.
-- "Now" is fixed to the moment of the test data so results are reproducible.
-- In production replace '2026-11-20 10:00:00' with datetime('now').

.headers on
.mode column

-- Прецедент: UC-04 Құрылғылар тізімін және күйін көру (экран 02-dashboard)
-- Q1. Құрылғы, топ, online/offline күйі және әр көрсеткіштің соңғы мәні (JOIN, GROUP BY)
WITH latest AS (
    SELECT m.device_id, mt.code, m.value,
           ROW_NUMBER() OVER (PARTITION BY m.device_id, m.metric_type_id ORDER BY m.measured_at DESC) AS rn
    FROM metrics m JOIN metric_types mt ON mt.id = m.metric_type_id
)
SELECT d.hostname,
       g.name AS device_group,
       CASE WHEN d.last_seen IS NULL THEN 'never'
            WHEN (julianday('2026-11-20 10:00:00') - julianday(d.last_seen)) * 86400 > 30 THEN 'offline'
            ELSE 'online' END AS state,
       MAX(CASE WHEN l.code = 'cpu'  THEN l.value END) AS cpu,
       MAX(CASE WHEN l.code = 'ram'  THEN l.value END) AS ram,
       MAX(CASE WHEN l.code = 'disk' THEN l.value END) AS disk
FROM devices d
LEFT JOIN device_groups g ON g.id = d.group_id
LEFT JOIN latest l ON l.device_id = d.id AND l.rn = 1
GROUP BY d.id
ORDER BY state DESC, d.hostname;

-- Прецедент: UC-06 Ауытқуды анықтау, N рет қатарынан (экран 03-alerts)
-- Q2. «Қиын жер»: шекті мән соңғы N өлшемде қатарынан асқан құрылғылар.
--     LAB301-PC01-дегі бір реттік секіріс (CPU 99%) нәтижеге кірмеуі керек.
WITH ranked AS (
    SELECT m.device_id, m.metric_type_id, m.value,
           ROW_NUMBER() OVER (PARTITION BY m.device_id, m.metric_type_id ORDER BY m.measured_at DESC) AS rn
    FROM metrics m
),
rule AS (  -- group-specific threshold overrides the global one
    SELECT d.id AS device_id, t.metric_type_id, t.warn_value, t.crit_value, t.consecutive_count
    FROM devices d
    JOIN thresholds t ON t.group_id = d.group_id
       OR (t.group_id IS NULL AND NOT EXISTS (
              SELECT 1 FROM thresholds t2 WHERE t2.metric_type_id = t.metric_type_id AND t2.group_id = d.group_id))
)
SELECT d.hostname, mt.code AS metric,
       r.consecutive_count AS n,
       MIN(k.value) AS min_in_window,
       CASE WHEN MIN(k.value) >= r.crit_value THEN 'crit' ELSE 'warn' END AS level
FROM ranked k
JOIN rule r ON r.device_id = k.device_id AND r.metric_type_id = k.metric_type_id
JOIN devices d ON d.id = k.device_id
JOIN metric_types mt ON mt.id = k.metric_type_id
WHERE k.rn <= r.consecutive_count
GROUP BY k.device_id, k.metric_type_id
HAVING COUNT(*) = r.consecutive_count AND MIN(k.value) >= r.warn_value;

-- Прецедент: UC-10 Команданы алу және орындау (экран 07-commands)
-- Q3a. «Қиын жер»: TTL-і өткен pending командалар expired болады (агент ұзақ офлайн)
UPDATE commands SET status = 'expired', finished_at = '2026-11-20 10:00:00'
WHERE status = 'pending' AND expires_at < '2026-11-20 10:00:00';
-- Прецедент: UC-10 Команданы алу және орындау
-- Q3b. BUH-PC03 агенті келесі сұрауда алатын командалар
SELECT c.id, ct.code AS command, c.attempts, c.expires_at
FROM commands c
JOIN command_types ct ON ct.id = c.command_type_id
JOIN devices d ON d.id = c.device_id
WHERE d.hostname = 'BUH-PC03' AND c.status = 'pending'
ORDER BY c.id;

-- Прецедент: UC-07 Ескертулерді қарау және растау (экран 03-alerts)
-- Q4. Топтар бойынша ашық ескертулер және ең ескісінің күту уақыты (JOIN, GROUP BY)
SELECT g.name AS device_group,
       COUNT(*) AS open_alerts,
       SUM(a.level = 'crit') AS critical,
       MIN(a.created_at) AS oldest,
       ROUND((julianday('2026-11-20 10:00:00') - julianday(MIN(a.created_at))) * 24, 1) AS hours_waiting
FROM alerts a
JOIN devices d ON d.id = a.device_id
JOIN device_groups g ON g.id = d.group_id
WHERE a.status IN ('open', 'acknowledged')
GROUP BY g.id
ORDER BY critical DESC, open_alerts DESC;

-- Прецедент: UC-08 Инцидент ашу (жауаптыны таңдау)
-- Q5. Инженерлердің жүктемесі: әрқайсысындағы инциденттер (JOIN, GROUP BY)
SELECT u.full_name,
       SUM(i.status = 'new')         AS new_incidents,
       SUM(i.status = 'in_progress') AS in_progress,
       SUM(i.status = 'closed')      AS closed
FROM users u
JOIN roles r ON r.id = u.role_id AND r.code = 'engineer'
LEFT JOIN incidents i ON i.assigned_to = u.id
GROUP BY u.id
ORDER BY in_progress + new_incidents DESC;

-- Прецедент: UC-14 Есеп жасау (экран 11-reports)
-- Q6. Команда түрлері бойынша орындалу пайызы және TTL өткендер үлесі (GROUP BY)
SELECT ct.code AS command,
       COUNT(c.id) AS total,
       SUM(c.status = 'done')    AS done,
       SUM(c.status = 'expired') AS expired,
       SUM(c.status = 'failed')  AS failed,
       ROUND(100.0 * SUM(c.status = 'done') / NULLIF(COUNT(c.id), 0), 1) AS success_pct
FROM command_types ct
LEFT JOIN commands c ON c.command_type_id = ct.id
GROUP BY ct.id
ORDER BY total DESC;

-- Прецедент: UC-15 Аудит журналын қарау (экран 08-audit)
-- Q7. Кім қай құрылғыға команда жіберді (JOIN)
SELECT a.created_at, u.full_name, r.name AS role, a.details
FROM audit_log a
JOIN users u ON u.id = a.user_id
JOIN roles r ON r.id = u.role_id
WHERE a.action = 'queue_command'
ORDER BY a.created_at DESC;

-- Прецедент: UC-11 Командаға құқықты тексеру (экран 04-device)
-- Q8. Пайдаланушының құқықтары: users -> roles -> role_permissions -> permissions (M:N, JOIN)
SELECT u.full_name, r.name AS role, GROUP_CONCAT(p.code, ', ') AS permissions,
       MAX(p.code = 'run_diagnostics') AS can_send_commands
FROM users u
JOIN roles r ON r.id = u.role_id
JOIN role_permissions rp ON rp.role_id = r.id
JOIN permissions p ON p.id = rp.permission_id
WHERE u.is_active = 1
GROUP BY u.id
ORDER BY can_send_commands DESC, u.full_name;
