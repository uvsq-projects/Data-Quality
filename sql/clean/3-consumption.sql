TRUNCATE TABLE
    clean.consommation_paris,
    clean.consommation_evry
CASCADE;

-- S1 Paris: normalize postal code 750050 -> 75005 and convert Wh/day -> kWh/day (/ 1000)
INSERT INTO clean.consommation_paris (
    id_adr,
    numero,
    nom_rue,
    code_postal,
    nb_kw_jour,
    source_code_postal,
    source_nb_kw_jour,
    unit_status
)
SELECT
    s.id_adr,
    s.numero,
    stage.normalize_text(s.nom_rue),
    CASE
        WHEN REGEXP_REPLACE(COALESCE(r."Code_Postal", ''), '[^0-9]', '', 'g') ~ '^75[0-9]{3}'
        THEN LEFT(REGEXP_REPLACE(r."Code_Postal", '[^0-9]', '', 'g'), 5)::integer
        ELSE s.code_postal
    END,
    ROUND(s.nb_kw_jour / 1000.0, 6),
    r."Code_Postal",
    r."NB_KW_Jour",
    'assumed'
FROM stage.consommation_paris AS s
JOIN raw.consommation_paris AS r
    ON NULLIF(TRIM(r."ID_Adr"), '') = s.id_adr
WHERE s.id_adr IS NOT NULL;

-- S2 Evry: normalize postal codes (9100000, 910000, 91000a -> 91000) and impute missing kWh/day with S2 median
WITH s2_stats AS (
    SELECT
        PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY nb_kw_jour)::numeric AS median_kw
    FROM stage.consommation_evry
    WHERE nb_kw_jour IS NOT NULL
)
INSERT INTO clean.consommation_evry (
    id_adr,
    numero,
    nom_rue,
    code_postal,
    nb_kw_jour,
    source_code_postal,
    source_nb_kw_jour,
    unit_status
)
SELECT
    s.id_adr,
    s.numero,
    stage.normalize_text(s.nom_rue),
    CASE
        WHEN REGEXP_REPLACE(COALESCE(r."Code_Postal", ''), '[^0-9]', '', 'g') ~ '^91000'
        THEN 91000
        ELSE s.code_postal
    END,
    COALESCE(s.nb_kw_jour, ROUND(s2_stats.median_kw, 6)),
    r."Code_Postal",
    r."NB_KW_Jour",
    'assumed'
FROM stage.consommation_evry AS s
JOIN raw.consommation_evry AS r
    ON NULLIF(TRIM(r."ID_Adr"), '') = s.id_adr
CROSS JOIN s2_stats
WHERE s.id_adr IS NOT NULL;
