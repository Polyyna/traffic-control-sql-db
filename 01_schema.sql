-- СОЗДАНИЕ ТАБЛИЦ
CREATE TABLE operation_modes (
    id VARCHAR2(10),
    mode_name VARCHAR2(50) NOT NULL,
    description VARCHAR2(400) NOT NULL,
    color_pattern VARCHAR2(50) NOT NULL,
    CONSTRAINT pk_operation_modes PRIMARY KEY (id)
);

CREATE TABLE message_types (
    id VARCHAR2(20),
    description VARCHAR2(200) NOT NULL,
    CONSTRAINT pk_message_types PRIMARY KEY (id)
);

CREATE TABLE intersections (
    id VARCHAR2(10),
    name VARCHAR2(100) NOT NULL,
    address VARCHAR2(200) NOT NULL,
    latitude FLOAT NOT NULL,
    longitude FLOAT NOT NULL,
    CONSTRAINT pk_intersections PRIMARY KEY (id)
);

CREATE TABLE approaches (
    id VARCHAR2(10),
    id_intersection VARCHAR2(10) NOT NULL,
    side VARCHAR2(10) NOT NULL,
    road_name VARCHAR2(100) NOT NULL,
    description VARCHAR2(400),
    CONSTRAINT pk_approaches PRIMARY KEY (id),
    CONSTRAINT fk_approaches_intersections FOREIGN KEY (id_intersection)
        REFERENCES intersections (id)
);

CREATE TABLE controllers (
    id VARCHAR2(10),
    id_intersection VARCHAR2(10) NOT NULL,
    id_operation_mode VARCHAR2(10) NOT NULL,
    serial_number VARCHAR2(50) NOT NULL,
    firmware_version VARCHAR2(20) NOT NULL,
    status VARCHAR2(20) NOT NULL,
    CONSTRAINT pk_controllers PRIMARY KEY (id),
    CONSTRAINT fk_controllers_intersections FOREIGN KEY (id_intersection)
        REFERENCES intersections (id),
    CONSTRAINT fk_controllers_operation_modes FOREIGN KEY (id_operation_mode)
        REFERENCES operation_modes (id)
);

CREATE TABLE signal_groups (
    id VARCHAR2(10),
    id_controller VARCHAR2(10) NOT NULL,
    id_approach VARCHAR2(10) NOT NULL,
    group_number INTEGER NOT NULL,
    group_type VARCHAR2(20) NOT NULL,
    direction VARCHAR2(20) NOT NULL,
    status VARCHAR2(20) NOT NULL,
    CONSTRAINT pk_signal_groups PRIMARY KEY (id),
    CONSTRAINT fk_signal_groups_approaches FOREIGN KEY (id_approach)
        REFERENCES approaches (id),
    CONSTRAINT fk_signal_groups_controllers FOREIGN KEY (id_controller)
        REFERENCES controllers (id)
);

CREATE TABLE detectors (
    id VARCHAR2(10),
    id_controller VARCHAR2(10) NOT NULL,
    id_approach VARCHAR2(10) NOT NULL,
    detector_number INTEGER NOT NULL,
    detector_type VARCHAR2(20) NOT NULL,
    lane_number INTEGER NOT NULL,
    status VARCHAR2(20) NOT NULL,
    CONSTRAINT pk_detectors PRIMARY KEY (id),
    CONSTRAINT fk_detectors_approaches FOREIGN KEY (id_approach)
        REFERENCES approaches (id),
    CONSTRAINT fk_detectors_controllers FOREIGN KEY (id_controller)
        REFERENCES controllers (id)
);

CREATE TABLE phase_configs (
    id VARCHAR2(10),
    id_controller VARCHAR2(10) NOT NULL,
    phase_number INTEGER NOT NULL,
    green_sec INTEGER NOT NULL,
    max_green_sec INTEGER NOT NULL,
    yellow_sec INTEGER NOT NULL,
    red_sec INTEGER NOT NULL,
    is_active NUMBER(1) NOT NULL,
    CONSTRAINT pk_phase_configs PRIMARY KEY (id),
    CONSTRAINT fk_phase_configs_controllers FOREIGN KEY (id_controller)
        REFERENCES controllers (id)
);

CREATE TABLE controller_telemetry (
    id NUMBER(19) GENERATED ALWAYS AS IDENTITY,
    id_controller VARCHAR2(10) NOT NULL,
    recorded_at TIMESTAMP NOT NULL,
    voltage FLOAT NOT NULL,
    cpu_temperature FLOAT NOT NULL,
    archive_used_mb FLOAT NOT NULL,
    CONSTRAINT pk_controller_telemetry PRIMARY KEY (id),
    CONSTRAINT fk_controller_telemetry_controllers FOREIGN KEY (id_controller)
        REFERENCES controllers (id)
);

CREATE TABLE incidents (
    id VARCHAR2(10),
    id_controller VARCHAR2(10) NOT NULL,
    id_message_type VARCHAR2(20) NOT NULL,
    incident_time TIMESTAMP NOT NULL,
    resolved_at TIMESTAMP,
    CONSTRAINT pk_incidents PRIMARY KEY (id),
    CONSTRAINT fk_incidents_message_types FOREIGN KEY (id_message_type)
        REFERENCES message_types (id),
    CONSTRAINT fk_incidents_controllers FOREIGN KEY (id_controller)
        REFERENCES controllers (id)
);

CREATE TABLE signal_lamps (
    id VARCHAR2(10),
    id_signal_group VARCHAR2(10) NOT NULL,
    lamp_color VARCHAR2(10) NOT NULL,
    lamp_position VARCHAR2(20) NOT NULL,
    lamp_type VARCHAR2(20) NOT NULL,
    status VARCHAR2(20) NOT NULL,
    CONSTRAINT pk_signal_lamps PRIMARY KEY (id),
    CONSTRAINT fk_signal_lamps_signal_groups FOREIGN KEY (id_signal_group)
        REFERENCES signal_groups (id)
);

CREATE TABLE detector_telemetry (
    id NUMBER(19) GENERATED ALWAYS AS IDENTITY,
    id_detector VARCHAR2(10) NOT NULL,
    recorded_at TIMESTAMP NOT NULL,
    vehicle_count INTEGER NOT NULL,
    avg_speed_kmh FLOAT NOT NULL,
    occupancy FLOAT NOT NULL,
    CONSTRAINT pk_detector_telemetry PRIMARY KEY (id),
    CONSTRAINT fk_det_tel_detectors FOREIGN KEY (id_detector)
        REFERENCES detectors (id)
);

CREATE TABLE signal_switch_log (
    id NUMBER(19) GENERATED ALWAYS AS IDENTITY,
    id_signal_lamp VARCHAR2(10) NOT NULL,
    started_at TIMESTAMP NOT NULL,
    planned_duration_sec INTEGER NOT NULL,
    actual_duration_sec INTEGER,
    termination_reason VARCHAR2(20),
    CONSTRAINT pk_signal_switch_log PRIMARY KEY (id),
    CONSTRAINT fk_signal_switch_log_signal_lamps FOREIGN KEY (id_signal_lamp)
        REFERENCES signal_lamps (id)
);

-- СОЗДАНИЕ ОГРАНИЧЕНИЙ 

ALTER TABLE controllers
ADD CONSTRAINT chk_controllers_serial CHECK (REGEXP_LIKE(serial_number, '^SN-20[0-9]{2}-[0-9]{4}$'));

ALTER TABLE controllers
ADD CONSTRAINT uq_serial_number UNIQUE (serial_number);

ALTER TABLE signal_lamps
ADD CONSTRAINT chk_lamps_color CHECK (lamp_color IN ('red', 'yellow', 'green'));

ALTER TABLE signal_lamps
ADD CONSTRAINT chk_lamps_status CHECK (status IN ('working', 'burned_out', 'short_circuit'));

ALTER TABLE operation_modes
ADD CONSTRAINT uq_mode_name UNIQUE (mode_name);

ALTER TABLE approaches
ADD CONSTRAINT chk_side CHECK (side IN ('North', 'South', 'East', 'West'));

ALTER TABLE phase_configs
ADD CONSTRAINT chk_is_active CHECK (is_active IN (0, 1));

ALTER TABLE phase_configs
ADD CONSTRAINT chk_max_green_sec CHECK (max_green_sec >= green_sec);

ALTER TABLE detector_telemetry
ADD CONSTRAINT chk_occupancy CHECK (occupancy BETWEEN 0.0 AND 1.0);

ALTER TABLE controller_telemetry
ADD CONSTRAINT chk_cpu_temperature CHECK (cpu_temperature BETWEEN -40.0 AND 85.0);

ALTER TABLE controller_telemetry
ADD CONSTRAINT chk_archive_used_mb CHECK (archive_used_mb BETWEEN 0.0 AND 256.0);

ALTER TABLE incidents
ADD CONSTRAINT chk_incidents_time CHECK (resolved_at >= incident_time);

ALTER TABLE operation_modes
ADD CONSTRAINT chk_op_modes_name CHECK (mode_name IN ('adaptive', 'fixed_time', 'night_mode', 'emergency'));

ALTER TABLE operation_modes
ADD CONSTRAINT chk_op_modes_pattern CHECK (color_pattern IN ('R-Y-G', 'R-G', 'Y_FLASH', 'OFF'));

ALTER TABLE message_types
ADD CONSTRAINT uq_msg_types_desc UNIQUE (description);

ALTER TABLE intersections
ADD CONSTRAINT uq_intersections_name UNIQUE (name);

ALTER TABLE intersections
ADD CONSTRAINT chk_intersections_lat CHECK (latitude BETWEEN -90.0 AND 90.0);

ALTER TABLE intersections
ADD CONSTRAINT chk_intersections_lon CHECK (longitude BETWEEN -180.0 AND 180.0);

ALTER TABLE approaches
ADD CONSTRAINT uq_approaches_int_side UNIQUE (id_intersection, side);

ALTER TABLE controllers
ADD CONSTRAINT chk_controllers_fw CHECK (REGEXP_LIKE(firmware_version, '^v[0-9]+\.[0-9]+\.[0-9]+$'));

ALTER TABLE controllers
ADD CONSTRAINT chk_controllers_status CHECK (status IN ('online', 'offline'));

ALTER TABLE signal_groups
ADD CONSTRAINT chk_sg_number CHECK (group_number BETWEEN 1 AND 32);

ALTER TABLE signal_groups
ADD CONSTRAINT uq_sg_ctrl_num UNIQUE (id_controller, group_number);

ALTER TABLE signal_groups
ADD CONSTRAINT chk_sg_type CHECK (group_type IN ('vehicle', 'pedestrian'));

ALTER TABLE signal_groups
ADD CONSTRAINT chk_sg_direction CHECK (direction IN ('straight', 'left', 'right', 'straight_right', 'straight_left', 'u_turn', 'crossing'));

ALTER TABLE signal_groups
ADD CONSTRAINT chk_sg_status CHECK (status IN ('active', 'inactive', 'maintenance'));

ALTER TABLE detectors
ADD CONSTRAINT chk_det_number CHECK (detector_number BETWEEN 1 AND 64);

ALTER TABLE detectors
ADD CONSTRAINT uq_det_ctrl_num UNIQUE (id_controller, detector_number);

ALTER TABLE detectors
ADD CONSTRAINT chk_det_type CHECK (detector_type IN ('inductive_loop'));

ALTER TABLE detectors
ADD CONSTRAINT chk_det_lane CHECK (lane_number BETWEEN 1 AND 8);

ALTER TABLE detectors
ADD CONSTRAINT chk_det_status CHECK (status IN ('active', 'offline'));

ALTER TABLE phase_configs
ADD CONSTRAINT chk_phase_number CHECK (phase_number BETWEEN 1 AND 16);

ALTER TABLE phase_configs
ADD CONSTRAINT uq_phase_ctrl_num UNIQUE (id_controller, phase_number);

ALTER TABLE phase_configs
ADD CONSTRAINT chk_phase_green CHECK (green_sec BETWEEN 5 AND 180);

ALTER TABLE phase_configs
ADD CONSTRAINT chk_phase_max_green_lim CHECK (max_green_sec <= 300);

ALTER TABLE phase_configs
ADD CONSTRAINT chk_phase_yellow CHECK (yellow_sec BETWEEN 1 AND 10);

ALTER TABLE phase_configs
ADD CONSTRAINT chk_phase_red CHECK (red_sec BETWEEN 5 AND 180);


ALTER TABLE controller_telemetry
ADD CONSTRAINT chk_ctrl_tel_voltage CHECK (voltage BETWEEN 0.0 AND 300.0);

ALTER TABLE signal_lamps
ADD CONSTRAINT chk_lamps_position CHECK (lamp_position IN ('top', 'middle', 'bottom'));

ALTER TABLE signal_lamps
ADD CONSTRAINT chk_lamps_type CHECK (lamp_type IN ('LED', 'incandescent', 'halogen'));

ALTER TABLE signal_lamps
ADD CONSTRAINT uq_lamps_group_pos UNIQUE (id_signal_group, lamp_position);

ALTER TABLE signal_lamps
ADD CONSTRAINT uq_lamps_group_color UNIQUE (id_signal_group, lamp_color);


ALTER TABLE detector_telemetry
ADD CONSTRAINT chk_det_tel_veh_cnt CHECK (vehicle_count BETWEEN 0 AND 500);

ALTER TABLE detector_telemetry
ADD CONSTRAINT chk_det_tel_speed CHECK (avg_speed_kmh BETWEEN 0.0 AND 200.0);


ALTER TABLE signal_switch_log
ADD CONSTRAINT chk_switch_planned_sec CHECK (planned_duration_sec BETWEEN 1 AND 300);

ALTER TABLE signal_switch_log
ADD CONSTRAINT chk_switch_actual_sec CHECK (actual_duration_sec BETWEEN 0 AND 300);

ALTER TABLE signal_switch_log
ADD CONSTRAINT chk_switch_term_reason CHECK (termination_reason IN ('normal', 'adaptive', 'manual', 'fault')); 

-- СОЗДАНИЕ ИНДЕКСОВ 

CREATE INDEX idx_controller_telemetry ON controller_telemetry (id_controller, recorded_at);

CREATE INDEX idx_detector_telemetry ON detector_telemetry (id_detector, recorded_at);

CREATE INDEX idx_signal_switch_log ON signal_switch_log (id_signal_lamp, started_at);

CREATE INDEX idx_incidents ON incidents (id_controller, incident_time);








