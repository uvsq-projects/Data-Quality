CREATE SCHEMA IF NOT EXISTS quality;

CREATE OR REPLACE VIEW quality.v_clean_relation_population_consumption_s1 AS
WITH candidate_counts AS (
    SELECT
        p.id_personne,
        NULLIF(btrim(p.adresse), '') AS address,
        COUNT(DISTINCT c.id_adr)::numeric AS candidate_count
    FROM clean.population_paris AS p
    LEFT JOIN clean.population_consommation_candidates_paris AS c
        ON c.id_personne = p.id_personne
    GROUP BY p.id_personne, p.adresse
)
SELECT
    'clean S1 population to consumption' AS relationship_name,
    COUNT(*)::numeric AS total_rows,
    COUNT(*) FILTER (WHERE address IS NULL)::numeric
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
