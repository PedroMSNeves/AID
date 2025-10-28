DROP DATABASE IF EXISTS db_b_dw;

CREATE DATABASE db_b_dw;

USE db_b_dw;

CREATE TABLE time (
    time_id INT PRIMARY KEY,
    year INT NOT NULL,
    season_nr INT NOT NULL,
    season_name ENUM('Winter', 'Spring', 'Summer', 'Autumn') NOT NULL,
    month_nr INT NOT NULL,
    month_name VARCHAR(15) NOT NULL
    );

CREATE TABLE location (
    location_id INT PRIMARY KEY,
    region VARCHAR(75) NOT NULL,
    municipality VARCHAR(75) NOT NULL,
    parish VARCHAR(75) NOT NULL
    );

-- fact table
CREATE TABLE energy_consumption (
    time_id INT NOT NULL,
    location_id INT NOT NULL,
    consumption DECIMAL(20,5) NOT NULL,
    total_contracts INT NOT NULL,
    total_smart_contracts INT NOT NULL,
    FOREIGN KEY (time_id) REFERENCES time(time_id),
	FOREIGN KEY (location_id) REFERENCES location(location_id),
	PRIMARY KEY (time_id, location_id)
    );

DROP PROCEDURE IF EXISTS populate_time;
DELIMITER $$

CREATE PROCEDURE populate_time()
BEGIN
    DECLARE todays_date DATE;
    DECLARE end_date DATE;

    -- Initialize the start and end dates
    SET todays_date = '2018-01-01';
    SET end_date = '2030-12-31';

    -- Loop through each date
    WHILE todays_date <= end_date DO
        INSERT INTO time (
            time_id,
	    year,
	    season_nr,
	    season_name,
	    month_nr,
	    month_name
        )
        VALUES (
            -- Date ID format: YYYYMM
            YEAR(todays_date) * 100 + MONTH(todays_date),
            -- Year number
            YEAR(todays_date),
	    -- Season_nr
	    CASE
                WHEN MONTH(todays_date) IN (12,1,2) THEN 1
                WHEN MONTH(todays_date) IN (3,4,5) THEN 2
                WHEN MONTH(todays_date) IN (6,7,8) THEN 3
                WHEN MONTH(todays_date) IN (9,10,11) THEN 4
                ELSE 5
            END,
            -- Season_name
            CASE
                WHEN MONTH(todays_date) IN (12,1,2) THEN 'Winter'
                WHEN MONTH(todays_date) IN (3,4,5) THEN 'Spring'
                WHEN MONTH(todays_date) IN (6,7,8) THEN 'Summer'
                WHEN MONTH(todays_date) IN (9,10,11) THEN 'Autumn'
                ELSE 'Unknown'
            END,
	    -- Month number
            MONTH(todays_date),
            -- Month name
            MONTHNAME(todays_date)
        );

        -- Increment the date by one day
        SET todays_date = DATE_ADD(todays_date, INTERVAL 1 MONTH);
    END WHILE;
END$$

DELIMITER ;

-- Execute the procedure to populate the table
CALL populate_time();




