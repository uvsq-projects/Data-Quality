CREATE SCHEMA IF NOT EXISTS quality;

CREATE OR REPLACE VIEW quality.v_relation_population_consumption_s1 AS
WITH population_rows AS (
    SELECT
        row_number() OVER () AS source_row,
        NULLIF(btrim("Adresse"), '') AS address
    FROM raw.population_paris
),
candidate_counts AS (
    SELECT
        p.source_row,
        p.address,
        COUNT(DISTINCT NULLIF(btrim(c."ID_Adr"), ''))::numeric
            AS candidate_count
    FROM population_rows AS p
    LEFT JOIN raw.consommation_paris AS c
        ON p.address IS NOT NULL
       AND NULLIF(btrim(c."N"), '') ~ '^[0-9]+$'
       AND stage.normalize_text(p.address)
           ~ ('(^| )' || btrim(c."N") || '( |$)')
       AND stage.normalize_text(c."Nom_Rue") IS NOT NULL
       AND stage.normalize_text(p.address)
           LIKE '%' || stage.normalize_text(c."Nom_Rue") || '%'
    GROUP BY p.source_row, p.address
)
SELECT
    'S1 population to consumption' AS relationship_name,
    COUNT(*)::numeric AS total_rows,
    COUNT(*) FILTER (WHERE address IS NULL)::numeric AS missing_source_values,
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
