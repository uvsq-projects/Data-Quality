TRUNCATE TABLE
    clean.consommation_paris,
    clean.consommation_evry
CASCADE;

-- Paris source values are treated as Wh/day and converted to kWh/day.
WITH source_values AS (
    SELECT percentile_cont(0.5) WITHIN GROUP (ORDER BY nb_kw_jour)
        AS median_value
    FROM stage.consommation_paris
    WHERE nb_kw_jour > 0
)
INSERT INTO clean.consommation_paris (
    id_adr,
    numero,
    nom_rue,
    code_postal,
    nb_kw_jour
)
SELECT
    id_adr,
    numero,
    stage.normalize_text(nom_rue),
    CASE
        WHEN code_postal BETWEEN 75000 AND 75999 THEN code_postal
        WHEN code_postal::text LIKE '7500%' THEN
            LEFT(code_postal::text, 5)::integer
    END,
    COALESCE(
        CASE WHEN nb_kw_jour > 0 THEN nb_kw_jour / 1000 END,
        source_values.median_value / 1000
    )
FROM stage.consommation_paris
CROSS JOIN source_values
WHERE id_adr IS NOT NULL;

WITH source_values AS (
    SELECT percentile_cont(0.5) WITHIN GROUP (ORDER BY nb_kw_jour)
        AS median_value
    FROM stage.consommation_evry
    WHERE nb_kw_jour > 0
)
INSERT INTO clean.consommation_evry (
    id_adr,
    numero,
    nom_rue,
    code_postal,
    nb_kw_jour
)
SELECT
    id_adr,
    numero,
    stage.normalize_text(nom_rue),
    CASE
        WHEN code_postal BETWEEN 91000 AND 91999 THEN code_postal
        WHEN code_postal::text LIKE '91%' THEN
            LEFT(code_postal::text, 5)::integer
        WHEN code_postal IS NULL THEN 91000
    END,
    COALESCE(
        CASE WHEN nb_kw_jour > 0 THEN nb_kw_jour END,
        source_values.median_value
    )
FROM stage.consommation_evry
CROSS JOIN source_values
WHERE id_adr IS NOT NULL;
