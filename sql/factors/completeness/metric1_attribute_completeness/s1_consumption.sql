CREATE OR REPLACE VIEW quality.v_completeness_s1_consumption AS
SELECT
    'raw.consommation_paris' AS table_name,
    metric.column_name,
    metric.non_null_values,
    metric.total_rows,
    metric.non_null_values / NULLIF(metric.total_rows, 0) AS completeness
FROM (
    SELECT
        'Nom_Rue' AS column_name,
        COUNT(*) FILTER (
            WHERE NULLIF(TRIM("Nom_Rue"), '') IS NOT NULL
        )::numeric AS non_null_values,
        COUNT(*)::numeric AS total_rows
    FROM raw.consommation_paris

    UNION ALL

    SELECT
        'Code_Postal',
        COUNT(*) FILTER (
            WHERE NULLIF(TRIM("Code_Postal"), '') IS NOT NULL
        )::numeric,
        COUNT(*)::numeric
    FROM raw.consommation_paris

    UNION ALL

    SELECT
        'NB_KW_Jour',
        COUNT(*) FILTER (
            WHERE NULLIF(TRIM("NB_KW_Jour"), '') IS NOT NULL
        )::numeric,
        COUNT(*)::numeric
    FROM raw.consommation_paris
) AS metric;