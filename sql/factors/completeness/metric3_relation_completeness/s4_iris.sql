CREATE SCHEMA IF NOT EXISTS quality;

CREATE OR REPLACE VIEW quality.v_relation_completeness_s4_iris AS
SELECT
    'raw.iris' AS table_name,
    COUNT(*) AS total_rows,
    3 AS total_attributes,
    (
        COUNT(*) FILTER (WHERE NULLIF(TRIM("ID_Rue"), '') IS NOT NULL)
        + COUNT(*) FILTER (WHERE NULLIF(TRIM("ID_Ville"), '') IS NOT NULL)
        + COUNT(*) FILTER (WHERE NULLIF(TRIM("ID_IRIS"), '') IS NOT NULL)
    ) AS non_null_values,
    COUNT(*)::numeric * 3 AS possible_values,
    (
        (
            COUNT(*) FILTER (WHERE NULLIF(TRIM("ID_Rue"), '') IS NOT NULL)
            + COUNT(*) FILTER (WHERE NULLIF(TRIM("ID_Ville"), '') IS NOT NULL)
            + COUNT(*) FILTER (WHERE NULLIF(TRIM("ID_IRIS"), '') IS NOT NULL)
        )::numeric / NULLIF(COUNT(*)::numeric * 3, 0)
    ) AS relation_completeness
FROM raw.iris;