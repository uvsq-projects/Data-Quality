CREATE SCHEMA IF NOT EXISTS quality;

CREATE OR REPLACE VIEW quality.v_relation_completeness_s1_consumption AS
SELECT
    'raw.consommation_paris' AS table_name,
    COUNT(*) AS total_rows,
    5 AS total_attributes,
    (
        COUNT(*) FILTER (WHERE NULLIF(TRIM("ID_Adr"), '') IS NOT NULL)
        + COUNT(*) FILTER (WHERE NULLIF(TRIM("N"), '') IS NOT NULL)
        + COUNT(*) FILTER (WHERE NULLIF(TRIM("Nom_Rue"), '') IS NOT NULL)
        + COUNT(*) FILTER (WHERE NULLIF(TRIM("Code_Postal"), '') IS NOT NULL)
        + COUNT(*) FILTER (WHERE NULLIF(TRIM("NB_KW_Jour"), '') IS NOT NULL)
    ) AS non_null_values,
    COUNT(*)::numeric * 5 AS possible_values,
    (
        (
            COUNT(*) FILTER (WHERE NULLIF(TRIM("ID_Adr"), '') IS NOT NULL)
            + COUNT(*) FILTER (WHERE NULLIF(TRIM("N"), '') IS NOT NULL)
            + COUNT(*) FILTER (WHERE NULLIF(TRIM("Nom_Rue"), '') IS NOT NULL)
            + COUNT(*) FILTER (WHERE NULLIF(TRIM("Code_Postal"), '') IS NOT NULL)
            + COUNT(*) FILTER (WHERE NULLIF(TRIM("NB_KW_Jour"), '') IS NOT NULL)
        )::numeric / NULLIF(COUNT(*)::numeric * 5, 0)
    ) AS relation_completeness
FROM raw.consommation_paris;