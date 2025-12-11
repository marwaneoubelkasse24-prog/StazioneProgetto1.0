CREATE TABLE track
(
    track_id     INT IDENTITY(1,1) PRIMARY KEY,
    track_number INT NOT NULL UNIQUE,
    is_dead_end  BIT NOT NULL DEFAULT 0,
    note         VARCHAR(200),
    CONSTRAINT chk_track_number CHECK (track_number > 0)
);

CREATE TABLE zone
(
    zone_id        INT IDENTITY(1,1) PRIMARY KEY,
    track_id       INT NOT NULL,
    position_index INT NOT NULL,
    capacity_wagons INT NOT NULL DEFAULT 2,
    CONSTRAINT uq_zone UNIQUE (track_id, position_index),
    CONSTRAINT chk_position_index CHECK (position_index > 0),
    CONSTRAINT chk_capacity_wagons CHECK (capacity_wagons > 0),
    CONSTRAINT fk_zone_track FOREIGN KEY (track_id) REFERENCES track(track_id) ON DELETE NO ACTION
);

CREATE TABLE train_type
(
    type_code      CHAR(1) PRIMARY KEY,  -- 'R','V','F','T','S'
    description    VARCHAR(100) NOT NULL,
    category       VARCHAR(20) NOT NULL, -- 'PASSENGER'/'CARGO'
    priority_level INT NOT NULL,
    is_transit     BIT NOT NULL DEFAULT 0
);

CREATE TABLE train
(
    train_id        INT IDENTITY(1,1) PRIMARY KEY,
    train_code      VARCHAR(50) NOT NULL UNIQUE,
    type_code       CHAR(1) NOT NULL,
    locomotive_count INT NOT NULL DEFAULT 1,
    wagons_count    INT NOT NULL,
    operator        VARCHAR(100),
    CONSTRAINT chk_locomotive_count CHECK (locomotive_count > 0),
    CONSTRAINT chk_wagons_count CHECK (wagons_count > 0),
    CONSTRAINT fk_train_type FOREIGN KEY (type_code) REFERENCES train_type(type_code) ON DELETE NO ACTION
);

CREATE TABLE train_movement
(
    movement_id              INT IDENTITY(1,1) PRIMARY KEY,
    train_id                 INT NOT NULL,
    planned_arrival_time     DATETIME2,
    planned_departure_time   DATETIME2,
    actual_arrival_time      DATETIME2,
    actual_departure_time    DATETIME2,
    origin_station_name      VARCHAR(100),
    destination_station_name VARCHAR(100),
    is_stop                  BIT NOT NULL DEFAULT 1,
    assigned_track_id        INT,
    notes                    VARCHAR(255),
    CONSTRAINT chk_planned_times CHECK (
        planned_arrival_time IS NULL 
        OR planned_departure_time IS NULL 
        OR planned_departure_time < planned_arrival_time
    ),
    CONSTRAINT chk_actual_times CHECK (
        actual_arrival_time IS NULL 
        OR actual_departure_time IS NULL 
        OR actual_departure_time < actual_arrival_time
    ),
    CONSTRAINT fk_train_movement_train FOREIGN KEY (train_id) REFERENCES train(train_id) ON DELETE NO ACTION,
    CONSTRAINT fk_train_movement_track FOREIGN KEY (assigned_track_id) REFERENCES track(track_id) ON DELETE NO ACTION
);

CREATE TABLE zone_occupation
(
    occupation_id INT IDENTITY(1,1) PRIMARY KEY,
    movement_id   INT NOT NULL,
    zone_id       INT NOT NULL,
    entry_time    DATETIME2 NOT NULL,
    exit_time     DATETIME2,
    CONSTRAINT chk_exit_time CHECK (exit_time IS NULL OR exit_time > entry_time),
    CONSTRAINT fk_zone_occupation_movement FOREIGN KEY (movement_id) REFERENCES train_movement(movement_id) ON DELETE CASCADE,
    CONSTRAINT fk_zone_occupation_zone FOREIGN KEY (zone_id) REFERENCES zone(zone_id) ON DELETE NO ACTION
);

CREATE TABLE delay
(
    delay_id      INT IDENTITY(1,1) PRIMARY KEY,
    movement_id   INT NOT NULL,
    delay_minutes INT NOT NULL,
    reason        VARCHAR(200),
    registered_at DATETIME2 NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_delay_minutes CHECK (delay_minutes >= 0),
    CONSTRAINT fk_delay_movement FOREIGN KEY (movement_id) REFERENCES train_movement(movement_id) ON DELETE CASCADE
);

CREATE TABLE maintenance
(
    maintenance_id INT IDENTITY(1,1) PRIMARY KEY,
    train_id       INT NOT NULL,
    zone_id        INT NOT NULL,
    start_time     DATETIME2 NOT NULL,
    end_time       DATETIME2,
    description    VARCHAR(200),
    CONSTRAINT chk_maintenance_times CHECK (end_time IS NULL OR end_time > start_time),
    CONSTRAINT fk_maintenance_train FOREIGN KEY (train_id) REFERENCES train(train_id) ON DELETE NO ACTION,
    CONSTRAINT fk_maintenance_zone FOREIGN KEY (zone_id) REFERENCES zone(zone_id) ON DELETE NO ACTION
);

CREATE TABLE cargo_operation
(
    cargo_operation_id INT IDENTITY(1,1) PRIMARY KEY,
    movement_id        INT NOT NULL,
    zone_id            INT NOT NULL,
    operation_type     VARCHAR(10) NOT NULL CHECK (operation_type IN ('LOAD', 'UNLOAD')),
    start_time         DATETIME2,
    end_time           DATETIME2,
    estimated_duration_minutes INT,
    notes              VARCHAR(200),
    CONSTRAINT chk_cargo_times CHECK (end_time IS NULL OR end_time > start_time),
    CONSTRAINT chk_estimated_duration CHECK (estimated_duration_minutes IS NULL OR estimated_duration_minutes > 0),
    CONSTRAINT fk_cargo_movement FOREIGN KEY (movement_id) REFERENCES train_movement(movement_id) ON DELETE CASCADE,
    CONSTRAINT fk_cargo_zone FOREIGN KEY (zone_id) REFERENCES zone(zone_id) ON DELETE NO ACTION
);
