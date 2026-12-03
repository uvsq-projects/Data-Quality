-- =========================================================
-- MAPPINGS - PROJET QUALITE DES DONNEES
-- =========================================================

-- =========================================================
-- 1. MAPPING CONSOMMATION -> IRIS PARIS
-- =========================================================

DROP VIEW IF EXISTS Mapping_IRIS_Paris;

CREATE VIEW Mapping_IRIS_Paris AS
SELECT
    c.ID_Adr,
    c.N,
    c.Nom_Rue,
    c.Code_Postal,
    c.NB_KW_Jour,
    i.ID_IRIS
FROM Consommation_Paris c
LEFT JOIN IRIS i
    ON UPPER(TRIM(c.Nom_Rue)) = UPPER(TRIM(i.ID_Rue))
   AND UPPER(TRIM(i.ID_Ville)) = 'PARIS';


-- =========================================================
-- 2. MAPPING CONSOMMATION -> IRIS EVRY
-- Normalisation des noms de rues
-- =========================================================

DROP VIEW IF EXISTS Mapping_IRIS_Evry;

CREATE VIEW Mapping_IRIS_Evry AS
SELECT
    c.ID_Adr,
    c.N,
    c.Nom_Rue,
    c.Code_Postal,
    c.NB_KW_Jour,
    i.ID_IRIS
FROM Consommation_Evry c
LEFT JOIN IRIS i
    ON UPPER(
        TRIM(
            REPLACE(
                REPLACE(
                    REPLACE(
                        REPLACE(
                            REPLACE(
                                UPPER(c.Nom_Rue),
                                'BOULEVARD ', ''
                            ),
                            'PLACE ', ''
                        ),
                        'SQUARE ', ''
                    ),
                    'ALLEE ', ''
                ),
                'RUE ', ''
            )
        )
    )
    =
    UPPER(TRIM(i.ID_Rue))
   AND UPPER(TRIM(i.ID_Ville)) = 'EVRY-COURCOURONNES';


-- =========================================================
-- 3. MAPPING POPULATION -> CSP PARIS
-- Conversion des CSP textuelles vers ID_CSP
-- =========================================================

DROP VIEW IF EXISTS Mapping_CSP_Paris;

CREATE VIEW Mapping_CSP_Paris AS
SELECT
    ID_Personne,
    Nom,
    Prénom,
    Adresse,
    CSP,

    CASE
        WHEN UPPER(
            REPLACE(
                REPLACE(CSP, 'é', 'e'),
                'É', 'E'
            )
        ) LIKE '%AGRICULTEUR%'
        THEN 1

        WHEN UPPER(
            REPLACE(
                REPLACE(CSP, 'é', 'e'),
                'É', 'E'
            )
        ) LIKE '%COMMERCANT%'
        OR UPPER(
            REPLACE(
                REPLACE(CSP, 'é', 'e'),
                'É', 'E'
            )
        ) LIKE '%ARTISAN%'
        OR UPPER(CSP) LIKE '%COMMERÇANT%'
        THEN 2

        WHEN UPPER(
            REPLACE(
                REPLACE(CSP, 'é', 'e'),
                'É', 'E'
            )
        ) LIKE '%CADRE%'
        THEN 3

        WHEN UPPER(
            REPLACE(
                REPLACE(CSP, 'é', 'e'),
                'É', 'E'
            )
        ) LIKE '%INTERMEDIAIRE%'
        THEN 4

        WHEN UPPER(
            REPLACE(
                REPLACE(CSP, 'é', 'e'),
                'É', 'E'
            )
        ) LIKE '%EMPLOYE%'
        THEN 5

        WHEN UPPER(
            REPLACE(
                REPLACE(CSP, 'é', 'e'),
                'É', 'E'
            )
        ) LIKE '%OUVRIER%'
        THEN 6

        ELSE NULL
    END AS ID_CSP

FROM Population_Paris;


-- =========================================================
-- 4. MAPPING POPULATION -> CSP EVRY
-- CSP déjà représentée par un identifiant numérique
-- =========================================================

DROP VIEW IF EXISTS Mapping_CSP_Evry;

CREATE VIEW Mapping_CSP_Evry AS
SELECT
    p.ID_Personne,
    p.Nom,
    p.Prénom,
    p.Adresse,
    p.CSP AS ID_CSP,
    c.Desc,
    c.Salair_Moyen
FROM Population_Evry p
LEFT JOIN CSP c
    ON CAST(p.CSP AS INTEGER) = c.ID_CSP;


-- =========================================================
-- 5. MAPPING POPULATION -> CONSOMMATION PARIS
-- Correspondance avec numéro + nom de rue
-- =========================================================

DROP VIEW IF EXISTS Mapping_Population_Consommation_Paris;

CREATE VIEW Mapping_Population_Consommation_Paris AS
SELECT
    p.ID_Personne,
    p.Nom,
    p.Prénom,
    p.Adresse,
    p.CSP,
    c.ID_Adr,
    c.N,
    c.Nom_Rue,
    c.NB_KW_Jour
FROM Population_Paris p
LEFT JOIN Consommation_Paris c
    ON UPPER(p.Adresse)
       LIKE '%' || c.N || ' %' || UPPER(c.Nom_Rue) || '%';


-- =========================================================
-- 6. MAPPING POPULATION -> CONSOMMATION EVRY
-- =========================================================

DROP VIEW IF EXISTS Mapping_Population_Consommation_Evry;

CREATE VIEW Mapping_Population_Consommation_Evry AS
SELECT
    p.ID_Personne,
    p.Nom,
    p.Prénom,
    p.Adresse,
    p.CSP,
    c.ID_Adr,
    c.N,
    c.Nom_Rue,
    c.NB_KW_Jour
FROM Population_Evry p
LEFT JOIN Consommation_Evry c
    ON p.Adresse IS NOT NULL
    AND UPPER(p.Adresse) LIKE '%' || c.N || ' %'
    AND UPPER(p.Adresse) LIKE '%' || UPPER(c.Nom_Rue) || '%';


-- =========================================================
-- 7. VUES INTERMEDIAIRES POUR LE CALCUL CSP
-- =========================================================

DROP VIEW IF EXISTS Vue_CSP_Paris;

CREATE VIEW Vue_CSP_Paris AS
SELECT
    pc.ID_Personne,
    cp.ID_CSP,
    pc.NB_KW_Jour
FROM Mapping_Population_Consommation_Paris pc
LEFT JOIN Mapping_CSP_Paris cp
    ON pc.ID_Personne = cp.ID_Personne;


DROP VIEW IF EXISTS Vue_CSP_Evry;

CREATE VIEW Vue_CSP_Evry AS
SELECT
    pc.ID_Personne,
    ce.ID_CSP,
    pc.NB_KW_Jour
FROM Mapping_Population_Consommation_Evry pc
LEFT JOIN Mapping_CSP_Evry ce
    ON pc.ID_Personne = ce.ID_Personne;


DROP VIEW IF EXISTS Vue_CSP_Toutes;

CREATE VIEW Vue_CSP_Toutes AS
SELECT
    ID_Personne,
    ID_CSP,
    NB_KW_Jour
FROM Vue_CSP_Paris

UNION ALL

SELECT
    ID_Personne,
    ID_CSP,
    NB_KW_Jour
FROM Vue_CSP_Evry;
