TRUNCATE TABLE clean.population_resolved;

-- Keep one canonical row for the reviewed Martin Claire duplicate.
-- Possible matches remain separate and retain both source addresses.
INSERT INTO clean.population_resolved (
    canonical_person_id,
    source_city,
    source_person_id,
    nom,
    prenom,
    adresse,
    csp,
    id_csp,
    id_adr,
    match_status,
    candidate_pair
)
SELECT
    's1:' || p.id_personne,
    'Paris',
    p.id_personne,
    p.nom,
    p.prenom,
    p.adresse,
    p.csp,
    p.id_csp,
    p.id_adr,
    COALESCE(r.match_status, 'unique'),
    CASE WHEN r.person_id_a IS NOT NULL
         THEN 's1:' || r.person_id_a || '|s2:' || r.person_id_b END
FROM clean.population_paris AS p
LEFT JOIN quality.v_person_match_review AS r
    ON r.source_a = 's1'
   AND r.person_id_a = p.id_personne
   AND r.source_b = 's2';

INSERT INTO clean.population_resolved (
    canonical_person_id,
    source_city,
    source_person_id,
    nom,
    prenom,
    adresse,
    id_csp,
    id_adr,
    match_status,
    candidate_pair
)
SELECT
    's2:' || p.id_personne,
    'Evry',
    p.id_personne,
    p.nom,
    p.prenom,
    p.adresse,
    p.id_csp,
    p.id_adr,
    COALESCE(r.match_status, 'unique'),
    CASE WHEN r.person_id_a IS NOT NULL
         THEN 's1:' || r.person_id_a || '|s2:' || r.person_id_b END
FROM clean.population_evry AS p
LEFT JOIN quality.v_person_match_review AS r
    ON r.source_a = 's1'
   AND r.source_b = 's2'
   AND r.person_id_b = p.id_personne
WHERE NOT (
    r.match_status = 'confirmed_match'
    AND r.survivor_source = 's1'
);
