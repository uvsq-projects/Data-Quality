CREATE SCHEMA IF NOT EXISTS quality;

CREATE OR REPLACE VIEW quality.v_duplicate_detection AS
SELECT
    'raw.consommation_paris (exact rows)' AS check_target,
    COUNT(*)::numeric AS total_rows,
    (COUNT(*) - COUNT(DISTINCT (btrim("ID_Adr"), btrim("N"), lower(btrim("Nom_Rue")), btrim("Code_Postal"), btrim("NB_KW_Jour"))))::numeric AS duplicate_count
FROM raw.consommation_paris
UNION ALL
SELECT
    'raw.consommation_evry (exact rows)',
    COUNT(*)::numeric,
    (COUNT(*) - COUNT(DISTINCT (btrim("ID_Adr"), btrim("N"), lower(btrim("Nom_Rue")), btrim("Code_Postal"), btrim("NB_KW_Jour"))))::numeric
FROM raw.consommation_evry
UNION ALL
SELECT
    'raw.population_paris (exact rows)',
    COUNT(*)::numeric,
    (COUNT(*) - COUNT(DISTINCT (btrim("ID_Personne"), lower(btrim("Nom")), lower(btrim("Prénom")), lower(btrim("Adresse")), lower(btrim("CSP")))))::numeric
FROM raw.population_paris
UNION ALL
SELECT
    'raw.population_evry (exact rows)',
    COUNT(*)::numeric,
    (COUNT(*) - COUNT(DISTINCT (btrim("ID_Personne"), lower(btrim("Nom")), lower(btrim("Prénom")), lower(btrim("Adresse")), lower(btrim("CSP")))))::numeric
FROM raw.population_evry
UNION ALL
SELECT
    'raw.iris (case variants in ID_IRIS)',
    COUNT(DISTINCT "ID_IRIS")::numeric,
    (COUNT(DISTINCT "ID_IRIS") - COUNT(DISTINCT lower(btrim("ID_IRIS"))))::numeric
FROM raw.iris;

-- Exact name matches across the two city populations are review candidates,
-- not confirmed duplicates. Never merge these records without verification.
CREATE OR REPLACE VIEW quality.v_cross_source_person_candidates AS
WITH people AS (
    SELECT
        'Paris'::text AS source_city,
        NULLIF(btrim("ID_Personne"), '') AS person_id,
        NULLIF(btrim("Nom"), '') AS last_name,
        NULLIF(btrim("Prénom"), '') AS first_name,
        NULLIF(btrim("Adresse"), '') AS address
    FROM raw.population_paris
    UNION ALL
    SELECT
        'Evry'::text,
        NULLIF(btrim("ID_Personne"), ''),
        NULLIF(btrim("Nom"), ''),
        NULLIF(btrim("Prénom"), ''),
        NULLIF(btrim("Adresse"), '')
    FROM raw.population_evry
), normalized AS (
    SELECT *, stage.normalize_text(last_name) AS normalized_last_name,
              stage.normalize_text(first_name) AS normalized_first_name
    FROM people
)
SELECT
    p.source_city AS source_city_1,
    p.person_id AS person_id_1,
    p.last_name AS last_name_1,
    p.first_name AS first_name_1,
    p.address AS address_1,
    q.source_city AS source_city_2,
    q.person_id AS person_id_2,
    q.last_name AS last_name_2,
    q.first_name AS first_name_2,
    q.address AS address_2,
    r.match_status,
    r.survivor_source,
    r.decision_note
FROM normalized AS p
JOIN normalized AS q
  ON p.source_city = 'Paris'
 AND q.source_city = 'Evry'
 AND p.normalized_last_name IS NOT NULL
 AND p.normalized_first_name IS NOT NULL
 AND p.normalized_last_name = q.normalized_last_name
 AND p.normalized_first_name = q.normalized_first_name
 AND p.person_id IS DISTINCT FROM q.person_id
LEFT JOIN quality.v_person_match_review AS r
  ON r.person_id_a = p.person_id
 AND r.person_id_b = q.person_id;
