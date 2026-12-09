-- Existing MySQL schema migration. Apply once; retains reading rows and the id primary key.
ALTER TABLE t_py_test_load_level_data
    DROP INDEX uk_project_sensor_level,
    DROP INDEX uk_project_sensor_sample,
    DROP COLUMN legacy_load_level,
    MODIFY COLUMN load_level VARCHAR(100) NOT NULL COMMENT 'load level';
