SET NAMES utf8mb4;
ALTER DATABASE lab_reservations CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

CREATE TABLE requesters (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    display_name VARCHAR(120) NOT NULL
) ENGINE = InnoDB;

CREATE TABLE equipment_types (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    code VARCHAR(32) NOT NULL UNIQUE,
    name VARCHAR(120) NOT NULL
) ENGINE = InnoDB;

CREATE TABLE equipment_units (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    equipment_type_id BIGINT NOT NULL,
    asset_tag VARCHAR(40) NOT NULL UNIQUE,
    CONSTRAINT fk_unit_type FOREIGN KEY (equipment_type_id) REFERENCES equipment_types (id)
) ENGINE = InnoDB;

-- All DATETIME values in this schema represent UTC.
CREATE TABLE reservations (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    requester_id BIGINT NOT NULL,
    equipment_unit_id BIGINT NOT NULL,
    start_at DATETIME(6) NOT NULL,
    end_at DATETIME(6) NOT NULL,
    status VARCHAR(16) NOT NULL,
    KEY ix_reservation_requester_period (requester_id, start_at),
    KEY ix_reservation_unit_period (equipment_unit_id, status, start_at, end_at),
    CONSTRAINT fk_reservation_requester FOREIGN KEY (requester_id) REFERENCES requesters (id),
    CONSTRAINT fk_reservation_unit FOREIGN KEY (equipment_unit_id) REFERENCES equipment_units (id),
    CONSTRAINT ck_reservation_period CHECK (start_at < end_at),
    CONSTRAINT ck_reservation_status CHECK (status IN ('CONFIRMED', 'CANCELLED'))
) ENGINE = InnoDB;

CREATE TABLE maintenance_blocks (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    equipment_unit_id BIGINT NOT NULL,
    reason VARCHAR(255) NOT NULL,
    start_at DATETIME(6) NOT NULL,
    end_at DATETIME(6) NOT NULL,
    KEY ix_maintenance_unit_period (equipment_unit_id, start_at, end_at),
    CONSTRAINT fk_maintenance_unit FOREIGN KEY (equipment_unit_id) REFERENCES equipment_units (id),
    CONSTRAINT ck_maintenance_period CHECK (start_at < end_at)
) ENGINE = InnoDB;
