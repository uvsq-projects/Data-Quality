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
    id_csp,
    id_adr
)
SELECT DISTINCT ON (id_personne)
    id_personne,
    NULLIF(TRIM(nom), ''),
    NULLIF(TRIM(prenom), ''),
    NULLIF(TRIM(adresse), ''),
    NULLIF(TRIM(csp), ''),
    CASE
        WHEN id_csp IS NULL
            OR NOT EXISTS (
                SELECT 1
                FROM clean.csp
                WHERE clean.csp.id_csp = stage.population_paris.id_csp
            )
            THEN 0
        ELSE id_csp
    END,
    id_adr
FROM stage.population_paris
WHERE id_personne IS NOT NULL
ORDER BY id_personne;

INSERT INTO clean.population_evry (
    id_personne,
    nom,
    prenom,
    adresse,
    id_csp,
    id_adr
)
SELECT DISTINCT ON (id_personne)
    id_personne,
    NULLIF(TRIM(nom), ''),
    NULLIF(TRIM(prenom), ''),
    NULLIF(TRIM(adresse), ''),
    CASE
        WHEN id_csp IS NULL
            OR NOT EXISTS (
                SELECT 1
                FROM clean.csp
                WHERE clean.csp.id_csp = stage.population_evry.id_csp
            )
            THEN 0
        ELSE id_csp
    END,
    id_adr
FROM stage.population_evry
WHERE id_personne IS NOT NULL
ORDER BY id_personne;
