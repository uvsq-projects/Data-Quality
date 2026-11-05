CREATE SCHEMA IF NOT EXISTS quality;

CREATE OR REPLACE VIEW quality.v_validity_s1_consumption_nb_kw_jour AS
WITH values_to_check AS (
    SELECT
        NULLIF(TRIM("NB_KW_Jour"), '') AS raw_value
    FROM raw.consommation_paris
),
parsed_values AS (
    SELECT
        CASE
            WHEN REPLACE(raw_value, ',', '.') ~ '^[0-9]+([.][0-9]+)?$'
            THEN REPLACE(raw_value, ',', '.')::numeric
        END AS numeric_value
    FROM values_to_check
)
SELECT
    'raw.consommation_paris.NB_KW_Jour' AS object_name,
    COUNT(numeric_value) FILTER (
        WHERE numeric_value > 0
    )::numeric AS positive_values,
    COUNT(numeric_value)::numeric AS non_null_values,
    COUNT(numeric_value) FILTER (
        WHERE numeric_value > 0
    )::numeric / NULLIF(COUNT(numeric_value)::numeric, 0)
        AS numeric_validity
FROM parsed_values;