INSERT INTO operation_modes (id, mode_name, description, color_pattern)
VALUES ('M-01', 'adaptive', 'Управление по данным детекторов', 'R-Y-G');

INSERT ALL
    INTO operation_modes (id, mode_name, description, color_pattern) VALUES ('M-02', 'fixed_time', 'Цикл по фиксированному расписанию', 'R-Y-G')
    INTO operation_modes (id, mode_name, description, color_pattern) VALUES ('M-03', 'night_mode', 'Ночной режим', 'Y_FLASH')
    INTO operation_modes (id, mode_name, description, color_pattern) VALUES ('M-04', 'emergency', 'Аварийная блокировка перекрёстка', 'Y_FLASH')
SELECT 1 FROM DUAL;

INSERT ALL
    INTO message_types (id, description) VALUES ('VOLT-ERR', 'Отклонение напряжения питания')
    INTO message_types (id, description) VALUES ('L-BURN', 'Перегорание лампочки')
    INTO message_types (id, description) VALUES ('MEM-FULL', 'Память переполнена')
    INTO message_types (id, description) VALUES ('DET-FAIL', 'Потеря связи с детектором')
    INTO message_types (id, description) VALUES ('H-TEMP', 'Превышение температуры')
SELECT 1 FROM DUAL;

INSERT ALL
    INTO intersections (id, name, address, latitude, longitude) VALUES ('INT-01', 'Перекрёсток у ГУМа', 'пр. Независимости — ул. Ленина', 53.9007, 27.5588)
    INTO intersections (id, name, address, latitude, longitude) VALUES ('INT-02', 'Октябрьская площадь', 'пр. Независимости — ул. Энгельса', 53.9024, 27.5618)
    INTO intersections (id, name, address, latitude, longitude) VALUES ('INT-03', 'Перекрёсток у Цирка', 'пр. Независимости — ул. Янки Купалы', 53.9046, 27.5664)
SELECT 1 FROM DUAL;




INSERT INTO controllers (id, id_intersection, id_operation_mode, serial_number, firmware_version, status)
    VALUES(
        'CTRL-01',
        (SELECT id FROM intersections WHERE name = 'Перекрёсток у ГУМа'),
        (SELECT id FROM operation_modes WHERE mode_name = 'fixed_time'),
        'SN-2026-0001',
        'v4.2.1',
        'online'
    )

INSERT ALL
    INTO approaches (id, id_intersection, side, road_name, description) VALUES ('APP-01', int_id, 'North', 'пр. Независимости', 'В сторону Октябрьской пл.')
    INTO approaches (id, id_intersection, side, road_name, description) VALUES ('APP-02', int_id, 'South', 'пр. Независимости', 'В сторону пл. Независимости')
    INTO approaches (id, id_intersection, side, road_name, description) VALUES ('APP-03', int_id, 'East',  'ул. Ленина', 'От ул. Ульяновской')
    INTO approaches (id, id_intersection, side, road_name, description) VALUES ('APP-04', int_id, 'West',  'ул. Ленина', 'От пр. Победителей')
SELECT id AS int_id FROM intersections WHERE name = 'Перекрёсток у ГУМа';




INSERT INTO controllers (id, id_intersection, id_operation_mode, serial_number, firmware_version, status)
    VALUES(
        'CTRL-02',
        (SELECT id FROM intersections WHERE name = 'Октябрьская площадь'),
        (SELECT id FROM operation_modes WHERE mode_name = 'adaptive'),
        'SN-2026-0002',
        'v4.2.1',
        'online'
    )

INSERT ALL
    INTO approaches (id, id_intersection, side, road_name, description) VALUES ('APP-05', int_id, 'North', 'пр. Независимости', 'В сторону Цирка')
    INTO approaches (id, id_intersection, side, road_name, description) VALUES ('APP-06', int_id, 'South', 'пр. Независимости', 'В сторону ГУМа')
    INTO approaches (id, id_intersection, side, road_name, description) VALUES ('APP-07', int_id, 'East',  'ул. Энгельса', 'От парка Горького')
    INTO approaches (id, id_intersection, side, road_name, description) VALUES ('APP-08', int_id, 'West',  'ул. Энгельса', 'От пл. Свободы')
SELECT id AS int_id FROM intersections WHERE name = 'Октябрьская площадь';




INSERT ALL
    INTO phase_configs (id, id_controller, phase_number, green_sec, max_green_sec, yellow_sec, red_sec, is_active) VALUES ('PH-01', id_ctrl, 1, 40, 55, 3, 25, 1)
    INTO phase_configs (id, id_controller, phase_number, green_sec, max_green_sec, yellow_sec, red_sec, is_active) VALUES ('PH-02', id_ctrl, 2, 50, 60, 3, 25, 1)
SELECT id AS id_ctrl FROM controllers WHERE serial_number = 'SN-2026-0001';

INSERT ALL
    INTO phase_configs (id, id_controller, phase_number, green_sec, max_green_sec, yellow_sec, red_sec, is_active) VALUES ('PH-03', id_ctrl, 1, 35, 35, 3, 30, 1)
    INTO phase_configs (id, id_controller, phase_number, green_sec, max_green_sec, yellow_sec, red_sec, is_active) VALUES ('PH-04', id_ctrl, 2, 25, 25, 3, 40, 0)
SELECT id AS id_ctrl FROM controllers WHERE serial_number = 'SN-2026-0002';





INSERT INTO signal_groups (id, id_controller, id_approach, group_number, group_type, direction, status)
VALUES (
    'SG-01',
    (SELECT id FROM controllers WHERE serial_number = 'SN-2026-0001'),
    (SELECT id FROM approaches WHERE road_name = 'пр. Независимости' AND side = 'North' AND description LIKE '%Октябрьской%'),
    1, 'vehicle', 'straight', 'active'
);

INSERT INTO signal_groups (id, id_controller, id_approach, group_number, group_type, direction, status)
VALUES (
    'SG-02',
    (SELECT id FROM controllers WHERE serial_number = 'SN-2026-0001'),
    (SELECT id FROM approaches WHERE road_name = 'пр. Независимости' AND side = 'South' AND description LIKE '%пл. Независимости%'),
    2, 'vehicle', 'straight', 'active'
);

INSERT INTO signal_groups (id, id_controller, id_approach, group_number, group_type, direction, status)
VALUES (
    'SG-03',
    (SELECT id FROM controllers WHERE serial_number = 'SN-2026-0001'),
    (SELECT id FROM approaches WHERE road_name = 'ул. Ленина' AND side = 'East' AND description LIKE '%Ульяновской%'),
    3, 'vehicle', 'straight_right', 'active'
);

INSERT INTO signal_groups (id, id_controller, id_approach, group_number, group_type, direction, status)
VALUES (
    'SG-04',
    (SELECT id FROM controllers WHERE serial_number = 'SN-2026-0001'),
    (SELECT id FROM approaches WHERE road_name = 'ул. Ленина' AND side = 'West' AND description LIKE '%Победителей%'),
    4, 'pedestrian', 'crossing', 'active'
);





INSERT INTO signal_groups (id, id_controller, id_approach, group_number, group_type, direction, status)
VALUES (
    'SG-05',
    (SELECT id FROM controllers WHERE serial_number = 'SN-2026-0002'),
    (SELECT id FROM approaches WHERE road_name = 'пр. Независимости' AND side = 'North' AND description LIKE '%Цирка%'),
    1, 'vehicle', 'straight', 'active'
);

INSERT INTO signal_groups (id, id_controller, id_approach, group_number, group_type, direction, status)
VALUES (
    'SG-06',
    (SELECT id FROM controllers WHERE serial_number = 'SN-2026-0002'),
    (SELECT id FROM approaches WHERE road_name = 'пр. Независимости' AND side = 'South' AND description LIKE '%ГУМа%'),
    2, 'vehicle', 'straight', 'active'
);

INSERT INTO signal_groups (id, id_controller, id_approach, group_number, group_type, direction, status)
VALUES (
    'SG-07',
    (SELECT id FROM controllers WHERE serial_number = 'SN-2026-0002'),
    (SELECT id FROM approaches WHERE road_name = 'ул. Энгельса' AND side = 'East' AND description LIKE '%Горького%'),
    3, 'vehicle', 'left', 'active'
);

INSERT INTO signal_groups (id, id_controller, id_approach, group_number, group_type, direction, status)
VALUES (
    'SG-08',
    (SELECT id FROM controllers WHERE serial_number = 'SN-2026-0002'),
    (SELECT id FROM approaches WHERE road_name = 'ул. Энгельса' AND side = 'West' AND description LIKE '%Свободы%'),
    4, 'pedestrian', 'crossing', 'maintenance'
);





INSERT INTO detectors (id, id_controller, id_approach, detector_number, detector_type, lane_number, status)
VALUES (
    'DT-01',
    (SELECT id FROM controllers WHERE serial_number = 'SN-2026-0001'),
    (SELECT id FROM approaches WHERE road_name = 'пр. Независимости' AND side = 'North' AND description LIKE '%Октябрьской%'),
    1, 'inductive_loop', 2, 'active'
);

INSERT INTO detectors (id, id_controller, id_approach, detector_number, detector_type, lane_number, status)
VALUES (
    'DT-02',
    (SELECT id FROM controllers WHERE serial_number = 'SN-2026-0001'),
    (SELECT id FROM approaches WHERE road_name = 'ул. Ленина' AND side = 'East' AND description LIKE '%Ульяновской%'),
    2, 'inductive_loop', 1, 'active'
);

INSERT INTO detectors (id, id_controller, id_approach, detector_number, detector_type, lane_number, status)
VALUES (
    'DT-03',
    (SELECT id FROM controllers WHERE serial_number = 'SN-2026-0002'),
    (SELECT id FROM approaches WHERE road_name = 'пр. Независимости' AND side = 'North' AND description LIKE '%Цирка%'),
    1, 'inductive_loop', 2, 'active'
);

INSERT INTO detectors (id, id_controller, id_approach, detector_number, detector_type, lane_number, status)
VALUES (
    'DT-04',
    (SELECT id FROM controllers WHERE serial_number = 'SN-2026-0002'),
    (SELECT id FROM approaches WHERE road_name = 'ул. Энгельса' AND side = 'East' AND description LIKE '%Горького%'),
    2, 'inductive_loop', 1, 'offline'
);



INSERT ALL
    INTO signal_lamps (id, id_signal_group, lamp_color, lamp_position, lamp_type, status) VALUES ('LP-01', sg_id, 'red',    'top',    'LED', 'working')
    INTO signal_lamps (id, id_signal_group, lamp_color, lamp_position, lamp_type, status) VALUES ('LP-02', sg_id, 'yellow', 'middle', 'LED', 'working')
    INTO signal_lamps (id, id_signal_group, lamp_color, lamp_position, lamp_type, status) VALUES ('LP-03', sg_id, 'green',  'bottom', 'LED', 'working')
SELECT id AS sg_id FROM signal_groups
WHERE group_number = 1
  AND id_controller = (SELECT id FROM controllers WHERE serial_number = 'SN-2026-0001');

INSERT ALL
    INTO signal_lamps (id, id_signal_group, lamp_color, lamp_position, lamp_type, status) VALUES ('LP-04', sg_id, 'red',    'top',    'LED', 'working')
    INTO signal_lamps (id, id_signal_group, lamp_color, lamp_position, lamp_type, status) VALUES ('LP-05', sg_id, 'yellow', 'middle', 'LED', 'working')
    INTO signal_lamps (id, id_signal_group, lamp_color, lamp_position, lamp_type, status) VALUES ('LP-06', sg_id, 'green',  'bottom', 'LED', 'burned_out')
SELECT id AS sg_id FROM signal_groups
WHERE group_number = 3
  AND id_controller = (SELECT id FROM controllers WHERE serial_number = 'SN-2026-0001');

INSERT ALL
    INTO signal_lamps (id, id_signal_group, lamp_color, lamp_position, lamp_type, status) VALUES ('LP-07', sg_id, 'red',    'top',    'LED', 'working')
    INTO signal_lamps (id, id_signal_group, lamp_color, lamp_position, lamp_type, status) VALUES ('LP-08', sg_id, 'yellow', 'middle', 'LED', 'working')
    INTO signal_lamps (id, id_signal_group, lamp_color, lamp_position, lamp_type, status) VALUES ('LP-09', sg_id, 'green',  'bottom', 'LED', 'working')
SELECT id AS sg_id FROM signal_groups
WHERE group_number = 1
  AND id_controller = (SELECT id FROM controllers WHERE serial_number = 'SN-2026-0002');

INSERT ALL
    INTO signal_lamps (id, id_signal_group, lamp_color, lamp_position, lamp_type, status) VALUES ('LP-10', sg_id, 'red',   'top',    'LED', 'working')
    INTO signal_lamps (id, id_signal_group, lamp_color, lamp_position, lamp_type, status) VALUES ('LP-11', sg_id, 'green', 'bottom', 'LED', 'short_circuit')
SELECT id AS sg_id FROM signal_groups
WHERE group_number = 4
  AND id_controller = (SELECT id FROM controllers WHERE serial_number = 'SN-2026-0002');



  INSERT INTO incidents (id, id_controller, id_message_type, incident_time, resolved_at)
VALUES (
    'INC-01',
    (SELECT id FROM controllers WHERE serial_number = 'SN-2026-0001'),
    (SELECT id FROM message_types WHERE description = 'Отклонение напряжения питания'),
    TIMESTAMP '2026-11-20 08:15:00',
    TIMESTAMP '2026-11-20 08:45:00'
);

INSERT INTO incidents (id, id_controller, id_message_type, incident_time, resolved_at)
VALUES (
    'INC-02',
    (SELECT id FROM controllers WHERE serial_number = 'SN-2026-0001'),
    (SELECT id FROM message_types WHERE description = 'Перегорание лампочки'),
    TIMESTAMP '2026-11-22 14:10:00',
    NULL
);

INSERT INTO incidents (id, id_controller, id_message_type, incident_time, resolved_at)
VALUES (
    'INC-03',
    (SELECT id FROM controllers WHERE serial_number = 'SN-2026-0002'),
    (SELECT id FROM message_types WHERE description = 'Превышение температуры'),
    TIMESTAMP '2026-11-24 12:30:00',
    TIMESTAMP '2026-11-24 13:05:00'
);

INSERT INTO incidents (id, id_controller, id_message_type, incident_time, resolved_at)
VALUES (
    'INC-04',
    (SELECT id FROM controllers WHERE serial_number = 'SN-2026-0002'),
    (SELECT id FROM message_types WHERE description = 'Потеря связи с детектором'),
    TIMESTAMP '2026-11-25 18:20:00',
    NULL
);

-- ГЕНЕРАЦИЯ ТЕЛЕМЕТРИИ

INSERT INTO controller_telemetry (
    id_controller,
    recorded_at,
    cpu_temperature,
    voltage,
    archive_used_mb
)
SELECT
    id_controller,
    recorded_at,
    CASE
        WHEN rnd < 0.80 THEN ROUND(DBMS_RANDOM.VALUE(42.0, 53.5), 1)
        WHEN rnd < 0.93 THEN ROUND(DBMS_RANDOM.VALUE(55.0, 62.0), 1)
        ELSE                 ROUND(DBMS_RANDOM.VALUE(63.0, 75.0), 1)
    END AS cpu_temperature,
    CASE
        WHEN rnd < 0.80 THEN ROUND(DBMS_RANDOM.VALUE(218.0, 232.0), 1)
        WHEN rnd < 0.93 THEN ROUND(DBMS_RANDOM.VALUE(212.0, 217.5), 1)
        ELSE                 ROUND(DBMS_RANDOM.VALUE(198.0, 208.0), 1)
    END AS voltage,
    CASE
        WHEN rnd < 0.93 THEN ROUND(40.0 + n * 0.20, 1)
        ELSE                 ROUND(40.0 + n * 0.20 + DBMS_RANDOM.VALUE(25.0, 50.0), 1)
    END AS archive_used_mb
FROM (
    SELECT
        c.id                                                                        AS id_controller,
        g.n,
        TIMESTAMP '2026-11-15 00:00:00' + NUMTODSINTERVAL((g.n - 1) * 10, 'MINUTE') AS recorded_at,
        DBMS_RANDOM.VALUE(0, 1)                                                     AS rnd
    FROM controllers c
    CROSS JOIN (SELECT LEVEL AS n FROM dual CONNECT BY LEVEL <= 750) g
)
ORDER BY recorded_at, id_controller;



INSERT INTO detector_telemetry (id_detector, recorded_at, vehicle_count, avg_speed_kmh, occupancy)
SELECT
    id_detector,
    recorded_at,
    CASE
        WHEN rnd < 0.78 THEN TRUNC(DBMS_RANDOM.VALUE(10, 29)) 
        WHEN rnd < 0.92 THEN TRUNC(DBMS_RANDOM.VALUE(30, 49)) 
        WHEN rnd < 0.97 THEN TRUNC(DBMS_RANDOM.VALUE(0, 3))   
        ELSE                 TRUNC(DBMS_RANDOM.VALUE(0, 5))   
    END AS vehicle_count,
    CASE
        WHEN rnd < 0.78 THEN ROUND(DBMS_RANDOM.VALUE(42.0, 60.0), 1)
        WHEN rnd < 0.92 THEN ROUND(DBMS_RANDOM.VALUE(12.0, 35.0), 1)
        WHEN rnd < 0.97 THEN ROUND(DBMS_RANDOM.VALUE(5.0,  12.0), 1) 
        ELSE                 ROUND(DBMS_RANDOM.VALUE(55.0, 60.0), 1)
    END AS avg_speed_kmh,
    CASE
        WHEN rnd < 0.78 THEN ROUND(DBMS_RANDOM.VALUE(0.15, 0.55), 2)
        WHEN rnd < 0.92 THEN ROUND(DBMS_RANDOM.VALUE(0.78, 0.95), 2)
        WHEN rnd < 0.97 THEN ROUND(DBMS_RANDOM.VALUE(0.86, 0.98), 2) 
        ELSE                 ROUND(DBMS_RANDOM.VALUE(0.02, 0.08), 2)
    END AS occupancy
FROM (
    SELECT
        d.id                                                              AS id_detector,
        TIMESTAMP '2026-11-18 00:00:00' + NUMTODSINTERVAL((g.n - 1) * 5, 'MINUTE') AS recorded_at,
        DBMS_RANDOM.VALUE(0, 1)                                           AS rnd
    FROM detectors d
    CROSS JOIN (SELECT LEVEL AS n FROM dual CONNECT BY LEVEL <= 500) g
    WHERE d.status = 'active'
)
ORDER BY recorded_at, id_detector;



INSERT INTO signal_switch_log (
    id_signal_lamp,
    started_at,
    planned_duration_sec,
    actual_duration_sec,
    termination_reason
)
SELECT
    id_signal_lamp,
    started_at,
    planned_duration_sec,
    CASE
        WHEN rn > 1497 THEN NULL
        WHEN lamp_color = 'green' THEN
            CASE
                WHEN rnd < 0.50 THEN 35
                WHEN rnd < 0.75 THEN TRUNC(DBMS_RANDOM.VALUE(20, 30))
                WHEN rnd < 0.95 THEN TRUNC(DBMS_RANDOM.VALUE(36, 45))
                ELSE                 TRUNC(DBMS_RANDOM.VALUE(15, 20))
            END
        WHEN lamp_color = 'red' THEN
            CASE
                WHEN rnd < 0.95 THEN 30
                ELSE                 TRUNC(DBMS_RANDOM.VALUE(31, 35))
            END
        ELSE
            CASE
                WHEN rnd < 0.95 THEN 3
                ELSE                 4
            END
    END AS actual_duration_sec,
    CASE
        WHEN rn > 1497 THEN NULL
        WHEN lamp_color = 'green' AND rnd >= 0.50 AND rnd < 0.95 THEN 'adaptive'
        WHEN rnd >= 0.95 AND rnd < 0.97                          THEN 'manual'
        WHEN rnd >= 0.97                                         THEN 'fault'
        ELSE 'normal'
    END AS termination_reason
FROM (
    SELECT
        sl.id                                                                 AS id_signal_lamp,
        sl.lamp_color,
        TIMESTAMP '2026-11-19 08:00:00' + NUMTODSINTERVAL((g.n - 1), 'MINUTE') AS started_at,
        CASE sl.lamp_color
            WHEN 'red'    THEN 30
            WHEN 'yellow' THEN 3
            ELSE               35
        END                                                                   AS planned_duration_sec,
        DBMS_RANDOM.VALUE(0, 1)                                               AS rnd,
        ROW_NUMBER() OVER (ORDER BY g.n, sl.id)                               AS rn
    FROM signal_lamps sl
    CROSS JOIN (SELECT LEVEL AS n FROM dual CONNECT BY LEVEL <= 170) g
    WHERE sl.status = 'working'
)
WHERE rn <= 1500
ORDER BY rn;