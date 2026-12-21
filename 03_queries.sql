-- ЗАПРОСЫ
SELECT id, id_intersection, side, road_name
FROM approaches
WHERE side IN ('North', 'East')
ORDER BY id;


SELECT id, side, road_name, description
FROM approaches
WHERE road_name LIKE 'пр.%'
ORDER BY id;

SELECT
    ct.id,
    ct.id_controller,
    TO_CHAR(ct.recorded_at, 'DD.MM.YYYY HH24:MI') AS recorded_at,
    ct.cpu_temperature
FROM controller_telemetry ct
WHERE ct.cpu_temperature BETWEEN 55.0 AND 62.0
ORDER BY ct.cpu_temperature DESC, ct.recorded_at DESC
FETCH FIRST 15 ROWS ONLY;

SELECT
    id,
    id_controller,
    id_message_type,
    TO_CHAR(incident_time, 'DD.MM.YYYY HH24:MI') AS incident_time
FROM incidents
WHERE resolved_at IS NULL
ORDER BY incident_time;

SELECT id, serial_number, firmware_version, status
FROM controllers
WHERE REGEXP_LIKE(serial_number, '^SN-2026-[0-9]{4}$')
ORDER BY id;

SELECT
    id,
    'Контроллер ' || serial_number || ' (прошивка ' || firmware_version || ', статус: ' || status || ')' AS controller_passport
FROM controllers
WHERE serial_number LIKE 'SN-2026-%'
ORDER BY id;

SELECT
    i.id,
    i.id_controller,
    TO_CHAR(i.incident_time, 'DD.MM.YYYY HH24:MI')                    AS incident_time,
    NVL2(i.resolved_at, 'Закрыт', 'Активен')                          AS incident_state,
    NVL(TO_CHAR(i.resolved_at, 'DD.MM.YYYY HH24:MI'), 'Не устранено') AS resolved_info
FROM incidents i
WHERE EXTRACT(YEAR FROM i.incident_time) = 2026
ORDER BY i.incident_time;

SELECT
    id,
    id_signal_lamp,
    planned_duration_sec,
    COALESCE(actual_duration_sec, planned_duration_sec) AS effective_duration_sec,
    NVL(termination_reason, 'active_now')               AS state_or_reason
FROM signal_switch_log
WHERE planned_duration_sec >= 30
ORDER BY id DESC
FETCH FIRST 15 ROWS ONLY;

SELECT
    dt.id,
    dt.id_detector,
    TO_CHAR(dt.recorded_at, 'DD.MM.YYYY HH24:MI') AS recorded_at,
    dt.vehicle_count,
    dt.avg_speed_kmh,
    TO_CHAR(dt.occupancy, 'FM0.00')               AS occupancy
FROM detector_telemetry dt
WHERE dt.avg_speed_kmh < 40.0
ORDER BY dt.occupancy DESC, dt.vehicle_count DESC
FETCH FIRST 10 ROWS ONLY;

SELECT
    i.name           AS intersection_name,
    i.address,
    c.serial_number,
    c.firmware_version,
    om.mode_name,
    om.color_pattern
FROM controllers c
JOIN intersections i    ON c.id_intersection   = i.id
JOIN operation_modes om ON c.id_operation_mode = om.id
ORDER BY c.id;

SELECT
    i.id            AS intersection_id,
    i.name          AS intersection_name,
    c.id            AS controller_id,
    c.serial_number
FROM intersections i
LEFT JOIN controllers c ON i.id = c.id_intersection
ORDER BY i.id;

SELECT
    inc.id                                           AS incident_id,
    TO_CHAR(inc.incident_time, 'DD.MM.YYYY HH24:MI') AS incident_time,
    mt.id                                            AS message_code,
    mt.description
FROM incidents inc
RIGHT JOIN message_types mt ON inc.id_message_type = mt.id
ORDER BY mt.id;

SELECT
    i.id            AS intersection_id,
    i.name          AS intersection_name,
    c.serial_number AS controller_sn,
    om.mode_name,
    om.color_pattern
FROM intersections i
LEFT JOIN controllers c        ON i.id                = c.id_intersection
FULL OUTER JOIN operation_modes om ON c.id_operation_mode = om.id
ORDER BY i.id NULLS LAST, om.id;

SELECT
    a1.id_intersection,
    a1.side      AS side_1,
    a1.road_name AS road_1,
    a2.side      AS side_2,
    a2.road_name AS road_2
FROM approaches a1
JOIN approaches a2
    ON a1.id_intersection = a2.id_intersection
   AND (
       (a1.side = 'North' AND a2.side = 'South') OR
       (a1.side = 'East'  AND a2.side = 'West')
   )
ORDER BY a1.id_intersection, a1.side;


SELECT
    i.name                               AS intersection_name,
    a.road_name,
    d.id                                 AS detector_id,
    d.lane_number,
    COUNT(*)                             AS samples_cnt,
    SUM(dt.vehicle_count)                AS total_vehicles,
    ROUND(AVG(dt.avg_speed_kmh), 1)      AS avg_speed_kmh,
    MIN(dt.avg_speed_kmh)                AS min_speed_kmh,
    MAX(dt.avg_speed_kmh)                AS max_speed_kmh,
    TO_CHAR(AVG(dt.occupancy), 'FM0.00') AS avg_occupancy
FROM detector_telemetry dt
INNER JOIN detectors d     ON dt.id_detector    = d.id
INNER JOIN approaches a    ON d.id_approach     = a.id
INNER JOIN intersections i ON a.id_intersection = i.id
GROUP BY i.name, a.road_name, d.id, d.lane_number
ORDER BY SUM(dt.vehicle_count) DESC;

SELECT
    sg.id                                               AS group_id,
    sg.group_type,
    sl.id                                               AS lamp_id,
    sl.lamp_color,
    COUNT(*)                                            AS total_switches,
    COUNT(l.actual_duration_sec)                        AS completed_switches,
    COUNT(*) - COUNT(l.actual_duration_sec)             AS burning_now_cnt,
    SUM(l.actual_duration_sec - l.planned_duration_sec) AS net_adaptive_shift_sec
FROM signal_switch_log l
INNER JOIN signal_lamps sl  ON l.id_signal_lamp  = sl.id
INNER JOIN signal_groups sg ON sl.id_signal_group = sg.id
GROUP BY sg.id, sg.group_type, sl.id, sl.lamp_color
ORDER BY sl.id;

SELECT
    sl.id                                 AS lamp_id,
    sl.lamp_color,
    COUNT(*)                              AS completed_cycles,
    SUM(l.actual_duration_sec)            AS total_burn_sec,
    ROUND(AVG(l.actual_duration_sec), 1)  AS avg_actual_sec
FROM signal_switch_log l
INNER JOIN signal_lamps sl ON l.id_signal_lamp = sl.id
WHERE l.actual_duration_sec IS NOT NULL
GROUP BY sl.id, sl.lamp_color
HAVING SUM(l.actual_duration_sec) > 4000
   AND AVG(l.actual_duration_sec) >= 30
ORDER BY SUM(l.actual_duration_sec) DESC;


SELECT
    i.name                               AS intersection_name,
    sl.lamp_color,
    COUNT(*)                             AS completed_cycles,
    STATS_MODE(l.actual_duration_sec)    AS mode_duration_sec,
    ROUND(AVG(l.actual_duration_sec), 1) AS avg_duration_sec
FROM signal_switch_log l
JOIN signal_lamps sl  ON l.id_signal_lamp   = sl.id
JOIN signal_groups sg ON sl.id_signal_group = sg.id
JOIN controllers c    ON sg.id_controller   = c.id
JOIN intersections i  ON c.id_intersection  = i.id
WHERE l.actual_duration_sec IS NOT NULL
GROUP BY i.name, sl.lamp_color
ORDER BY i.name, sl.lamp_color;


SELECT
    i.name                                              AS intersection_name,
    c.serial_number,
    TO_CHAR(TRUNC(ct.recorded_at), 'DD.MM.YYYY')        AS obs_date,
    COUNT(CASE WHEN ct.cpu_temperature > 62 THEN 1 END) AS overheat_cnt,
    COUNT(CASE WHEN ct.voltage < 210        THEN 1 END) AS voltage_drop_cnt
FROM controller_telemetry ct
JOIN controllers c   ON ct.id_controller  = c.id
JOIN intersections i ON c.id_intersection = i.id
GROUP BY i.name, c.serial_number, TRUNC(ct.recorded_at)
HAVING COUNT(CASE WHEN ct.cpu_temperature > 62 THEN 1 END)
     = COUNT(CASE WHEN ct.voltage < 210        THEN 1 END)
   AND COUNT(CASE WHEN ct.cpu_temperature > 62 THEN 1 END) > 0
ORDER BY TRUNC(ct.recorded_at), c.serial_number;

-- ПОДЗАПРОСЫ

SELECT
    i.name                                        AS intersection_name,
    c.serial_number,
    TO_CHAR(ct.recorded_at, 'DD.MM.YYYY HH24:MI') AS recorded_at,
    ct.cpu_temperature,
    ct.voltage
FROM controller_telemetry ct
INNER JOIN controllers c   ON ct.id_controller   = c.id
INNER JOIN intersections i ON c.id_intersection  = i.id
WHERE ct.cpu_temperature > (
    SELECT AVG(cpu_temperature)
    FROM controller_telemetry
)
ORDER BY ct.cpu_temperature DESC, ct.recorded_at DESC
FETCH FIRST 15 ROWS ONLY;


SELECT id, serial_number, firmware_version, status
FROM controllers
WHERE id IN (
    SELECT id_controller
    FROM incidents
)
ORDER BY id;

SELECT id, description
FROM message_types
WHERE id NOT IN (
    SELECT id_message_type
    FROM incidents
    WHERE id_message_type IS NOT NULL
)
ORDER BY id;

SELECT
    l.id,
    sl.id                                       AS lamp_id,
    TO_CHAR(l.started_at, 'DD.MM.YYYY HH24:MI') AS started_at,
    l.planned_duration_sec,
    l.actual_duration_sec,
    l.termination_reason
FROM signal_switch_log l
JOIN signal_lamps sl ON l.id_signal_lamp = sl.id
WHERE sl.lamp_color = 'green'
  AND l.actual_duration_sec < ANY (
      SELECT l2.actual_duration_sec
      FROM signal_switch_log l2
      JOIN signal_lamps sl2 ON l2.id_signal_lamp = sl2.id
      WHERE sl2.lamp_color = 'red'
        AND l2.actual_duration_sec IS NOT NULL
  )
ORDER BY l.actual_duration_sec ASC, l.started_at DESC
FETCH FIRST 15 ROWS ONLY;

SELECT
    dt.id,
    dt.id_detector,
    TO_CHAR(dt.recorded_at, 'DD.MM.YYYY HH24:MI')                    AS recorded_at,
    dt.avg_speed_kmh,
    dt.vehicle_count,
    TO_CHAR(dt.occupancy, 'FM0D00', 'NLS_NUMERIC_CHARACTERS='',.''') AS occupancy
FROM detector_telemetry dt
WHERE dt.avg_speed_kmh >= ALL (
    SELECT avg_speed_kmh
    FROM detector_telemetry
)
ORDER BY dt.id_detector, dt.recorded_at;

SELECT sg.id, sg.id_controller, sg.group_number, sg.group_type, sg.direction
FROM signal_groups sg
WHERE EXISTS (
    SELECT 1
    FROM signal_lamps sl
    WHERE sl.id_signal_group = sg.id
      AND sl.status <> 'working'
)
ORDER BY sg.id;

 
SELECT d.id, d.id_controller, d.detector_number, d.lane_number, d.status
FROM detectors d
WHERE NOT EXISTS (
    SELECT 1
    FROM detector_telemetry dt
    WHERE dt.id_detector = d.id
)
ORDER BY d.id;

SELECT sg.id, sg.id_controller, sg.id_approach, sg.group_type, sg.direction
FROM signal_groups sg
WHERE sg.id_approach IN (
    SELECT d.id_approach
    FROM detectors d
    WHERE d.id_controller = sg.id_controller
      AND d.status = 'active'
)
ORDER BY sg.id;

SELECT
    s1.id,
    s1.id_signal_lamp,
    TO_CHAR(s1.started_at, 'DD.MM.YYYY HH24:MI') AS started_at,
    s1.planned_duration_sec,
    s1.actual_duration_sec,
    s1.termination_reason
FROM signal_switch_log s1
WHERE s1.actual_duration_sec > ANY (
    SELECT s2.actual_duration_sec
    FROM signal_switch_log s2
    WHERE s2.id_signal_lamp      = s1.id_signal_lamp
      AND s2.termination_reason  = 'normal'
      AND s2.actual_duration_sec IS NOT NULL
)
ORDER BY s1.actual_duration_sec DESC, s1.started_at DESC
FETCH FIRST 15 ROWS ONLY;

SELECT
    dt1.id_detector,
    dt1.id,
    TO_CHAR(dt1.recorded_at, 'DD.MM.YYYY HH24:MI')                    AS recorded_at,
    dt1.avg_speed_kmh,
    dt1.vehicle_count,
    TO_CHAR(dt1.occupancy, 'FM0D00', 'NLS_NUMERIC_CHARACTERS='',.''') AS occupancy
FROM detector_telemetry dt1
WHERE dt1.avg_speed_kmh >= ALL (
    SELECT dt2.avg_speed_kmh
    FROM detector_telemetry dt2
    WHERE dt2.id_detector = dt1.id_detector
)
ORDER BY dt1.id_detector, dt1.recorded_at;