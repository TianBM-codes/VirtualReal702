-- MySQL 8.0. Select the application database before executing this whole file.
-- Stop writers first. DDL commits implicitly. Keep the backup until verification.
-- Mapping: measurement_id := old project_id; blank work_condition_id := 0.
-- Existing nonblank measurement_id must agree with project_id; otherwise abort.
DELIMITER $$
DROP PROCEDURE IF EXISTS migrate_test_load_level_measurement$$
CREATE PROCEDURE migrate_test_load_level_measurement()
main: BEGIN
    DECLARE old_column INT DEFAULT 0;
    DECLARE invalid_rows BIGINT DEFAULT 0;
    SELECT COUNT(*) INTO old_column FROM information_schema.COLUMNS
      WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='t_py_test_load_level_data' AND COLUMN_NAME='project_id';
    IF old_column=0 THEN
        -- Also supports upgrading a previously applied INT migration.
        ALTER TABLE t_py_test_load_level_data
           MODIFY COLUMN measurement_id BIGINT NOT NULL COMMENT '测量ID，原project_id',
           MODIFY COLUMN work_condition_id BIGINT NOT NULL DEFAULT 0 COMMENT '工况ID，0为历史未指定工况';
        SELECT 'ID columns are BIGINT; project_id already absent' AS migration_status;
        LEAVE main;
    END IF;
    SELECT COUNT(*) INTO invalid_rows FROM t_py_test_load_level_data
      WHERE project_id IS NULL OR project_id < 1 OR project_id > 9223372036854775807
         OR (COALESCE(TRIM(work_condition_id),'') <> '' AND
             (TRIM(work_condition_id) NOT REGEXP '^[0-9]+$'
              OR CAST(TRIM(work_condition_id) AS DECIMAL(65,0)) > 9223372036854775807))
         OR (COALESCE(TRIM(measurement_id),'') <> '' AND
             (TRIM(measurement_id) NOT REGEXP '^[0-9]+$'
              OR CAST(TRIM(measurement_id) AS DECIMAL(65,0)) <> project_id));
    IF invalid_rows > 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Invalid BIGINT IDs or measurement_id/project_id conflicts; resolve before migration';
    END IF;
    -- Deliberately no IF NOT EXISTS: never overwrite an earlier backup.
    CREATE TABLE t_py_test_load_level_data_backup_measurement LIKE t_py_test_load_level_data;
    INSERT INTO t_py_test_load_level_data_backup_measurement SELECT * FROM t_py_test_load_level_data;
    UPDATE t_py_test_load_level_data
       SET measurement_id=CAST(project_id AS CHAR),
           work_condition_id=COALESCE(NULLIF(TRIM(work_condition_id),''),'0');
    ALTER TABLE t_py_test_load_level_data
       MODIFY COLUMN measurement_id BIGINT NOT NULL COMMENT '测量ID，原project_id',
       MODIFY COLUMN work_condition_id BIGINT NOT NULL DEFAULT 0 COMMENT '工况ID，0为历史未指定工况',
       DROP COLUMN project_id;
    SELECT COUNT(*) AS migrated_rows FROM t_py_test_load_level_data;
END$$
CALL migrate_test_load_level_measurement()$$
DROP PROCEDURE migrate_test_load_level_measurement$$
DELIMITER ;
-- Verification (counts must agree):
SELECT COUNT(*) AS current_rows FROM t_py_test_load_level_data;
SELECT COUNT(*) AS backup_rows FROM t_py_test_load_level_data_backup_measurement;
SHOW COLUMNS FROM t_py_test_load_level_data;
-- Rollback if needed (stop application first; retains the migrated table):
-- RENAME TABLE t_py_test_load_level_data TO t_py_test_load_level_data_failed_measurement,
--   t_py_test_load_level_data_backup_measurement TO t_py_test_load_level_data;
