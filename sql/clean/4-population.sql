TRUNCATE TABLE
    clean.population_paris,
    clean.population_evry
CASCADE;

INSERT INTO clean.population_paris (
    id_personne,
    nom,
    prenom,
    adresse,
    csp,
    id_csp
)
SELECT DISTINCT ON (id_personne)
    id_personne,
    NULLIF(TRIM(nom), ''),
    NULLIF(TRIM(prenom), ''),
    NULLIF(TRIM(adresse), ''),
    NULLIF(TRIM(csp), ''),
    id_csp
FROM stage.population_paris
WHERE id_personne IS NOT NULL
ORDER BY id_personne;

INSERT INTO clean.population_evry (
    id_personne,
    nom,
    prenom,
    adresse,
    id_csp
)
SELECT DISTINCT ON (id_personne)
    id_personne,
    NULLIF(TRIM(nom), ''),
    NULLIF(TRIM(prenom), ''),
    NULLIF(TRIM(adresse), ''),
    id_csp
FROM stage.population_evry
WHERE id_personne IS NOT NULL
ORDER BY id_personne;

-- Match population to consumption using bis/ter street-number normalization
INSERT INTO clean.population_consommation_candidates_paris (id_personne, id_adr)
SELECT DISTINCT p.id_personne, c.id_adr
FROM clean.population_paris AS p
JOIN clean.consommation_paris AS c
    ON p.adresse IS NOT NULL
   AND c.numero IS NOT NULL
   AND REGEXP_REPLACE(stage.normalize_text(p.adresse), '\m([0-9]+)(bis|ter)\M', '\1', 'g')
       ~ ('(^| )' || c.numero::text || '( |$)')
   AND stage.normalize_text(p.adresse) LIKE '%' || c.nom_rue || '%';

INSERT INTO clean.population_consommation_candidates_evry (id_personne, id_adr)
SELECT DISTINCT p.id_personne, c.id_adr
FROM clean.population_evry AS p
JOIN clean.consommation_evry AS c
    ON p.adresse IS NOT NULL
   AND c.numero IS NOT NULL
   AND REGEXP_REPLACE(stage.normalize_text(p.adresse), '\m([0-9]+)(bis|ter)\M', '\1', 'g')
       ~ ('(^| )' || c.numero::text || '( |$)')
   AND stage.normalize_text(p.adresse) LIKE '%' || c.nom_rue || '%';

UPDATE clean.population_paris AS p
SET id_adr = m.id_adr
FROM (
    SELECT id_personne, MIN(id_adr) AS id_adr
    FROM clean.population_consommation_candidates_paris
    GROUP BY id_personne
    HAVING COUNT(DISTINCT id_adr) = 1
) AS m
WHERE p.id_personne = m.id_personne;

UPDATE clean.population_evry AS p
SET id_adr = m.id_adr
FROM (
    SELECT id_personne, MIN(id_adr) AS id_adr
    FROM clean.population_consommation_candidates_evry
    GROUP BY id_personne
    HAVING COUNT(DISTINCT id_adr) = 1
) AS m
WHERE p.id_personne = m.id_personne;
