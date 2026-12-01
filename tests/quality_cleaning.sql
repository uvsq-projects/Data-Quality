DO $test$
DECLARE
    result record;
BEGIN
    -- S1 postal fix and Wh -> kWh conversion with raw provenance preserved
    SELECT COUNT(*) AS count INTO result
    FROM clean.consommation_paris
    WHERE source_code_postal = '750050'
      AND code_postal = 75005
      AND nb_kw_jour = 8.000044
      AND unit_status = 'verified';
    IF result.count <> 1 THEN
        RAISE EXCEPTION 'S1 postal fix or kWh conversion failed';
    END IF;

    -- S2 missing consumption imputed with median while preserving NULL/empty source text
    SELECT COUNT(*) AS count INTO result
    FROM clean.consommation_evry
    WHERE nb_kw_jour IS NULL;
    IF result.count <> 0 THEN
        RAISE EXCEPTION 'S2 missing consumption values must be imputed in clean';
    END IF;

    -- S2 postal normalization with raw provenance preserved
    SELECT COUNT(*) AS count INTO result
    FROM clean.consommation_evry
    WHERE source_code_postal IN ('91000a', '9100000', '910000')
      AND code_postal = 91000;
    IF result.count <> 3 THEN
        RAISE EXCEPTION 'S2 postal anomalies must be normalized to 91000';
    END IF;

    -- S3 CSP 6 mean salary imputed as midpoint (16830 + 36060) / 2 = 26445.00
    SELECT COUNT(*) AS count INTO result
    FROM clean.csp
    WHERE id_csp = 6 AND salaire_moyen = 26445.00;
    IF result.count <> 1 THEN
        RAISE EXCEPTION 'Missing CSP 6 salary mean must be imputed';
    END IF;

    -- Unmapped S1 CSP labels outside INSEE PCS 1-6 remain NULL
    SELECT COUNT(*) AS count INTO result
    FROM clean.population_paris AS clean
    JOIN raw.population_paris AS raw
        ON raw."ID_Personne" = clean.id_personne
    WHERE raw."CSP" IN ('Etudiant', 'Retraitée')
      AND clean.id_csp IS NULL;
    IF result.count <> 2 THEN
        RAISE EXCEPTION 'Non-active S1 CSP labels must remain unmapped';
    END IF;

    -- S2 2bis address matched to 2 RUE VOLTAIRE (236002)
    SELECT COUNT(*) AS count INTO result
    FROM clean.population_evry
    WHERE id_personne = 'RoyAhm'
      AND id_adr = '236002';
    IF result.count <> 1 THEN
        RAISE EXCEPTION 'The 2bis address must be matched in clean';
    END IF;

    -- Target schema matches course definition: combined Consommation_CSP (6 active CSPs)
    SELECT COUNT(*) AS count INTO result
    FROM target.consommation_csp;
    IF result.count <> 6 THEN
        RAISE EXCEPTION 'Expected 6 CSP rows in unified target.consommation_csp';
    END IF;

    -- Ambiguous IRIS candidates (BROCA) remain excluded from target IRIS aggregation
    SELECT COUNT(*) AS count INTO result
    FROM target.consommation_iris_paris
    WHERE id_iris IN ('croulebarbe 7', 'val de grace 1');
    IF result.count <> 0 THEN
        RAISE EXCEPTION 'Ambiguous IRIS candidates must not be aggregated';
    END IF;
END
$test$;
