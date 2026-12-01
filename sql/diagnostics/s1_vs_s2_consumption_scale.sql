CREATE SCHEMA IF NOT EXISTS quality;

CREATE OR REPLACE VIEW quality.v_scale_difference_s1_vs_s2_consumption AS
WITH values_by_source AS (
    SELECT
        'S1' AS source_name,
        REPLACE(TRIM("NB_KW_Jour"), ',', '.')::numeric AS value
    FROM raw.consommation_paris
    WHERE NULLIF(TRIM("NB_KW_Jour"), '') IS NOT NULL
      AND REPLACE(TRIM("NB_KW_Jour"), ',', '.') ~ '^[0-9]+([.][0-9]+)?$'
    UNION ALL
    SELECT
        'S2',
        REPLACE(TRIM("NB_KW_Jour"), ',', '.')::numeric
    FROM raw.consommation_evry
    WHERE NULLIF(TRIM("NB_KW_Jour"), '') IS NOT NULL
      AND REPLACE(TRIM("NB_KW_Jour"), ',', '.') ~ '^[0-9]+([.][0-9]+)?$'
),
medians AS (
    SELECT
        percentile_cont(0.5) WITHIN GROUP (ORDER BY value)
            FILTER (WHERE source_name = 'S1') AS median_s1,
        percentile_cont(0.5) WITHIN GROUP (ORDER BY value)
            FILTER (WHERE source_name = 'S2') AS median_s2
    FROM values_by_source
)
SELECT
    'S1.NB_KW_Jour / S2.NB_KW_Jour' AS object_name,
    median_s1,
    median_s2,
    median_s1 / NULLIF(median_s2, 0) AS scale_ratio
FROM medians;
