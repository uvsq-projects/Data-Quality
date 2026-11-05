CREATE SCHEMA IF NOT EXISTS quality;

CREATE OR REPLACE VIEW quality.v_integrity_s3_csp_salary_order AS
WITH parsed AS (
    SELECT
        REPLACE(TRIM("Salair_Moyen"), ' ', '')::numeric AS salaire_moyen,
        REPLACE(TRIM("Salaire_Min"), ' ', '')::numeric AS salaire_min,
        REPLACE(TRIM("Salaire_Max"), ' ', '')::numeric AS salaire_max
    FROM raw.csp
    WHERE TRIM("Salair_Moyen") ~ '^[0-9]+$'
      AND TRIM("Salaire_Min") ~ '^[0-9]+$'
      AND TRIM("Salaire_Max") ~ '^[0-9]+$'
)
SELECT
    'raw.csp' AS object_name,
    COUNT(*) FILTER (
        WHERE salaire_min <= salaire_moyen
          AND salaire_moyen <= salaire_max
    )::numeric AS conform_rows,
    COUNT(*)::numeric AS tested_rows,
    COUNT(*) FILTER (
        WHERE salaire_min <= salaire_moyen
          AND salaire_moyen <= salaire_max
    )::numeric / NULLIF(COUNT(*)::numeric, 0) AS integrity_rate
FROM parsed;
