CREATE SCHEMA IF NOT EXISTS quality;

CREATE OR REPLACE VIEW quality.v_clean_relation_consumption_iris_s1 AS
WITH candidate_counts AS (
    SELECT
        c.id_adr,
        c.nom_rue,
        COUNT(DISTINCT m.id_iris)::numeric AS candidate_count
    FROM clean.consommation_paris AS c
    LEFT JOIN clean.consommation_iris_paris AS m
        ON m.id_adr = c.id_adr
    GROUP BY c.id_adr, c.nom_rue
)
SELECT
    'clean S1 consumption to IRIS' AS relationship_name,
    COUNT(*)::numeric AS total_rows,
    COUNT(*) FILTER (WHERE NULLIF(btrim(nom_rue), '') IS NULL)::numeric
        AS missing_source_values,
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
