-- Inserimento movimenti di oggi (Azure SQL compatibile)
DECLARE @counter INT = 0;
DECLARE @train_id INT;

DECLARE train_cursor CURSOR FOR
SELECT TOP 5 train_id
FROM train
ORDER BY train_id;

OPEN train_cursor;

FETCH NEXT FROM train_cursor INTO @train_id;

WHILE @@FETCH_STATUS = 0
BEGIN
    SET @counter = @counter + 1;

    -- Movimento del mattino
    INSERT INTO train_movement
    (train_id, planned_arrival_time, planned_departure_time, 
     origin_station_name, destination_station_name, is_stop, assigned_track_id)
    VALUES
    (
        @train_id,
        DATEADD(HOUR, @counter * 2, CAST(GETDATE() AS DATETIME)),
        DATEADD(HOUR, @counter * 2 + 1, CAST(GETDATE() AS DATETIME)),
        'Milano Centrale',
        'Roma Termini',
        1,  -- TRUE
        @counter
    );

    -- Movimento del pomeriggio
    INSERT INTO train_movement
    (train_id, planned_arrival_time, planned_departure_time, 
     origin_station_name, destination_station_name, is_stop, assigned_track_id)
    VALUES
    (
        @train_id,
        DATEADD(HOUR, @counter * 2 + 8, CAST(GETDATE() AS DATETIME)),
        DATEADD(HOUR, @counter * 2 + 9, CAST(GETDATE() AS DATETIME)),
        'Roma Termini',
        'Napoli Centrale',
        1,  -- TRUE
        @counter
    );

    FETCH NEXT FROM train_cursor INTO @train_id;
END

CLOSE train_cursor;
DEALLOCATE train_cursor;

-- Query per verificare i dati inseriti
SELECT 'Train Types' as table_name, COUNT(*) as count FROM train_type
UNION ALL
SELECT 'Tracks', COUNT(*) FROM track
UNION ALL
SELECT 'Zones', COUNT(*) FROM zone
UNION ALL
SELECT 'Trains', COUNT(*) FROM train
UNION ALL
SELECT 'Train Movements', COUNT(*) FROM train_movement;

-- Query per vedere i movimenti di oggi
SELECT 
    tm.movement_id,
    t.train_code,
    tt.description as train_type,
    tm.origin_station_name,
    tm.destination_station_name,
    FORMAT(tm.planned_arrival_time, 'HH:mm') as arrival,
    FORMAT(tm.planned_departure_time, 'HH:mm') as departure,
    tr.track_number
FROM train_movement tm
JOIN train t ON tm.train_id = t.train_id
JOIN train_type tt ON t.type_code = tt.type_code
LEFT JOIN track tr ON tm.assigned_track_id = tr.track_id
WHERE CAST(tm.planned_arrival_time AS DATE) = CAST(GETDATE() AS DATE)
ORDER BY tm.planned_arrival_time;
