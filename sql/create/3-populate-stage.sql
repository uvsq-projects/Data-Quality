CREATE EXTENSION IF NOT EXISTS unaccent;

TRUNCATE TABLE
    stage.population_paris,
    stage.population_evry,
    stage.consommation_iris_paris,
    stage.consommation_iris_evry,
    stage.consommation_paris,
    stage.consommation_evry,
    stage.iris,
    stage.csp
RESTART IDENTITY CASCADE;

CREATE OR REPLACE FUNCTION stage.normalize_text(value text)
RETURNS text
LANGUAGE sql
IMMUTABLE
AS $$
    SELECT NULLIF(
        TRIM(
            REGEXP_REPLACE(
                REGEXP_REPLACE(
                    LOWER(UNACCENT(COALESCE(value, ''))),
                    '\m(rue|boulevard|allee|square|place|avenue|av)\M',
                    ' ',
                    'g'
                ),
                '[^a-z0-9]+',
                ' ',
                'g'
            )
        ),
        ''
    );
$$;

CREATE OR REPLACE FUNCTION stage.parse_int(value text)
RETURNS integer
LANGUAGE sql
IMMUTABLE
AS $$
    SELECT CASE
        WHEN TRIM(value) ~ '^[0-9]+$' THEN TRIM(value)::integer
    END;
$$;

CREATE OR REPLACE FUNCTION stage.parse_num(value text)
RETURNS numeric
LANGUAGE sql
IMMUTABLE
AS $$
    SELECT CASE
        WHEN REPLACE(REPLACE(TRIM(value), ' ', ''), ',', '.') ~ '^-?[0-9]+([.][0-9]+)?$'
        THEN REPLACE(REPLACE(TRIM(value), ' ', ''), ',', '.')::numeric
    END;
$$;

-- CSP
INSERT INTO stage.csp (id_csp, description, salaire_moyen, salaire_min, salaire_max)
SELECT
    stage.parse_int("ID_CSP"),
    NULLIF(TRIM("Desc"), ''),
    stage.parse_num("Salair_Moyen"),
    stage.parse_num("Salaire_Min"),
    stage.parse_num("Salaire_Max")
FROM raw.csp;

-- IRIS
INSERT INTO stage.iris (id_ville, id_rue, id_iris)
SELECT
    stage.normalize_text("ID_Ville"),
    stage.normalize_text("ID_Rue"),
    NULLIF(TRIM("ID_IRIS"), '')
FROM raw.iris;

-- CONSOMMATION PARIS & EVRY
INSERT INTO stage.consommation_paris (id_adr, numero, nom_rue, code_postal, nb_kw_jour)
SELECT
    NULLIF(TRIM("ID_Adr"), ''),
    stage.parse_int("N"),
    NULLIF(TRIM("Nom_Rue"), ''),
    stage.parse_int("Code_Postal"),
    stage.parse_num("NB_KW_Jour")
FROM raw.consommation_paris;

INSERT INTO stage.consommation_evry (id_adr, numero, nom_rue, code_postal, nb_kw_jour)
SELECT
    NULLIF(TRIM("ID_Adr"), ''),
    stage.parse_int("N"),
    NULLIF(TRIM("Nom_Rue"), ''),
    stage.parse_int("Code_Postal"),
    stage.parse_num("NB_KW_Jour")
FROM raw.consommation_evry;

-- CONSOMMATION -> IRIS CANDIDATES
INSERT INTO stage.consommation_iris_paris (id_adr, id_ville, id_rue, id_iris)
SELECT c.id_adr, i.id_ville, i.id_rue, i.id_iris
FROM stage.consommation_paris AS c
JOIN stage.iris AS i
    ON i.id_ville = 'paris'
   AND stage.normalize_text(c.nom_rue) = i.id_rue;

INSERT INTO stage.consommation_iris_evry (id_adr, id_ville, id_rue, id_iris)
SELECT c.id_adr, i.id_ville, i.id_rue, i.id_iris
FROM stage.consommation_evry AS c
JOIN stage.iris AS i
    ON i.id_ville = 'evry courcouronnes'
   AND stage.normalize_text(c.nom_rue) = i.id_rue;

-- POPULATION PARIS & EVRY
INSERT INTO stage.population_paris (id_personne, nom, prenom, adresse, csp, id_csp)
SELECT
    NULLIF(TRIM("ID_Personne"), ''),
    NULLIF(TRIM("Nom"), ''),
    NULLIF(TRIM("Prénom"), ''),
    NULLIF(TRIM("Adresse"), ''),
    NULLIF(TRIM("CSP"), ''),
    CASE
        WHEN stage.normalize_text("CSP") LIKE '%agriculteur%' THEN 1
        WHEN stage.normalize_text("CSP") LIKE '%commercant%'
          OR stage.normalize_text("CSP") LIKE '%artisan%' THEN 2
        WHEN stage.normalize_text("CSP") LIKE '%cadre%' THEN 3
        WHEN stage.normalize_text("CSP") LIKE '%intermediaire%' THEN 4
        WHEN stage.normalize_text("CSP") LIKE '%employe%' THEN 5
        WHEN stage.normalize_text("CSP") LIKE '%ouvrier%' THEN 6
    END
FROM raw.population_paris;

INSERT INTO stage.population_evry (id_personne, nom, prenom, adresse, id_csp)
SELECT
    NULLIF(TRIM("ID_Personne"), ''),
    NULLIF(TRIM("Nom"), ''),
    NULLIF(TRIM("Prénom"), ''),
    NULLIF(TRIM("Adresse"), ''),
    stage.parse_int("CSP")
FROM raw.population_evry;

-- POPULATION -> CONSOMMATION CANDIDATES & UNIQUE ADDRESS ASSIGNMENT
INSERT INTO stage.population_consommation_candidates_paris (id_personne, id_adr)
SELECT DISTINCT p.id_personne, c.id_adr
FROM stage.population_paris AS p
JOIN stage.consommation_paris AS c
    ON p.adresse IS NOT NULL
   AND c.numero IS NOT NULL
   AND stage.normalize_text(p.adresse) ~ ('(^| )' || c.numero::text || '( |$)')
   AND stage.normalize_text(p.adresse) LIKE '%' || stage.normalize_text(c.nom_rue) || '%';

INSERT INTO stage.population_consommation_candidates_evry (id_personne, id_adr)
SELECT DISTINCT p.id_personne, c.id_adr
FROM stage.population_evry AS p
JOIN stage.consommation_evry AS c
    ON p.adresse IS NOT NULL
   AND c.numero IS NOT NULL
   AND stage.normalize_text(p.adresse) ~ ('(^| )' || c.numero::text || '( |$)')
   AND stage.normalize_text(p.adresse) LIKE '%' || stage.normalize_text(c.nom_rue) || '%';

UPDATE stage.population_paris AS p
SET id_adr = m.id_adr
FROM (
    SELECT id_personne, MIN(id_adr) AS id_adr
    FROM stage.population_consommation_candidates_paris
    GROUP BY id_personne
    HAVING COUNT(DISTINCT id_adr) = 1
) AS m
WHERE p.id_personne = m.id_personne;

UPDATE stage.population_evry AS p
SET id_adr = m.id_adr
FROM (
    SELECT id_personne, MIN(id_adr) AS id_adr
    FROM stage.population_consommation_candidates_evry
    GROUP BY id_personne
    HAVING COUNT(DISTINCT id_adr) = 1
) AS m
WHERE p.id_personne = m.id_personne;
