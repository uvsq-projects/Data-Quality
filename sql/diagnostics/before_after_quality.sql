CREATE SCHEMA IF NOT EXISTS quality;

CREATE OR REPLACE VIEW quality.v_before_after_quality AS
SELECT
    'S2 consumption completeness' AS metric_name,
    (SELECT COUNT(*) FILTER (WHERE NULLIF(btrim("NB_KW_Jour"), '') IS NOT NULL)::numeric / COUNT(*) FROM raw.consommation_evry) AS before_clean_value,
    (SELECT COUNT(*) FILTER (WHERE nb_kw_jour IS NOT NULL)::numeric / COUNT(*) FROM clean.consommation_evry) AS after_clean_value
UNION ALL
SELECT
    'S3 CSP mean salary completeness' AS metric_name,
    (SELECT COUNT(*) FILTER (WHERE NULLIF(btrim("Salair_Moyen"), '') IS NOT NULL)::numeric / COUNT(*) FROM raw.csp) AS before_clean_value,
    (SELECT COUNT(*) FILTER (WHERE salaire_moyen IS NOT NULL)::numeric / COUNT(*) FROM clean.csp) AS after_clean_value
UNION ALL
SELECT
    'S2 population -> consumption link coverage' AS metric_name,
    (SELECT link_coverage FROM quality.v_relation_population_consumption_s2) AS before_clean_value,
    (SELECT link_coverage FROM quality.v_clean_relation_population_consumption_s2) AS after_clean_value
UNION ALL
SELECT
    'S1/S2 consumption median ratio (scale alignment)' AS metric_name,
    (SELECT scale_ratio FROM quality.v_scale_difference_s1_vs_s2_consumption) AS before_clean_value,
    (SELECT
        (SELECT PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY nb_kw_jour)::numeric FROM clean.consommation_paris)
        / NULLIF((SELECT PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY nb_kw_jour)::numeric FROM clean.consommation_evry), 0)
    );
