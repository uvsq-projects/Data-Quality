CREATE SCHEMA IF NOT EXISTS quality;

CREATE OR REPLACE VIEW quality.v_relation_completeness_s1_population AS
SELECT
    'raw.population_paris' AS table_name,
    COUNT(*) AS total_rows,
    5 AS total_attributes,
    (
        COUNT(*) FILTER (WHERE NULLIF(TRIM("ID_Personne"), '') IS NOT NULL)
        + COUNT(*) FILTER (WHERE NULLIF(TRIM("Nom"), '') IS NOT NULL)
        + COUNT(*) FILTER (WHERE NULLIF(TRIM("Prénom"), '') IS NOT NULL)
        + COUNT(*) FILTER (WHERE NULLIF(TRIM("Adresse"), '') IS NOT NULL)
        + COUNT(*) FILTER (WHERE NULLIF(TRIM("CSP"), '') IS NOT NULL)
    ) AS non_null_values,
    COUNT(*)::numeric * 5 AS possible_values,
    (
        (
            COUNT(*) FILTER (WHERE NULLIF(TRIM("ID_Personne"), '') IS NOT NULL)
            + COUNT(*) FILTER (WHERE NULLIF(TRIM("Nom"), '') IS NOT NULL)
            + COUNT(*) FILTER (WHERE NULLIF(TRIM("Prénom"), '') IS NOT NULL)
            + COUNT(*) FILTER (WHERE NULLIF(TRIM("Adresse"), '') IS NOT NULL)
            + COUNT(*) FILTER (WHERE NULLIF(TRIM("CSP"), '') IS NOT NULL)
        )::numeric / NULLIF(COUNT(*)::numeric * 5, 0)
    ) AS relation_completeness
FROM raw.population_paris;