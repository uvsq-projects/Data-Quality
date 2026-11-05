CREATE SCHEMA IF NOT EXISTS quality;

CREATE OR REPLACE VIEW quality.v_plausibility_s3_csp_salaire_moyen AS
WITH parsed AS (
    SELECT CASE
        WHEN REPLACE(TRIM("Salair_Moyen"), ' ', '')
             ~ '^[0-9]+([.,][0-9]+)?$'
        THEN REPLACE(REPLACE(TRIM("Salair_Moyen"), ' ', ''), ',', '.')::numeric
    END AS value
    FROM raw.csp
)
SELECT
    'raw.csp.Salair_Moyen' AS object_name,
    20000::numeric AS lower_bound,
    50000::numeric AS upper_bound,
    COUNT(*) FILTER (WHERE value BETWEEN 20000 AND 50000)::numeric
        AS plausible_values,
    COUNT(value)::numeric AS non_null_values,
    COUNT(*) FILTER (WHERE value BETWEEN 20000 AND 50000)::numeric
        / NULLIF(COUNT(value)::numeric, 0) AS plausibility
FROM parsed;
