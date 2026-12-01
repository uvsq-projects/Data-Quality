DO $test$
DECLARE
    result record;
BEGIN
    SELECT * INTO result
    FROM quality.v_key_completeness_s1_consumption_id_adr;
    IF result.complete_key_rows <> 13 OR result.total_rows <> 13 THEN
        RAISE EXCEPTION 'Unexpected S1 consumption key completeness';
    END IF;

    SELECT * INTO result
    FROM quality.v_key_completeness_s1_population_id_personne;
    IF result.complete_key_rows <> 12 OR result.total_rows <> 12 THEN
        RAISE EXCEPTION 'Unexpected S1 population key completeness';
    END IF;

    SELECT * INTO result
    FROM quality.v_key_completeness_s2_consumption_id_adr;
    IF result.complete_key_rows <> 12 OR result.total_rows <> 12 THEN
        RAISE EXCEPTION 'Unexpected S2 consumption key completeness';
    END IF;

    SELECT * INTO result
    FROM quality.v_key_completeness_s2_population_id_personne;
    IF result.complete_key_rows <> 12 OR result.total_rows <> 12 THEN
        RAISE EXCEPTION 'Unexpected S2 population key completeness';
    END IF;

    SELECT * INTO result
    FROM quality.v_key_completeness_s3_csp_id_csp;
    IF result.complete_key_rows <> 6 OR result.total_rows <> 6 THEN
        RAISE EXCEPTION 'Unexpected S3 CSP key completeness';
    END IF;

    SELECT * INTO result
    FROM quality.v_key_completeness_s4_iris_composite;
    IF result.complete_key_rows <> 13 OR result.total_rows <> 13 THEN
        RAISE EXCEPTION 'Unexpected S4 IRIS composite-key completeness';
    END IF;

    SELECT * INTO result
    FROM quality.v_uniqueness_s1_consumption_id_adr;
    IF result.distinct_values <> 13 OR result.total_rows <> 13 THEN
        RAISE EXCEPTION 'Unexpected S1 consumption key uniqueness';
    END IF;

    SELECT * INTO result
    FROM quality.v_uniqueness_s1_population_id_personne;
    IF result.distinct_values <> 12 OR result.total_rows <> 12 THEN
        RAISE EXCEPTION 'Unexpected S1 population key uniqueness';
    END IF;

    SELECT * INTO result
    FROM quality.v_uniqueness_s2_consumption_id_adr;
    IF result.distinct_values <> 12 OR result.total_rows <> 12 THEN
        RAISE EXCEPTION 'Unexpected S2 consumption key uniqueness';
    END IF;

    SELECT * INTO result
    FROM quality.v_uniqueness_s2_population_id_personne;
    IF result.distinct_values <> 12 OR result.total_rows <> 12 THEN
        RAISE EXCEPTION 'Unexpected S2 population key uniqueness';
    END IF;

    SELECT * INTO result
    FROM quality.v_uniqueness_s3_csp_id_csp;
    IF result.distinct_values <> 6 OR result.total_rows <> 6 THEN
        RAISE EXCEPTION 'Unexpected S3 CSP key uniqueness';
    END IF;

    SELECT * INTO result
    FROM quality.v_uniqueness_s4_iris_composite;
    IF result.distinct_values <> 13 OR result.total_rows <> 13 THEN
        RAISE EXCEPTION 'Unexpected S4 IRIS composite-key uniqueness';
    END IF;

    SELECT * INTO result
    FROM quality.v_relation_population_consumption_s1;
    IF result.linked_rows <> 12 OR result.total_rows <> 12 THEN
        RAISE EXCEPTION 'Unexpected S1 population-to-consumption coverage';
    END IF;

    SELECT * INTO result
    FROM quality.v_relation_population_consumption_s2;
    IF result.linked_rows <> 7 OR result.total_rows <> 12 THEN
        RAISE EXCEPTION 'Unexpected S2 population-to-consumption coverage';
    END IF;

    SELECT * INTO result
    FROM quality.v_relation_consumption_iris_s1;
    IF result.linked_rows <> 13
       OR result.total_rows <> 13
       OR result.ambiguous_rows <> 4 THEN
        RAISE EXCEPTION 'Unexpected S1 consumption-to-IRIS coverage or ambiguity';
    END IF;

    SELECT * INTO result
    FROM quality.v_relation_consumption_iris_s2;
    IF result.linked_rows <> 8 OR result.total_rows <> 12 THEN
        RAISE EXCEPTION 'Unexpected S2 consumption-to-IRIS coverage';
    END IF;

    SELECT * INTO result
    FROM quality.v_clean_key_completeness_s1_consumption_id_adr;
    IF result.complete_key_rate <> 1 THEN
        RAISE EXCEPTION 'Unexpected clean S1 consumption key completeness';
    END IF;

    SELECT * INTO result
    FROM quality.v_clean_key_completeness_s2_population_id_personne;
    IF result.complete_key_rate <> 1 THEN
        RAISE EXCEPTION 'Unexpected clean S2 population key completeness';
    END IF;

    SELECT * INTO result
    FROM quality.v_clean_key_completeness_s3_csp_id_csp;
    IF result.complete_key_rows <> 6 OR result.total_rows <> 6 THEN
        RAISE EXCEPTION 'Unexpected clean S3 CSP key completeness';
    END IF;

    SELECT * INTO result
    FROM quality.v_clean_relation_population_consumption_s1;
    IF result.linked_rows <> 12
       OR result.total_rows <> 12
       OR result.ambiguous_rows <> 0 THEN
        RAISE EXCEPTION 'Unexpected clean S1 population-to-consumption coverage';
    END IF;

    SELECT * INTO result
    FROM quality.v_clean_relation_population_consumption_s2;
    IF result.linked_rows <> 8
       OR result.total_rows <> 12
       OR result.ambiguous_rows <> 0 THEN
        RAISE EXCEPTION 'Unexpected clean S2 population-to-consumption coverage';
    END IF;

    SELECT * INTO result
    FROM quality.v_clean_relation_consumption_iris_s1;
    IF result.linked_rows <> 13
       OR result.total_rows <> 13
       OR result.ambiguous_rows <> 4 THEN
        RAISE EXCEPTION 'Unexpected clean S1 consumption-to-IRIS coverage or ambiguity';
    END IF;

    SELECT * INTO result
    FROM quality.v_clean_relation_consumption_iris_s2;
    IF result.linked_rows <> 8 OR result.total_rows <> 12 THEN
        RAISE EXCEPTION 'Unexpected clean S2 consumption-to-IRIS coverage';
    END IF;
END
$test$;
