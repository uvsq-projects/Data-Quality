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


-- CSP

INSERT INTO stage.csp (
    id_csp,
    description,
    salaire_moyen,
    salaire_min,
    salaire_max
)
SELECT
    CASE
        WHEN TRIM("ID_CSP") ~ '^[0-9]+$'
        THEN TRIM("ID_CSP")::integer
    END,

    NULLIF(TRIM("Desc"), ''),

    CASE
        WHEN REPLACE(TRIM("Salair_Moyen"), ' ', '')
             ~ '^[0-9]+([.,][0-9]+)?$'
        THEN REPLACE(
            REPLACE(TRIM("Salair_Moyen"), ' ', ''),
            ',',
            '.'
        )::numeric
    END,

    CASE
        WHEN REPLACE(TRIM("Salaire_Min"), ' ', '')
             ~ '^[0-9]+([.,][0-9]+)?$'
        THEN REPLACE(
            REPLACE(TRIM("Salaire_Min"), ' ', ''),
            ',',
            '.'
        )::numeric
    END,

    CASE
        WHEN REPLACE(TRIM("Salaire_Max"), ' ', '')
             ~ '^[0-9]+([.,][0-9]+)?$'
        THEN REPLACE(
            REPLACE(TRIM("Salaire_Max"), ' ', ''),
            ',',
            '.'
        )::numeric
    END
FROM raw.csp;


-- IRIS

INSERT INTO stage.iris (
    id_ville,
    id_rue,
    id_iris
)
SELECT
    stage.normalize_text("ID_Ville"),
    stage.normalize_text("ID_Rue"),
    NULLIF(TRIM("ID_IRIS"), '')
FROM raw.iris;


-- CONSOMMATION PARIS

INSERT INTO stage.consommation_paris (
    id_adr,
    numero,
    nom_rue,
    code_postal,
    nb_kw_jour
)
SELECT
    NULLIF(TRIM("ID_Adr"), ''),

    CASE
        WHEN TRIM("N") ~ '^[0-9]+$'
        THEN TRIM("N")::integer
    END,

    NULLIF(TRIM("Nom_Rue"), ''),

    CASE
        WHEN TRIM("Code_Postal") ~ '^[0-9]+$'
        THEN TRIM("Code_Postal")::integer
    END,

    CASE
        WHEN REPLACE(TRIM("NB_KW_Jour"), ',', '.')
             ~ '^-?[0-9]+([.][0-9]+)?$'
        THEN REPLACE(TRIM("NB_KW_Jour"), ',', '.')::numeric
    END
FROM raw.consommation_paris;


-- CONSOMMATION EVRY

INSERT INTO stage.consommation_evry (
    id_adr,
    numero,
    nom_rue,
    code_postal,
    nb_kw_jour
)
SELECT
    NULLIF(TRIM("ID_Adr"), ''),

    CASE
        WHEN TRIM("N") ~ '^[0-9]+$'
        THEN TRIM("N")::integer
    END,

    NULLIF(TRIM("Nom_Rue"), ''),

    CASE
        WHEN TRIM("Code_Postal") ~ '^[0-9]+$'
        THEN TRIM("Code_Postal")::integer
    END,

    CASE
        WHEN REPLACE(TRIM("NB_KW_Jour"), ',', '.')
             ~ '^-?[0-9]+([.][0-9]+)?$'
        THEN REPLACE(TRIM("NB_KW_Jour"), ',', '.')::numeric
    END
FROM raw.consommation_evry;


-- CONSOMMATION PARIS -> IRIS PARIS

INSERT INTO stage.consommation_iris_paris (
    id_adr,
    id_ville,
    id_rue,
    id_iris
)
SELECT
    c.id_adr,
    i.id_ville,
    i.id_rue,
    i.id_iris
FROM stage.consommation_paris AS c
JOIN stage.iris AS i
    ON i.id_ville = 'paris'
   AND stage.normalize_text(c.nom_rue) = i.id_rue;


-- CONSOMMATION EVRY -> IRIS EVRY

INSERT INTO stage.consommation_iris_evry (
    id_adr,
    id_ville,
    id_rue,
    id_iris
)
SELECT
    c.id_adr,
    i.id_ville,
    i.id_rue,
    i.id_iris
FROM stage.consommation_evry AS c
JOIN stage.iris AS i
    ON i.id_ville = 'evry courcouronnes'
   AND stage.normalize_text(c.nom_rue) = i.id_rue;


-- POPULATION PARIS -> CSP ET CONSOMMATION

INSERT INTO stage.population_paris (
    id_personne,
    nom,
    prenom,
    adresse,
    csp,
    id_csp,
    id_adr
)
SELECT
    p.id_personne,
    p.nom,
    p.prenom,
    p.adresse,
    p.csp,

    CASE
        WHEN stage.normalize_text(p.csp) LIKE '%agriculteur%'
            THEN 1
        WHEN stage.normalize_text(p.csp) LIKE '%commercant%'
          OR stage.normalize_text(p.csp) LIKE '%artisan%'
            THEN 2
        WHEN stage.normalize_text(p.csp) LIKE '%cadre%'
            THEN 3
        WHEN stage.normalize_text(p.csp) LIKE '%intermediaire%'
            THEN 4
        WHEN stage.normalize_text(p.csp) LIKE '%employe%'
            THEN 5
        WHEN stage.normalize_text(p.csp) LIKE '%ouvrier%'
            THEN 6
        ELSE NULL
    END AS id_csp,

    (
        SELECT c.id_adr
        FROM stage.consommation_paris AS c
        WHERE p.adresse IS NOT NULL
          AND c.numero IS NOT NULL
          AND stage.normalize_text(p.adresse)
              ~ ('(^| )' || c.numero::text || '( |$)')
          AND stage.normalize_text(p.adresse)
              LIKE '%' || stage.normalize_text(c.nom_rue) || '%'
        ORDER BY c.id_adr
        LIMIT 1
    ) AS id_adr

FROM (
    SELECT
        NULLIF(TRIM("ID_Personne"), '') AS id_personne,
        NULLIF(TRIM("Nom"), '') AS nom,
        NULLIF(TRIM("Prénom"), '') AS prenom,
        NULLIF(TRIM("Adresse"), '') AS adresse,
        NULLIF(TRIM("CSP"), '') AS csp
    FROM raw.population_paris
) AS p;


-- POPULATION EVRY -> CSP ET CONSOMMATION

INSERT INTO stage.population_evry (
    id_personne,
    nom,
    prenom,
    adresse,
    id_csp,
    id_adr
)
SELECT
    p.id_personne,
    p.nom,
    p.prenom,
    p.adresse,

    CASE
        WHEN p.csp ~ '^[0-9]+$'
        THEN p.csp::integer
    END AS id_csp,

    (
        SELECT c.id_adr
        FROM stage.consommation_evry AS c
        WHERE p.adresse IS NOT NULL
          AND c.numero IS NOT NULL
          AND stage.normalize_text(p.adresse)
              ~ ('(^| )' || c.numero::text || '( |$)')
          AND stage.normalize_text(p.adresse)
              LIKE '%' || stage.normalize_text(c.nom_rue) || '%'
        ORDER BY c.id_adr
        LIMIT 1
    ) AS id_adr

FROM (
    SELECT
        NULLIF(TRIM("ID_Personne"), '') AS id_personne,
        NULLIF(TRIM("Nom"), '') AS nom,
        NULLIF(TRIM("Prénom"), '') AS prenom,
        NULLIF(TRIM("Adresse"), '') AS adresse,
        NULLIF(TRIM("CSP"), '') AS csp
    FROM raw.population_evry
) AS p;