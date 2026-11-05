-- =========================================================
-- FACTEUR 5 : COHERENCE
-- =========================================================

-- =========================================================
-- 5.1 - TAUX DE RESPECT DES REGLES D'INTEGRITE
-- =========================================================


-- ---------------------------------------------------------
-- Cohérence des salaires CSP
-- Règle :
-- salaire_min <= salaire_moyen <= salaire_max
-- ---------------------------------------------------------

CREATE OR REPLACE VIEW stage.v_coherence_salaires_csp AS
SELECT
    COUNT(*) AS nb_lignes_testees,

    COUNT(*) FILTER (
        WHERE salaire_min IS NOT NULL
          AND salaire_moyen IS NOT NULL
          AND salaire_max IS NOT NULL
          AND salaire_min <= salaire_moyen
          AND salaire_moyen <= salaire_max
    ) AS nb_lignes_coherentes,

    ROUND(
        100.0 *
        COUNT(*) FILTER (
            WHERE salaire_min IS NOT NULL
              AND salaire_moyen IS NOT NULL
              AND salaire_max IS NOT NULL
              AND salaire_min <= salaire_moyen
              AND salaire_moyen <= salaire_max
        )
        / NULLIF(COUNT(*), 0),
        2
    ) AS taux_coherence

FROM stage.csp;


-- ---------------------------------------------------------
-- Cohérence des codes postaux Paris
-- Règle :
-- le code postal doit commencer par 75
-- ---------------------------------------------------------

CREATE OR REPLACE VIEW stage.v_coherence_code_postal_paris AS
SELECT
    COUNT(*) AS nb_lignes_testees,

    COUNT(*) FILTER (
        WHERE code_postal IS NOT NULL
          AND code_postal::text LIKE '75%'
    ) AS nb_lignes_coherentes,

    ROUND(
        100.0 *
        COUNT(*) FILTER (
            WHERE code_postal IS NOT NULL
              AND code_postal::text LIKE '75%'
        )
        / NULLIF(COUNT(*), 0),
        2
    ) AS taux_coherence

FROM stage.consommation_paris;


-- ---------------------------------------------------------
-- Cohérence des codes postaux Evry
-- Règle :
-- le code postal doit commencer par 91
-- ---------------------------------------------------------

CREATE OR REPLACE VIEW stage.v_coherence_code_postal_evry AS
SELECT
    COUNT(*) AS nb_lignes_testees,

    COUNT(*) FILTER (
        WHERE code_postal IS NOT NULL
          AND code_postal::text LIKE '91%'
    ) AS nb_lignes_coherentes,

    ROUND(
        100.0 *
        COUNT(*) FILTER (
            WHERE code_postal IS NOT NULL
              AND code_postal::text LIKE '91%'
        )
        / NULLIF(COUNT(*), 0),
        2
    ) AS taux_coherence

FROM stage.consommation_evry;


-- ---------------------------------------------------------
-- Cohérence de la consommation Paris
-- Règle :
-- NB_KW_Jour > 0
-- ---------------------------------------------------------

CREATE OR REPLACE VIEW stage.v_coherence_consommation_paris AS
SELECT
    COUNT(*) AS nb_lignes_testees,

    COUNT(*) FILTER (
        WHERE nb_kw_jour IS NOT NULL
          AND nb_kw_jour > 0
    ) AS nb_lignes_coherentes,

    ROUND(
        100.0 *
        COUNT(*) FILTER (
            WHERE nb_kw_jour IS NOT NULL
              AND nb_kw_jour > 0
        )
        / NULLIF(COUNT(*), 0),
        2
    ) AS taux_coherence

FROM stage.consommation_paris;


-- ---------------------------------------------------------
-- Cohérence de la consommation Evry
-- Règle :
-- NB_KW_Jour > 0
-- ---------------------------------------------------------

CREATE OR REPLACE VIEW stage.v_coherence_consommation_evry AS
SELECT
    COUNT(*) AS nb_lignes_testees,

    COUNT(*) FILTER (
        WHERE nb_kw_jour IS NOT NULL
          AND nb_kw_jour > 0
    ) AS nb_lignes_coherentes,

    ROUND(
        100.0 *
        COUNT(*) FILTER (
            WHERE nb_kw_jour IS NOT NULL
              AND nb_kw_jour > 0
        )
        / NULLIF(COUNT(*), 0),
        2
    ) AS taux_coherence

FROM stage.consommation_evry;



-- =========================================================
-- 5.2 - COUVERTURE DES JOINTURES
-- =========================================================


-- ---------------------------------------------------------
-- J1 : Population -> Consommation Paris
-- ---------------------------------------------------------

CREATE OR REPLACE VIEW stage.v_coherence_cov_population_paris AS
SELECT
    COUNT(*) AS nb_personnes,

    COUNT(*) FILTER (
        WHERE id_adr IS NOT NULL
    ) AS nb_personnes_avec_adresse,

    ROUND(
        100.0 *
        COUNT(*) FILTER (
            WHERE id_adr IS NOT NULL
        )
        / NULLIF(COUNT(*), 0),
        2
    ) AS couverture_jointure

FROM stage.population_paris;


-- ---------------------------------------------------------
-- J1 : Population -> Consommation Evry
-- ---------------------------------------------------------

CREATE OR REPLACE VIEW stage.v_coherence_cov_population_evry AS
SELECT
    COUNT(*) AS nb_personnes,

    COUNT(*) FILTER (
        WHERE id_adr IS NOT NULL
    ) AS nb_personnes_avec_adresse,

    ROUND(
        100.0 *
        COUNT(*) FILTER (
            WHERE id_adr IS NOT NULL
        )
        / NULLIF(COUNT(*), 0),
        2
    ) AS couverture_jointure

FROM stage.population_evry;


-- ---------------------------------------------------------
-- J2 : Consommation -> IRIS Paris
-- ---------------------------------------------------------

CREATE OR REPLACE VIEW stage.v_coherence_cov_iris_paris AS
SELECT
    COUNT(*) AS nb_adresses,

    COUNT(*) FILTER (
        WHERE EXISTS (
            SELECT 1
            FROM stage.consommation_iris_paris ci
            WHERE ci.id_adr = c.id_adr
        )
    ) AS nb_adresses_avec_iris,

    ROUND(
        100.0 *
        COUNT(*) FILTER (
            WHERE EXISTS (
                SELECT 1
                FROM stage.consommation_iris_paris ci
                WHERE ci.id_adr = c.id_adr
            )
        )
        / NULLIF(COUNT(*), 0),
        2
    ) AS couverture_jointure

FROM stage.consommation_paris c;


-- ---------------------------------------------------------
-- J2 : Consommation -> IRIS Evry
-- ---------------------------------------------------------

CREATE OR REPLACE VIEW stage.v_coherence_cov_iris_evry AS
SELECT
    COUNT(*) AS nb_adresses,

    COUNT(*) FILTER (
        WHERE EXISTS (
            SELECT 1
            FROM stage.consommation_iris_evry ci
            WHERE ci.id_adr = c.id_adr
        )
    ) AS nb_adresses_avec_iris,

    ROUND(
        100.0 *
        COUNT(*) FILTER (
            WHERE EXISTS (
                SELECT 1
                FROM stage.consommation_iris_evry ci
                WHERE ci.id_adr = c.id_adr
            )
        )
        / NULLIF(COUNT(*), 0),
        2
    ) AS couverture_jointure

FROM stage.consommation_evry c;


-- ---------------------------------------------------------
-- J3 : Population -> CSP Paris
-- ---------------------------------------------------------

CREATE OR REPLACE VIEW stage.v_coherence_cov_csp_paris AS
SELECT
    COUNT(*) FILTER (
        WHERE csp IS NOT NULL
    ) AS nb_personnes_avec_csp,

    COUNT(*) FILTER (
        WHERE csp IS NOT NULL
          AND id_csp IS NOT NULL
    ) AS nb_personnes_avec_csp_valide,

    ROUND(
        100.0 *
        COUNT(*) FILTER (
            WHERE csp IS NOT NULL
              AND id_csp IS NOT NULL
        )
        /
        NULLIF(
            COUNT(*) FILTER (
                WHERE csp IS NOT NULL
            ),
            0
        ),
        2
    ) AS couverture_jointure

FROM stage.population_paris;


-- ---------------------------------------------------------
-- J3 : Population -> CSP Evry
-- ---------------------------------------------------------

CREATE OR REPLACE VIEW stage.v_coherence_cov_csp_evry AS
SELECT
    COUNT(*) FILTER (
        WHERE NULLIF(TRIM(r."CSP"), '') IS NOT NULL
    ) AS nb_personnes_avec_csp,

    COUNT(*) FILTER (
        WHERE NULLIF(TRIM(r."CSP"), '') IS NOT NULL
          AND s.id_csp IS NOT NULL
    ) AS nb_personnes_avec_csp_valide,

    ROUND(
        100.0 *
        COUNT(*) FILTER (
            WHERE NULLIF(TRIM(r."CSP"), '') IS NOT NULL
              AND s.id_csp IS NOT NULL
        )
        /
        NULLIF(
            COUNT(*) FILTER (
                WHERE NULLIF(TRIM(r."CSP"), '') IS NOT NULL
            ),
            0
        ),
        2
    ) AS couverture_jointure
FROM raw.population_evry r
LEFT JOIN stage.population_evry s
    ON s.id_personne = NULLIF(TRIM(r."ID_Personne"), '');
