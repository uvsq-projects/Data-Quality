CREATE OR REPLACE VIEW quality.v_completeness_s1_population AS
SELECT
    'raw.population_paris' AS table_name,
    metric.column_name,
    metric.non_null_values,
    metric.total_rows,
    metric.non_null_values / NULLIF(metric.total_rows, 0) AS completeness
FROM (
    SELECT
        'Nom' AS column_name,
        COUNT(*) FILTER (
            WHERE NULLIF(TRIM("Nom"), '') IS NOT NULL
        )::numeric AS non_null_values,
        COUNT(*)::numeric AS total_rows
    FROM raw.population_paris

    UNION ALL

    SELECT
        'Prénom',
        COUNT(*) FILTER (
            WHERE NULLIF(TRIM("Prénom"), '') IS NOT NULL
        )::numeric,
        COUNT(*)::numeric
    FROM raw.population_paris

    UNION ALL

    SELECT
        'Adresse',
        COUNT(*) FILTER (
            WHERE NULLIF(TRIM("Adresse"), '') IS NOT NULL
        )::numeric,
        COUNT(*)::numeric
    FROM raw.population_paris

    UNION ALL

    SELECT
        'CSP',
        COUNT(*) FILTER (
            WHERE NULLIF(TRIM("CSP"), '') IS NOT NULL
        )::numeric,
        COUNT(*)::numeric
    FROM raw.population_paris
) AS metric;