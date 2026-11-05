CREATE SCHEMA IF NOT EXISTS quality;

CREATE OR REPLACE VIEW quality.v_validity_s3_csp_salaries AS
WITH salary_values AS (
    SELECT
        'Salaire_Moyen' AS column_name,
        NULLIF(TRIM("Salair_Moyen"), '') AS raw_value
    FROM raw.csp

    UNION ALL

    SELECT
        'Salaire_Min' AS column_name,
        NULLIF(TRIM("Salaire_Min"), '') AS raw_value
    FROM raw.csp

    UNION ALL

    SELECT
        'Salaire_Max' AS column_name,
        NULLIF(TRIM("Salaire_Max"), '') AS raw_value
    FROM raw.csp
),
parsed_values AS (
    SELECT
        column_name,
        CASE
            WHEN REPLACE(raw_value, ' ', '')
                 ~ '^[0-9]+([.,][0-9]+)?$'
            THEN REPLACE(
                REPLACE(raw_value, ' ', ''),
                ',',
                '.'
            )::numeric
        END AS numeric_value
    FROM salary_values
)
SELECT
    'raw.csp.' || column_name AS object_name,
    COUNT(numeric_value) FILTER (
        WHERE numeric_value > 0
    )::numeric AS positive_values,
    COUNT(numeric_value)::numeric AS non_null_values,
    COUNT(numeric_value) FILTER (
        WHERE numeric_value > 0
    )::numeric / NULLIF(COUNT(numeric_value)::numeric, 0)
        AS numeric_validity
FROM parsed_values
GROUP BY column_name
ORDER BY column_name;