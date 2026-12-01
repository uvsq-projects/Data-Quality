CREATE SCHEMA IF NOT EXISTS quality;

CREATE OR REPLACE VIEW quality.v_relation_consumption_iris_s2 AS
WITH consumption_rows AS (
    SELECT
        row_number() OVER () AS source_row,
        NULLIF(btrim("Nom_Rue"), '') AS street
    FROM raw.consommation_evry
),
candidate_counts AS (
    SELECT
        c.source_row,
        c.street,
        COUNT(DISTINCT NULLIF(btrim(i."ID_IRIS"), ''))::numeric
            AS candidate_count
    FROM consumption_rows AS c
    LEFT JOIN raw.iris AS i
        ON c.street IS NOT NULL
       AND stage.normalize_text(i."ID_Ville") = 'evry courcouronnes'
       AND stage.normalize_text(c.street) = stage.normalize_text(i."ID_Rue")
    GROUP BY c.source_row, c.street
)
SELECT
    'S2 consumption to IRIS' AS relationship_name,
    COUNT(*)::numeric AS total_rows,
    COUNT(*) FILTER (WHERE street IS NULL)::numeric AS missing_source_values,
    COUNT(*) FILTER (WHERE candidate_count = 0)::numeric AS unmatched_rows,
    COUNT(*) FILTER (WHERE candidate_count = 1)::numeric AS unique_match_rows,
    COUNT(*) FILTER (WHERE candidate_count > 1)::numeric AS ambiguous_rows,
    COUNT(*) FILTER (WHERE candidate_count > 0)::numeric AS linked_rows,
    COUNT(*) FILTER (WHERE candidate_count > 0)::numeric
        / NULLIF(COUNT(*)::numeric, 0) AS link_coverage,
    COUNT(*) FILTER (WHERE candidate_count > 1)::numeric
        / NULLIF(COUNT(*)::numeric, 0) AS ambiguity_rate_all_rows,
    COUNT(*) FILTER (WHERE candidate_count > 1)::numeric
        / NULLIF(COUNT(*) FILTER (WHERE candidate_count > 0)::numeric, 0)
        AS ambiguity_rate_linked
FROM candidate_counts;
