CREATE SCHEMA IF NOT EXISTS quality;

CREATE OR REPLACE VIEW quality.v_plausibility_s1_consumption_nb_kw_jour AS
WITH values_to_check AS (
    SELECT NULLIF(TRIM("NB_KW_Jour"), '') AS raw_value
    FROM raw.consommation_paris
),
parsed AS (
    SELECT CASE
        WHEN REPLACE(raw_value, ',', '.') ~ '^[0-9]+([.][0-9]+)?$'
        THEN REPLACE(raw_value, ',', '.')::numeric
    END AS value
    FROM values_to_check
)
SELECT
    'raw.consommation_paris.NB_KW_Jour' AS object_name,
    0.1::numeric AS lower_bound,
    1000::numeric AS upper_bound,
    COUNT(*) FILTER (WHERE value BETWEEN 0.1 AND 1000)::numeric
        AS plausible_values,
    COUNT(value)::numeric AS non_null_values,
    COUNT(*) FILTER (WHERE value BETWEEN 0.1 AND 1000)::numeric
        / NULLIF(COUNT(value)::numeric, 0) AS plausibility
FROM parsed;
