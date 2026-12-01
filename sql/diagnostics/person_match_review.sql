CREATE SCHEMA IF NOT EXISTS quality;

CREATE OR REPLACE VIEW quality.v_person_match_review AS
WITH reviewed(last_name, first_name, match_status, survivor_source, decision_note) AS (
    VALUES
      ('martin', 'claire', 'confirmed_match', 's1', 'Même identité; la ligne Paris est conservée.'),
      ('dupont', 'julien', 'possible_match', NULL, 'Adresses renseignées différentes.'),
      ('lefevre', 'amelie', 'possible_match', NULL, 'Adresses renseignées différentes.'),
      ('moreau', 'thomas', 'possible_match', NULL, 'Adresses renseignées différentes.'),
      ('bernard', 'sophie', 'possible_match', NULL, 'Adresses renseignées différentes.'),
      ('dubois', 'karim', 'possible_match', NULL, 'Adresses renseignées différentes.')
), paris AS (
    SELECT p.*, stage.normalize_text(p."Nom") AS normalized_last_name,
              stage.normalize_text(p."Prénom") AS normalized_first_name
    FROM raw.population_paris p
), evry AS (
    SELECT p.*, stage.normalize_text(p."Nom") AS normalized_last_name,
              stage.normalize_text(p."Prénom") AS normalized_first_name
    FROM raw.population_evry p
)
SELECT 's1'::text AS source_a, NULLIF(btrim(a."ID_Personne"), '') AS person_id_a,
       a."Nom" AS last_name_a, a."Prénom" AS first_name_a, NULLIF(btrim(a."Adresse"), '') AS address_a,
       's2'::text AS source_b, NULLIF(btrim(b."ID_Personne"), '') AS person_id_b,
       b."Nom" AS last_name_b, b."Prénom" AS first_name_b, NULLIF(btrim(b."Adresse"), '') AS address_b,
       r.match_status, r.survivor_source, r.decision_note
FROM reviewed r
JOIN paris a
  ON a.normalized_last_name = r.last_name
 AND a.normalized_first_name = r.first_name
JOIN evry b
  ON b.normalized_last_name = r.last_name
 AND b.normalized_first_name = r.first_name;

CREATE OR REPLACE VIEW quality.v_person_match_review_counts AS
SELECT match_status, COUNT(*)::numeric AS pair_count
FROM quality.v_person_match_review GROUP BY match_status;
