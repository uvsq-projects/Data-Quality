CREATE OR REPLACE VIEW quality.v_completeness_s3_csp AS
SELECT
    'raw.csp' AS table_name,
    metric.column_name,
    metric.non_null_values,
    metric.total_rows,
    metric.non_null_values / NULLIF(metric.total_rows, 0) AS completeness
FROM (
    SELECT
        'Salair_Moyen' AS column_name,
        COUNT(*) FILTER (
            WHERE NULLIF(TRIM("Salair_Moyen"), '') IS NOT NULL
        )::numeric AS non_null_values,
        COUNT(*)::numeric AS total_rows
    FROM raw.csp

    UNION ALL

    SELECT
        'Salaire_Min',
        COUNT(*) FILTER (
            WHERE NULLIF(TRIM("Salaire_Min"), '') IS NOT NULL
        )::numeric,
        COUNT(*)::numeric
    FROM raw.csp

    UNION ALL

    SELECT
        'Salaire_Max',
        COUNT(*) FILTER (
            WHERE NULLIF(TRIM("Salaire_Max"), '') IS NOT NULL
        )::numeric,
        COUNT(*)::numeric
    FROM raw.csp
) AS metric;