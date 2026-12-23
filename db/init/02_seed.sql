SET NAMES utf8mb4;

-- The guide's camera scenario starts 14 days after initialization.
-- The times in this script are UTC (13:00 UTC = 10:00 in America/Bahia).
SET @demo_day = DATE_ADD(UTC_DATE(), INTERVAL 14 DAY);
SET @early_day = @demo_day - INTERVAL 7 DAY;
SET @previous_day = @demo_day - INTERVAL 1 DAY;
SET @next_day = @demo_day + INTERVAL 1 DAY;
SET @later_day = @demo_day + INTERVAL 6 DAY;
SET @past_day = @demo_day - INTERVAL 17 DAY;
SET @demo_start = TIMESTAMP(@demo_day, '13:00:00');
SET @demo_end = TIMESTAMP(@demo_day, '15:00:00');

START TRANSACTION;

INSERT INTO requesters (id, display_name) VALUES
    (1, 'Ana Ribeiro'),
    (2, 'Bruno Lima'),
    (3, 'Camila Santos'),
    (4, 'Diego Alves'),
    (5, 'Elisa Rocha'),
    (6, 'Felipe Costa'),
    (7, 'Gabriela Melo'),
    (8, 'Henrique Dias'),
    (9, 'Isabela Gomes'),
    (10, 'João Novaes'),
    (11, 'Larissa Souza'),
    (12, 'Mateus Barros');

INSERT INTO equipment_types (id, code, name) VALUES
    (1, 'CAMERA', 'Câmera digital'),
    (2, 'RECORDER', 'Gravador portátil'),
    (3, 'ROBOT_KIT', 'Kit de robótica'),
    (4, 'PROJECTOR', 'Projetor multimídia'),
    (5, 'PRINTER_3D', 'Impressora 3D');

INSERT INTO equipment_units (id, equipment_type_id, asset_tag) VALUES
    (1, 1, 'CAM-01'), (2, 1, 'CAM-02'), (3, 1, 'CAM-03'), (4, 1, 'CAM-04'),
    (5, 2, 'REC-01'), (6, 2, 'REC-02'), (7, 2, 'REC-03'), (8, 2, 'REC-04'),
    (9, 3, 'ROB-01'), (10, 3, 'ROB-02'), (11, 3, 'ROB-03'), (12, 3, 'ROB-04'),
    (13, 4, 'PRO-01'), (14, 4, 'PRO-02'), (15, 4, 'PRO-03'), (16, 4, 'PRO-04'),
    (17, 5, 'IMP-01'), (18, 5, 'IMP-02'), (19, 5, 'IMP-03'), (20, 5, 'IMP-04');

INSERT INTO reservations (id, requester_id, equipment_unit_id, start_at, end_at, status) VALUES
    (1, 1, 1, @demo_start, @demo_end, 'CONFIRMED'),
    (2, 2, 3, @demo_start, @demo_end, 'CANCELLED'),
    (3, 3, 5, TIMESTAMP(@early_day, '12:00:00'), TIMESTAMP(@early_day, '13:00:00'), 'CONFIRMED'),
    (4, 4, 6, TIMESTAMP(@early_day, '13:00:00'), TIMESTAMP(@early_day, '14:30:00'), 'CONFIRMED'),
    (5, 5, 9, TIMESTAMP(@early_day, '14:00:00'), TIMESTAMP(@early_day, '16:00:00'), 'CONFIRMED'),
    (6, 6, 10, TIMESTAMP(@early_day, '15:00:00'), TIMESTAMP(@early_day, '17:00:00'), 'CONFIRMED'),
    (7, 7, 13, TIMESTAMP(@previous_day, '12:00:00'), TIMESTAMP(@previous_day, '14:00:00'), 'CONFIRMED'),
    (8, 8, 14, TIMESTAMP(@previous_day, '14:00:00'), TIMESTAMP(@previous_day, '16:00:00'), 'CONFIRMED'),
    (9, 9, 17, TIMESTAMP(@previous_day, '15:00:00'), TIMESTAMP(@previous_day, '18:00:00'), 'CONFIRMED'),
    (10, 10, 18, TIMESTAMP(@previous_day, '15:00:00'), TIMESTAMP(@previous_day, '17:00:00'), 'CONFIRMED'),
    (11, 11, 4, TIMESTAMP(@next_day, '13:00:00'), TIMESTAMP(@next_day, '15:00:00'), 'CONFIRMED'),
    (12, 12, 2, TIMESTAMP(@next_day, '15:00:00'), TIMESTAMP(@next_day, '17:30:00'), 'CONFIRMED'),
    (13, 1, 7, TIMESTAMP(@next_day, '14:00:00'), TIMESTAMP(@next_day, '15:00:00'), 'CONFIRMED'),
    (14, 3, 11, TIMESTAMP(@next_day, '16:00:00'), TIMESTAMP(@next_day, '18:00:00'), 'CONFIRMED'),
    (15, 5, 15, TIMESTAMP(@later_day, '12:00:00'), TIMESTAMP(@later_day, '14:00:00'), 'CONFIRMED'),
    (16, 7, 19, TIMESTAMP(@later_day, '14:00:00'), TIMESTAMP(@later_day, '17:00:00'), 'CONFIRMED'),
    (17, 9, 20, TIMESTAMP(@later_day, '15:00:00'), TIMESTAMP(@later_day, '18:00:00'), 'CONFIRMED'),
    (18, 2, 6, TIMESTAMP(@early_day, '10:00:00'), TIMESTAMP(@early_day, '11:00:00'), 'CANCELLED'),
    (19, 4, 8, TIMESTAMP(@previous_day, '13:00:00'), TIMESTAMP(@previous_day, '15:00:00'), 'CANCELLED'),
    (20, 6, 12, TIMESTAMP(@next_day, '10:00:00'), TIMESTAMP(@next_day, '12:00:00'), 'CANCELLED'),
    (21, 8, 16, TIMESTAMP(@later_day, '12:00:00'), TIMESTAMP(@later_day, '14:00:00'), 'CANCELLED'),
    (22, 10, 17, TIMESTAMP(@past_day, '14:00:00'), TIMESTAMP(@past_day, '17:00:00'), 'CANCELLED'),
    (23, 11, 19, TIMESTAMP(@past_day, '15:00:00'), TIMESTAMP(@past_day, '17:00:00'), 'CANCELLED'),
    (24, 12, 20, TIMESTAMP(@later_day, '10:00:00'), TIMESTAMP(@later_day, '13:00:00'), 'CANCELLED');

INSERT INTO maintenance_blocks (id, equipment_unit_id, reason, start_at, end_at) VALUES
    (1, 2, 'Sensor calibration', @demo_start, @demo_end),
    (2, 5, 'Microphone inspection', TIMESTAMP(@previous_day, '13:00:00'), TIMESTAMP(@previous_day, '15:00:00')),
    (3, 9, 'Battery replacement', TIMESTAMP(@next_day, '13:00:00'), TIMESTAMP(@next_day, '16:00:00')),
    (4, 14, 'Lens cleaning', TIMESTAMP(@next_day, '16:00:00'), TIMESTAMP(@next_day, '18:00:00')),
    (5, 17, 'Nozzle replacement', TIMESTAMP(@later_day, '12:00:00'), TIMESTAMP(@later_day, '15:00:00')),
    (6, 18, 'Bed leveling', TIMESTAMP(@later_day, '14:00:00'), TIMESTAMP(@later_day, '16:00:00')),
    (7, 7, 'Firmware update', TIMESTAMP(@past_day, '13:00:00'), TIMESTAMP(@past_day, '14:30:00')),
    (8, 12, 'Motor inspection', TIMESTAMP(@past_day, '14:00:00'), TIMESTAMP(@past_day, '17:00:00'));

COMMIT;
