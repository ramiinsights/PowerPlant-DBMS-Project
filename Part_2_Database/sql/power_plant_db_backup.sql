CREATE DATABASE power_plant_db;

USE power_plant_db;

USE power_plant_db;

CREATE TABLE power_plant (
    plant_id VARCHAR(10) PRIMARY KEY,
    plant_name VARCHAR(100) NOT NULL,
    location VARCHAR(100) NOT NULL,
    fuel_type VARCHAR(50) NOT NULL,
    capacity_mw INT NOT NULL,
    status VARCHAR(20) NOT NULL
);


SHOW TABLES;


INSERT INTO power_plant
(plant_id, plant_name, location, fuel_type, capacity_mw, status)
VALUES
('PP001', 'Meghna Power Plant', 'Dhaka', 'Natural Gas', 500, 'Running');

SELECT * FROM power_plant;



USE power_plant_db;

CREATE TABLE generating_unit (
    unit_id VARCHAR(10) PRIMARY KEY,
    plant_id VARCHAR(10) NOT NULL,
    unit_name VARCHAR(100) NOT NULL,
    capacity_mw INT NOT NULL,
    status VARCHAR(20) NOT NULL,
    
    FOREIGN KEY (plant_id) REFERENCES power_plant(plant_id)
);

INSERT INTO generating_unit
(unit_id, plant_id, unit_name, capacity_mw, status)
VALUES
('U001', 'PP001', 'Generating Unit 1', 250, 'Running'),
('U002', 'PP001', 'Generating Unit 2', 250, 'Running');


SELECT * FROM generating_unit;


USE power_plant_db;

CREATE TABLE generation_record (
    generation_id VARCHAR(10) PRIMARY KEY,
    unit_id VARCHAR(10) NOT NULL,
    generation_mw INT NOT NULL,
    generation_date DATE NOT NULL,

    FOREIGN KEY (unit_id)
        REFERENCES generating_unit(unit_id)
);

INSERT INTO generation_record
(generation_id, unit_id, generation_mw, generation_date)
VALUES
('G001', 'U001', 220, '2026-10-09'),
('G002', 'U002', 210, '2026-10-09');


SELECT * FROM generation_record;


USE power_plant_db;

CREATE TABLE transmission_line (
    line_id VARCHAR(10) PRIMARY KEY,
    line_name VARCHAR(100) NOT NULL,
    voltage_kv INT NOT NULL,
    distance_km INT NOT NULL,
    capacity_mw INT NOT NULL,
    status VARCHAR(20) NOT NULL
);


INSERT INTO transmission_line
(line_id, line_name, voltage_kv, distance_km, capacity_mw, status)
VALUES
('TL001', 'Dhaka Transmission Line', 230, 75, 500, 'Active');


SELECT * FROM transmission_line;


USE power_plant_db;

CREATE TABLE substation (
    substation_id VARCHAR(10) PRIMARY KEY,
    substation_name VARCHAR(100) NOT NULL,
    substation_type VARCHAR(30) NOT NULL,
    voltage_in_kv INT NOT NULL,
    voltage_out_kv INT NOT NULL,
    capacity_mva INT NOT NULL,
    status VARCHAR(20) NOT NULL
);

INSERT INTO substation
(substation_id, substation_name, substation_type,
 voltage_in_kv, voltage_out_kv, capacity_mva, status)
VALUES
('GS001', 'Dhaka Grid Substation', 'Grid',
 230, 132, 500, 'Active'),

('DS001', 'Mirpur Distribution Substation', 'Distribution',
 132, 33, 200, 'Active');

SELECT * FROM substation;


USE power_plant_db;

CREATE TABLE distribution_feeder (
    feeder_id VARCHAR(10) PRIMARY KEY,
    feeder_name VARCHAR(100) NOT NULL,
    substation_id VARCHAR(10) NOT NULL,
    area VARCHAR(100) NOT NULL,
    voltage_kv INT NOT NULL,
    status VARCHAR(20) NOT NULL,

    FOREIGN KEY (substation_id)
        REFERENCES substation(substation_id)
);


INSERT INTO distribution_feeder
(feeder_id, feeder_name, substation_id, area, voltage_kv, status)
VALUES
('FD001', 'Mirpur Feeder', 'DS001', 'Mirpur', 33, 'Active'),
('FD002', 'Uttara Feeder', 'DS001', 'Uttara', 33, 'Active');


SELECT * FROM distribution_feeder;


USE power_plant_db;

CREATE TABLE area (
    area_id VARCHAR(10) PRIMARY KEY,
    area_name VARCHAR(100) NOT NULL,
    feeder_id VARCHAR(10) NOT NULL,

    FOREIGN KEY (feeder_id)
        REFERENCES distribution_feeder(feeder_id)
);

INSERT INTO area
(area_id, area_name, feeder_id)
VALUES
('A001', 'Mirpur', 'FD001'),
('A002', 'Uttara', 'FD002');

SELECT * FROM area;



CREATE TABLE demand_record (
    demand_id VARCHAR(10) PRIMARY KEY,
    area_id VARCHAR(10),
    demand_mw INT NOT NULL,
    demand_date DATE NOT NULL,

    FOREIGN KEY (area_id)
        REFERENCES area(area_id)
);

INSERT INTO demand_record
(demand_id, area_id, demand_mw, demand_date)
VALUES
('D001', 'A001', 150, '2026-10-09'),
('D002', 'A002', 120, '2026-10-09');

SELECT * FROM demand_record;



CREATE TABLE maintenance (
    maintenance_id VARCHAR(10) PRIMARY KEY,
    unit_id VARCHAR(10),
    maintenance_type VARCHAR(50),
    start_date DATE NOT NULL,
    end_date DATE,
    status VARCHAR(20) NOT NULL,

    FOREIGN KEY (unit_id)
        REFERENCES generating_unit(unit_id)
);

INSERT INTO maintenance
(maintenance_id, unit_id, maintenance_type, start_date, end_date, status)
VALUES
('M001', 'U001', 'Routine Maintenance', '2026-10-01', '2026-10-03', 'Completed'),
('M002', 'U002', 'Inspection', '2026-10-05', '2026-10-06', 'Completed');

SELECT * FROM maintenance;


CREATE TABLE outage (
    outage_id VARCHAR(10) PRIMARY KEY,
    unit_id VARCHAR(10),
    outage_reason VARCHAR(100),
    start_time DATETIME NOT NULL,
    end_time DATETIME,
    status VARCHAR(20) NOT NULL,

    FOREIGN KEY (unit_id)
        REFERENCES generating_unit(unit_id)
);

INSERT INTO outage
(outage_id, unit_id, outage_reason, start_time, end_time, status)
VALUES
('O001', 'U001', 'Scheduled Maintenance',
 '2026-10-01 08:00:00', '2026-10-03 18:00:00', 'Resolved'),

('O002', 'U002', 'Inspection',
 '2026-10-05 09:00:00', '2026-10-06 17:00:00', 'Resolved');

SELECT * FROM outage;

USE power_plant_db;

SELECT * FROM power_plant;

SELECT plant_name
FROM power_plant;

SELECT plant_name, location, capacity_mw
FROM power_plant;

SELECT * FROM generating_unit;

SELECT * FROM generation_record;


USE power_plant_db;

SELECT * FROM power_plant;

SELECT * FROM generating_unit;

SELECT * FROM generation_record;

SELECT * FROM transmission_line;

SELECT * FROM demand_record;

SELECT *
FROM power_plant
WHERE location = 'Dhaka';


SELECT *
FROM generating_unit
WHERE capacity_mw > 200;

SELECT *
FROM generation_record
WHERE unit_id = 'U001';

SELECT *
FROM demand_record
WHERE demand_mw > 200;

SELECT *
FROM power_plant
WHERE status = 'Running';


SELECT *
FROM generating_unit
WHERE capacity_mw = 250
AND status = 'Running';


SELECT *
FROM demand_record
WHERE area_id = 'A001'
OR area_id = 'A002';

SELECT *
FROM generating_unit
WHERE capacity_mw = 250
OR status = 'Stopped';


SELECT *
FROM power_plant
WHERE NOT status = 'Running';

SELECT *
FROM power_plant
WHERE status != 'Running';

SELECT *
FROM generation_record
ORDER BY generation_mw DESC;


SELECT *
FROM demand_record
ORDER BY demand_mw ASC;

SELECT *
FROM generating_unit
ORDER BY capacity_mw DESC;

SELECT *
FROM generation_record
LIMIT 1;

SELECT *
FROM generation_record
ORDER BY generation_mw DESC
LIMIT 1;

SELECT *
FROM demand_record
ORDER BY demand_mw DESC
LIMIT 2;


SELECT COUNT(*) AS total_units
FROM generating_unit;


SELECT COUNT(*) AS total_generation_records
FROM generation_record;

SELECT SUM(generation_mw) AS total_generation_mw
FROM generation_record;

SELECT SUM(demand_mw) AS total_demand_mw
FROM demand_record;

SELECT AVG(generation_mw) AS average_generation_mw
FROM generation_record;

SELECT MAX(generation_mw) AS maximum_generation_mw
FROM generation_record;

SELECT MIN(generation_mw) AS minimum_generation_mw
FROM generation_record;


SELECT
    COUNT(*) AS total_records,
    SUM(generation_mw) AS total_generation_mw,
    AVG(generation_mw) AS average_generation_mw,
    MAX(generation_mw) AS maximum_generation_mw,
    MIN(generation_mw) AS minimum_generation_mw
FROM generation_record;

SELECT
    unit_id,
    SUM(generation_mw) AS total_generation_mw
FROM generation_record
GROUP BY unit_id;

SELECT
    area_id,
    SUM(demand_mw) AS total_demand_mw
FROM demand_record
GROUP BY area_id;

SELECT
    unit_id,
    COUNT(*) AS total_records
FROM generation_record
GROUP BY unit_id;

SELECT
    unit_id,
    AVG(generation_mw) AS average_generation_mw
FROM generation_record
GROUP BY unit_id;

SELECT
    unit_id,
    SUM(generation_mw) AS total_generation_mw
FROM generation_record
GROUP BY unit_id
HAVING SUM(generation_mw) > 200;

SELECT AVG(generation_mw)
FROM generation_record;

SELECT *
FROM generation_record
WHERE generation_mw > (
    SELECT AVG(generation_mw)
    FROM generation_record
);

SELECT *
FROM generating_unit
WHERE capacity_mw > (
    SELECT AVG(capacity_mw)
    FROM generating_unit
);


SELECT *
FROM demand_record
WHERE demand_mw < (
    SELECT AVG(demand_mw)
    FROM demand_record
);

USE power_plant_db;

CREATE VIEW unit_view AS
SELECT
    unit_id,
    unit_name,
    capacity_mw,
    status
FROM generating_unit;

SELECT * FROM unit_view;


CREATE VIEW generation_summary AS
SELECT
    gu.unit_id,
    gu.unit_name,
    gr.generation_mw,
    gr.generation_date
FROM generating_unit AS gu
JOIN generation_record AS gr
    ON gu.unit_id = gr.unit_id;


SELECT * FROM generation_summary;



SELECT *
FROM generation_summary
WHERE generation_mw > 215;

SELECT unit_name, generation_mw
FROM generation_summary;


SHOW FULL TABLES
WHERE Table_type = 'VIEW';

DROP VIEW generation_summary;


USE power_plant_db;

CREATE TABLE generation_audit_log (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    generation_id VARCHAR(10) NOT NULL,
    unit_id VARCHAR(10) NOT NULL,
    generation_mw INT NOT NULL,
    action_type VARCHAR(20) NOT NULL,
    action_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

DELIMITER //

CREATE TRIGGER after_generation_insert
AFTER INSERT ON generation_record
FOR EACH ROW
BEGIN
    INSERT INTO generation_audit_log (
        generation_id,
        unit_id,
        generation_mw,
        action_type
    )
    VALUES (
        NEW.generation_id,
        NEW.unit_id,
        NEW.generation_mw,
        'INSERT'
    );
END //

DELIMITER ;


INSERT INTO generation_record (
    generation_id,
    unit_id,
    generation_mw,
    generation_date
)
VALUES (
    'G003',
    'U001',
    200,
    '2026-10-09'
);

SELECT * FROM generation_audit_log;

SHOW TRIGGERS;

SHOW CREATE TRIGGER after_generation_insert;


USE power_plant_db;

DELIMITER //

CREATE PROCEDURE GetTotalGeneration()
BEGIN
    SELECT
        SUM(generation_mw) AS total_generation_mw
    FROM generation_record;
END //

DELIMITER ;



CALL GetTotalGeneration();


DELIMITER //

CREATE PROCEDURE GetUnitGeneration(
    IN p_unit_id VARCHAR(10)
)
BEGIN
    SELECT
        unit_id,
        SUM(generation_mw) AS total_generation_mw
    FROM generation_record
    WHERE unit_id = p_unit_id
    GROUP BY unit_id;
END //

DELIMITER ;


CALL GetUnitGeneration('U001');


DELIMITER //

CREATE PROCEDURE GetAllPowerPlants()
BEGIN
    SELECT *
    FROM power_plant;
END //

DELIMITER ;

CALL GetAllPowerPlants();

SHOW PROCEDURE STATUS
WHERE Db = 'power_plant_db';












