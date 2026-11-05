CREATE SCHEMA IF NOT EXISTS quality;

CREATE OR REPLACE VIEW quality.v_relation_completeness_s3_csp AS
SELECT
    'raw.csp' AS table_name,
    COUNT(*) AS total_rows,
    5 AS total_attributes,
    (
        COUNT(*) FILTER (WHERE NULLIF(TRIM("ID_CSP"), '') IS NOT NULL)
        + COUNT(*) FILTER (WHERE NULLIF(TRIM("Desc"), '') IS NOT NULL)
        + COUNT(*) FILTER (WHERE NULLIF(TRIM("Salair_Moyen"), '') IS NOT NULL)
        + COUNT(*) FILTER (WHERE NULLIF(TRIM("Salaire_Min"), '') IS NOT NULL)
        + COUNT(*) FILTER (WHERE NULLIF(TRIM("Salaire_Max"), '') IS NOT NULL)
    ) AS non_null_values,
    COUNT(*)::numeric * 5 AS possible_values,
    (
        (
            COUNT(*) FILTER (WHERE NULLIF(TRIM("ID_CSP"), '') IS NOT NULL)
            + COUNT(*) FILTER (WHERE NULLIF(TRIM("Desc"), '') IS NOT NULL)
            + COUNT(*) FILTER (WHERE NULLIF(TRIM("Salair_Moyen"), '') IS NOT NULL)
            + COUNT(*) FILTER (WHERE NULLIF(TRIM("Salaire_Min"), '') IS NOT NULL)
            + COUNT(*) FILTER (WHERE NULLIF(TRIM("Salaire_Max"), '') IS NOT NULL)
        )::numeric / NULLIF(COUNT(*)::numeric * 5, 0)
    ) AS relation_completeness
FROM raw.csp;