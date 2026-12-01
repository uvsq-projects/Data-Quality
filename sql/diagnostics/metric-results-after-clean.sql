CREATE SCHEMA IF NOT EXISTS quality;

CREATE OR REPLACE VIEW quality.v_metric_results AS
SELECT 'completeness.attribute'::text AS metric_key, 'clean.population_paris'::text AS object_key,
       sum(NULLIF(to_jsonb(q)->>'non_null_values', '')::numeric) / NULLIF(sum(NULLIF(to_jsonb(q)->>'total_rows', '')::numeric), 0) AS value,
       sum(NULLIF(to_jsonb(q)->>'non_null_values', '')::numeric) AS numerator,
       sum(NULLIF(to_jsonb(q)->>'total_rows', '')::numeric) AS denominator,
       COALESCE(jsonb_agg(to_jsonb(q)), '[]'::jsonb) AS details
FROM quality.v_clean_completeness_s1_population AS q
UNION ALL
SELECT 'completeness.attribute'::text AS metric_key, 'clean.population_evry'::text AS object_key,
       sum(NULLIF(to_jsonb(q)->>'non_null_values', '')::numeric) / NULLIF(sum(NULLIF(to_jsonb(q)->>'total_rows', '')::numeric), 0) AS value,
       sum(NULLIF(to_jsonb(q)->>'non_null_values', '')::numeric) AS numerator,
       sum(NULLIF(to_jsonb(q)->>'total_rows', '')::numeric) AS denominator,
       COALESCE(jsonb_agg(to_jsonb(q)), '[]'::jsonb) AS details
FROM quality.v_clean_completeness_s2_population AS q
UNION ALL
SELECT 'completeness.attribute'::text AS metric_key, 'clean.consommation_paris'::text AS object_key,
       sum(NULLIF(to_jsonb(q)->>'non_null_values', '')::numeric) / NULLIF(sum(NULLIF(to_jsonb(q)->>'total_rows', '')::numeric), 0) AS value,
       sum(NULLIF(to_jsonb(q)->>'non_null_values', '')::numeric) AS numerator,
       sum(NULLIF(to_jsonb(q)->>'total_rows', '')::numeric) AS denominator,
       COALESCE(jsonb_agg(to_jsonb(q)), '[]'::jsonb) AS details
FROM quality.v_clean_completeness_s1_consumption AS q
UNION ALL
SELECT 'completeness.attribute'::text AS metric_key, 'clean.consommation_evry'::text AS object_key,
       sum(NULLIF(to_jsonb(q)->>'non_null_values', '')::numeric) / NULLIF(sum(NULLIF(to_jsonb(q)->>'total_rows', '')::numeric), 0) AS value,
       sum(NULLIF(to_jsonb(q)->>'non_null_values', '')::numeric) AS numerator,
       sum(NULLIF(to_jsonb(q)->>'total_rows', '')::numeric) AS denominator,
       COALESCE(jsonb_agg(to_jsonb(q)), '[]'::jsonb) AS details
FROM quality.v_clean_completeness_s2_consumption AS q
UNION ALL
SELECT 'completeness.attribute'::text AS metric_key, 'clean.csp'::text AS object_key,
       sum(NULLIF(to_jsonb(q)->>'non_null_values', '')::numeric) / NULLIF(sum(NULLIF(to_jsonb(q)->>'total_rows', '')::numeric), 0) AS value,
       sum(NULLIF(to_jsonb(q)->>'non_null_values', '')::numeric) AS numerator,
       sum(NULLIF(to_jsonb(q)->>'total_rows', '')::numeric) AS denominator,
       COALESCE(jsonb_agg(to_jsonb(q)), '[]'::jsonb) AS details
FROM quality.v_clean_completeness_s3_csp AS q
UNION ALL
SELECT 'completeness.density'::text AS metric_key, 'clean.population_paris'::text AS object_key,
       sum(NULLIF(to_jsonb(q)->>'non_null_attributes', '')::numeric) / NULLIF(sum(NULLIF(to_jsonb(q)->>'total_attributes', '')::numeric), 0) AS value,
       sum(NULLIF(to_jsonb(q)->>'non_null_attributes', '')::numeric) AS numerator,
       sum(NULLIF(to_jsonb(q)->>'total_attributes', '')::numeric) AS denominator,
       COALESCE(jsonb_agg(to_jsonb(q)), '[]'::jsonb) AS details
FROM quality.v_clean_density_s1_population AS q
UNION ALL
SELECT 'completeness.density'::text AS metric_key, 'clean.population_evry'::text AS object_key,
       sum(NULLIF(to_jsonb(q)->>'non_null_attributes', '')::numeric) / NULLIF(sum(NULLIF(to_jsonb(q)->>'total_attributes', '')::numeric), 0) AS value,
       sum(NULLIF(to_jsonb(q)->>'non_null_attributes', '')::numeric) AS numerator,
       sum(NULLIF(to_jsonb(q)->>'total_attributes', '')::numeric) AS denominator,
       COALESCE(jsonb_agg(to_jsonb(q)), '[]'::jsonb) AS details
FROM quality.v_clean_density_s2_population AS q
UNION ALL
SELECT 'completeness.density'::text AS metric_key, 'clean.consommation_paris'::text AS object_key,
       sum(NULLIF(to_jsonb(q)->>'non_null_attributes', '')::numeric) / NULLIF(sum(NULLIF(to_jsonb(q)->>'total_attributes', '')::numeric), 0) AS value,
       sum(NULLIF(to_jsonb(q)->>'non_null_attributes', '')::numeric) AS numerator,
       sum(NULLIF(to_jsonb(q)->>'total_attributes', '')::numeric) AS denominator,
       COALESCE(jsonb_agg(to_jsonb(q)), '[]'::jsonb) AS details
FROM quality.v_clean_density_s1_consumption AS q
UNION ALL
SELECT 'completeness.density'::text AS metric_key, 'clean.consommation_evry'::text AS object_key,
       sum(NULLIF(to_jsonb(q)->>'non_null_attributes', '')::numeric) / NULLIF(sum(NULLIF(to_jsonb(q)->>'total_attributes', '')::numeric), 0) AS value,
       sum(NULLIF(to_jsonb(q)->>'non_null_attributes', '')::numeric) AS numerator,
       sum(NULLIF(to_jsonb(q)->>'total_attributes', '')::numeric) AS denominator,
       COALESCE(jsonb_agg(to_jsonb(q)), '[]'::jsonb) AS details
FROM quality.v_clean_density_s2_consumption AS q
UNION ALL
SELECT 'completeness.density'::text AS metric_key, 'clean.csp'::text AS object_key,
       sum(NULLIF(to_jsonb(q)->>'non_null_attributes', '')::numeric) / NULLIF(sum(NULLIF(to_jsonb(q)->>'total_attributes', '')::numeric), 0) AS value,
       sum(NULLIF(to_jsonb(q)->>'non_null_attributes', '')::numeric) AS numerator,
       sum(NULLIF(to_jsonb(q)->>'total_attributes', '')::numeric) AS denominator,
       COALESCE(jsonb_agg(to_jsonb(q)), '[]'::jsonb) AS details
FROM quality.v_clean_density_s3_csp AS q
UNION ALL
SELECT 'completeness.relation'::text AS metric_key, 'clean.population_paris'::text AS object_key,
       sum(NULLIF(to_jsonb(q)->>'non_null_values', '')::numeric) / NULLIF(sum(NULLIF(to_jsonb(q)->>'possible_values', '')::numeric), 0) AS value,
       sum(NULLIF(to_jsonb(q)->>'non_null_values', '')::numeric) AS numerator,
       sum(NULLIF(to_jsonb(q)->>'possible_values', '')::numeric) AS denominator,
       COALESCE(jsonb_agg(to_jsonb(q)), '[]'::jsonb) AS details
FROM quality.v_clean_relation_completeness_s1_population AS q
UNION ALL
SELECT 'completeness.relation'::text AS metric_key, 'clean.population_evry'::text AS object_key,
       sum(NULLIF(to_jsonb(q)->>'non_null_values', '')::numeric) / NULLIF(sum(NULLIF(to_jsonb(q)->>'possible_values', '')::numeric), 0) AS value,
       sum(NULLIF(to_jsonb(q)->>'non_null_values', '')::numeric) AS numerator,
       sum(NULLIF(to_jsonb(q)->>'possible_values', '')::numeric) AS denominator,
       COALESCE(jsonb_agg(to_jsonb(q)), '[]'::jsonb) AS details
FROM quality.v_clean_relation_completeness_s2_population AS q
UNION ALL
SELECT 'completeness.relation'::text AS metric_key, 'clean.consommation_paris'::text AS object_key,
       sum(NULLIF(to_jsonb(q)->>'non_null_values', '')::numeric) / NULLIF(sum(NULLIF(to_jsonb(q)->>'possible_values', '')::numeric), 0) AS value,
       sum(NULLIF(to_jsonb(q)->>'non_null_values', '')::numeric) AS numerator,
       sum(NULLIF(to_jsonb(q)->>'possible_values', '')::numeric) AS denominator,
       COALESCE(jsonb_agg(to_jsonb(q)), '[]'::jsonb) AS details
FROM quality.v_clean_relation_completeness_s1_consumption AS q
UNION ALL
SELECT 'completeness.relation'::text AS metric_key, 'clean.consommation_evry'::text AS object_key,
       sum(NULLIF(to_jsonb(q)->>'non_null_values', '')::numeric) / NULLIF(sum(NULLIF(to_jsonb(q)->>'possible_values', '')::numeric), 0) AS value,
       sum(NULLIF(to_jsonb(q)->>'non_null_values', '')::numeric) AS numerator,
       sum(NULLIF(to_jsonb(q)->>'possible_values', '')::numeric) AS denominator,
       COALESCE(jsonb_agg(to_jsonb(q)), '[]'::jsonb) AS details
FROM quality.v_clean_relation_completeness_s2_consumption AS q
UNION ALL
SELECT 'completeness.relation'::text AS metric_key, 'clean.csp'::text AS object_key,
       sum(NULLIF(to_jsonb(q)->>'non_null_values', '')::numeric) / NULLIF(sum(NULLIF(to_jsonb(q)->>'possible_values', '')::numeric), 0) AS value,
       sum(NULLIF(to_jsonb(q)->>'non_null_values', '')::numeric) AS numerator,
       sum(NULLIF(to_jsonb(q)->>'possible_values', '')::numeric) AS denominator,
       COALESCE(jsonb_agg(to_jsonb(q)), '[]'::jsonb) AS details
FROM quality.v_clean_relation_completeness_s3_csp AS q
UNION ALL
SELECT 'completeness.relation'::text AS metric_key, 'clean.iris'::text AS object_key,
       sum(NULLIF(to_jsonb(q)->>'non_null_values', '')::numeric) / NULLIF(sum(NULLIF(to_jsonb(q)->>'possible_values', '')::numeric), 0) AS value,
       sum(NULLIF(to_jsonb(q)->>'non_null_values', '')::numeric) AS numerator,
       sum(NULLIF(to_jsonb(q)->>'possible_values', '')::numeric) AS denominator,
       COALESCE(jsonb_agg(to_jsonb(q)), '[]'::jsonb) AS details
FROM quality.v_clean_relation_completeness_s4_iris AS q
UNION ALL
SELECT 'completeness.key'::text AS metric_key, 'clean.consommation_paris'::text AS object_key,
       sum(NULLIF(to_jsonb(q)->>'complete_key_rows', '')::numeric) / NULLIF(sum(NULLIF(to_jsonb(q)->>'total_rows', '')::numeric), 0) AS value,
       sum(NULLIF(to_jsonb(q)->>'complete_key_rows', '')::numeric) AS numerator,
       sum(NULLIF(to_jsonb(q)->>'total_rows', '')::numeric) AS denominator,
       COALESCE(jsonb_agg(to_jsonb(q)), '[]'::jsonb) AS details
FROM quality.v_clean_key_completeness_s1_consumption_id_adr AS q
UNION ALL
SELECT 'completeness.key'::text AS metric_key, 'clean.population_paris'::text AS object_key,
       sum(NULLIF(to_jsonb(q)->>'complete_key_rows', '')::numeric) / NULLIF(sum(NULLIF(to_jsonb(q)->>'total_rows', '')::numeric), 0) AS value,
       sum(NULLIF(to_jsonb(q)->>'complete_key_rows', '')::numeric) AS numerator,
       sum(NULLIF(to_jsonb(q)->>'total_rows', '')::numeric) AS denominator,
       COALESCE(jsonb_agg(to_jsonb(q)), '[]'::jsonb) AS details
FROM quality.v_clean_key_completeness_s1_population_id_personne AS q
UNION ALL
SELECT 'completeness.key'::text AS metric_key, 'clean.consommation_evry'::text AS object_key,
       sum(NULLIF(to_jsonb(q)->>'complete_key_rows', '')::numeric) / NULLIF(sum(NULLIF(to_jsonb(q)->>'total_rows', '')::numeric), 0) AS value,
       sum(NULLIF(to_jsonb(q)->>'complete_key_rows', '')::numeric) AS numerator,
       sum(NULLIF(to_jsonb(q)->>'total_rows', '')::numeric) AS denominator,
       COALESCE(jsonb_agg(to_jsonb(q)), '[]'::jsonb) AS details
FROM quality.v_clean_key_completeness_s2_consumption_id_adr AS q
UNION ALL
SELECT 'completeness.key'::text AS metric_key, 'clean.population_evry'::text AS object_key,
       sum(NULLIF(to_jsonb(q)->>'complete_key_rows', '')::numeric) / NULLIF(sum(NULLIF(to_jsonb(q)->>'total_rows', '')::numeric), 0) AS value,
       sum(NULLIF(to_jsonb(q)->>'complete_key_rows', '')::numeric) AS numerator,
       sum(NULLIF(to_jsonb(q)->>'total_rows', '')::numeric) AS denominator,
       COALESCE(jsonb_agg(to_jsonb(q)), '[]'::jsonb) AS details
FROM quality.v_clean_key_completeness_s2_population_id_personne AS q
UNION ALL
SELECT 'completeness.key'::text AS metric_key, 'clean.csp'::text AS object_key,
       sum(NULLIF(to_jsonb(q)->>'complete_key_rows', '')::numeric) / NULLIF(sum(NULLIF(to_jsonb(q)->>'total_rows', '')::numeric), 0) AS value,
       sum(NULLIF(to_jsonb(q)->>'complete_key_rows', '')::numeric) AS numerator,
       sum(NULLIF(to_jsonb(q)->>'total_rows', '')::numeric) AS denominator,
       COALESCE(jsonb_agg(to_jsonb(q)), '[]'::jsonb) AS details
FROM quality.v_clean_key_completeness_s3_csp_id_csp AS q
UNION ALL
SELECT 'completeness.key'::text AS metric_key, 'clean.iris'::text AS object_key,
       sum(NULLIF(to_jsonb(q)->>'complete_key_rows', '')::numeric) / NULLIF(sum(NULLIF(to_jsonb(q)->>'total_rows', '')::numeric), 0) AS value,
       sum(NULLIF(to_jsonb(q)->>'complete_key_rows', '')::numeric) AS numerator,
       sum(NULLIF(to_jsonb(q)->>'total_rows', '')::numeric) AS denominator,
       COALESCE(jsonb_agg(to_jsonb(q)), '[]'::jsonb) AS details
FROM quality.v_clean_key_completeness_s4_iris_composite AS q
UNION ALL
SELECT 'completeness.link'::text AS metric_key, 'relation.clean.population_consumption.s1'::text AS object_key,
       sum(NULLIF(to_jsonb(q)->>'linked_rows', '')::numeric) / NULLIF(sum(NULLIF(to_jsonb(q)->>'total_rows', '')::numeric), 0) AS value,
       sum(NULLIF(to_jsonb(q)->>'linked_rows', '')::numeric) AS numerator,
       sum(NULLIF(to_jsonb(q)->>'total_rows', '')::numeric) AS denominator,
       COALESCE(jsonb_agg(to_jsonb(q)), '[]'::jsonb) AS details
FROM quality.v_clean_relation_population_consumption_s1 AS q
UNION ALL
SELECT 'completeness.link'::text AS metric_key, 'relation.clean.population_consumption.s2'::text AS object_key,
       sum(NULLIF(to_jsonb(q)->>'linked_rows', '')::numeric) / NULLIF(sum(NULLIF(to_jsonb(q)->>'total_rows', '')::numeric), 0) AS value,
       sum(NULLIF(to_jsonb(q)->>'linked_rows', '')::numeric) AS numerator,
       sum(NULLIF(to_jsonb(q)->>'total_rows', '')::numeric) AS denominator,
       COALESCE(jsonb_agg(to_jsonb(q)), '[]'::jsonb) AS details
FROM quality.v_clean_relation_population_consumption_s2 AS q
UNION ALL
SELECT 'completeness.link'::text AS metric_key, 'relation.clean.consumption_iris.s1'::text AS object_key,
       sum(NULLIF(to_jsonb(q)->>'linked_rows', '')::numeric) / NULLIF(sum(NULLIF(to_jsonb(q)->>'total_rows', '')::numeric), 0) AS value,
       sum(NULLIF(to_jsonb(q)->>'linked_rows', '')::numeric) AS numerator,
       sum(NULLIF(to_jsonb(q)->>'total_rows', '')::numeric) AS denominator,
       COALESCE(jsonb_agg(to_jsonb(q)), '[]'::jsonb) AS details
FROM quality.v_clean_relation_consumption_iris_s1 AS q
UNION ALL
SELECT 'completeness.link'::text AS metric_key, 'relation.clean.consumption_iris.s2'::text AS object_key,
       sum(NULLIF(to_jsonb(q)->>'linked_rows', '')::numeric) / NULLIF(sum(NULLIF(to_jsonb(q)->>'total_rows', '')::numeric), 0) AS value,
       sum(NULLIF(to_jsonb(q)->>'linked_rows', '')::numeric) AS numerator,
       sum(NULLIF(to_jsonb(q)->>'total_rows', '')::numeric) AS denominator,
       COALESCE(jsonb_agg(to_jsonb(q)), '[]'::jsonb) AS details
FROM quality.v_clean_relation_consumption_iris_s2 AS q
UNION ALL
SELECT 'coherence.format.postal_code'::text AS metric_key, 'clean.consommation_paris'::text AS object_key,
       sum(NULLIF(to_jsonb(q)->>'valid_values', '')::numeric) / NULLIF(sum(NULLIF(to_jsonb(q)->>'total_rows', '')::numeric), 0) AS value,
       sum(NULLIF(to_jsonb(q)->>'valid_values', '')::numeric) AS numerator,
       sum(NULLIF(to_jsonb(q)->>'total_rows', '')::numeric) AS denominator,
       COALESCE(jsonb_agg(to_jsonb(q)), '[]'::jsonb) AS details
FROM quality.v_clean_conformity_s1_consumption_code_postal AS q
UNION ALL
SELECT 'coherence.format.address_id.s1'::text AS metric_key, 'clean.consommation_paris'::text AS object_key,
       sum(NULLIF(to_jsonb(q)->>'valid_values', '')::numeric) / NULLIF(sum(NULLIF(to_jsonb(q)->>'total_rows', '')::numeric), 0) AS value,
       sum(NULLIF(to_jsonb(q)->>'valid_values', '')::numeric) AS numerator,
       sum(NULLIF(to_jsonb(q)->>'total_rows', '')::numeric) AS denominator,
       COALESCE(jsonb_agg(to_jsonb(q)), '[]'::jsonb) AS details
FROM quality.v_clean_conformity_s1_consumption_id_adr AS q
UNION ALL
SELECT 'coherence.format.postal_code'::text AS metric_key, 'clean.consommation_evry'::text AS object_key,
       sum(NULLIF(to_jsonb(q)->>'valid_values', '')::numeric) / NULLIF(sum(NULLIF(to_jsonb(q)->>'total_rows', '')::numeric), 0) AS value,
       sum(NULLIF(to_jsonb(q)->>'valid_values', '')::numeric) AS numerator,
       sum(NULLIF(to_jsonb(q)->>'total_rows', '')::numeric) AS denominator,
       COALESCE(jsonb_agg(to_jsonb(q)), '[]'::jsonb) AS details
FROM quality.v_clean_conformity_s2_consumption_code_postal AS q
UNION ALL
SELECT 'coherence.format.address_id.s2'::text AS metric_key, 'clean.consommation_evry'::text AS object_key,
       sum(NULLIF(to_jsonb(q)->>'valid_values', '')::numeric) / NULLIF(sum(NULLIF(to_jsonb(q)->>'total_rows', '')::numeric), 0) AS value,
       sum(NULLIF(to_jsonb(q)->>'valid_values', '')::numeric) AS numerator,
       sum(NULLIF(to_jsonb(q)->>'total_rows', '')::numeric) AS denominator,
       COALESCE(jsonb_agg(to_jsonb(q)), '[]'::jsonb) AS details
FROM quality.v_clean_conformity_s2_consumption_id_adr AS q
UNION ALL
SELECT 'coherence.format.population_csp'::text AS metric_key, 'clean.population_evry'::text AS object_key,
       sum(NULLIF(to_jsonb(q)->>'valid_values', '')::numeric) / NULLIF(sum(NULLIF(to_jsonb(q)->>'total_rows', '')::numeric), 0) AS value,
       sum(NULLIF(to_jsonb(q)->>'valid_values', '')::numeric) AS numerator,
       sum(NULLIF(to_jsonb(q)->>'total_rows', '')::numeric) AS denominator,
       COALESCE(jsonb_agg(to_jsonb(q)), '[]'::jsonb) AS details
FROM quality.v_clean_conformity_s2_population_csp AS q
UNION ALL
SELECT 'coherence.numeric'::text AS metric_key, 'clean.consommation_paris'::text AS object_key,
       sum(NULLIF(to_jsonb(q)->>'parseable_values', '')::numeric) / NULLIF(sum(NULLIF(to_jsonb(q)->>'total_rows', '')::numeric), 0) AS value,
       sum(NULLIF(to_jsonb(q)->>'parseable_values', '')::numeric) AS numerator,
       sum(NULLIF(to_jsonb(q)->>'total_rows', '')::numeric) AS denominator,
       COALESCE(jsonb_agg(to_jsonb(q)), '[]'::jsonb) AS details
FROM quality.v_clean_validity_s1_consumption_nb_kw_jour AS q
UNION ALL
SELECT 'coherence.integrity'::text AS metric_key, 'clean.consommation_paris'::text AS object_key,
       sum(NULLIF(to_jsonb(q)->>'valid_values', '')::numeric) / NULLIF(sum(NULLIF(to_jsonb(q)->>'total_rows', '')::numeric), 0) AS value,
       sum(NULLIF(to_jsonb(q)->>'valid_values', '')::numeric) AS numerator,
       sum(NULLIF(to_jsonb(q)->>'total_rows', '')::numeric) AS denominator,
       COALESCE(jsonb_agg(to_jsonb(q)), '[]'::jsonb) AS details
FROM quality.v_clean_integrity_s1_consumption_positive_value AS q
UNION ALL
SELECT 'coherence.numeric'::text AS metric_key, 'clean.consommation_evry'::text AS object_key,
       sum(NULLIF(to_jsonb(q)->>'parseable_values', '')::numeric) / NULLIF(sum(NULLIF(to_jsonb(q)->>'total_rows', '')::numeric), 0) AS value,
       sum(NULLIF(to_jsonb(q)->>'parseable_values', '')::numeric) AS numerator,
       sum(NULLIF(to_jsonb(q)->>'total_rows', '')::numeric) AS denominator,
       COALESCE(jsonb_agg(to_jsonb(q)), '[]'::jsonb) AS details
FROM quality.v_clean_validity_s2_consumption_nb_kw_jour AS q
UNION ALL
SELECT 'coherence.integrity'::text AS metric_key, 'clean.consommation_evry'::text AS object_key,
       sum(NULLIF(to_jsonb(q)->>'valid_values', '')::numeric) / NULLIF(sum(NULLIF(to_jsonb(q)->>'total_rows', '')::numeric), 0) AS value,
       sum(NULLIF(to_jsonb(q)->>'valid_values', '')::numeric) AS numerator,
       sum(NULLIF(to_jsonb(q)->>'total_rows', '')::numeric) AS denominator,
       COALESCE(jsonb_agg(to_jsonb(q)), '[]'::jsonb) AS details
FROM quality.v_clean_integrity_s2_consumption_positive_value AS q
UNION ALL
SELECT 'coherence.numeric'::text AS metric_key, 'clean.csp'::text AS object_key,
       sum(NULLIF(to_jsonb(q)->>'parseable_values', '')::numeric) / NULLIF(sum(NULLIF(to_jsonb(q)->>'total_rows', '')::numeric), 0) AS value,
       sum(NULLIF(to_jsonb(q)->>'parseable_values', '')::numeric) AS numerator,
       sum(NULLIF(to_jsonb(q)->>'total_rows', '')::numeric) AS denominator,
       COALESCE(jsonb_agg(to_jsonb(q)), '[]'::jsonb) AS details
FROM quality.v_clean_validity_s3_csp_salaries AS q
UNION ALL
SELECT 'coherence.integrity.salary_order'::text AS metric_key, 'clean.csp'::text AS object_key,
       sum(NULLIF(to_jsonb(q)->>'valid_rows', '')::numeric) / NULLIF(sum(NULLIF(to_jsonb(q)->>'tested_rows', '')::numeric), 0) AS value,
       sum(NULLIF(to_jsonb(q)->>'valid_rows', '')::numeric) AS numerator,
       sum(NULLIF(to_jsonb(q)->>'tested_rows', '')::numeric) AS denominator,
       COALESCE(jsonb_agg(to_jsonb(q)), '[]'::jsonb) AS details
FROM quality.v_clean_integrity_s3_csp_salary_order AS q
UNION ALL
SELECT 'coherence.key'::text AS metric_key, 'clean.consommation_paris'::text AS object_key,
       sum(NULLIF(to_jsonb(q)->>'distinct_values', '')::numeric) / NULLIF(sum(NULLIF(to_jsonb(q)->>'total_rows', '')::numeric), 0) AS value,
       sum(NULLIF(to_jsonb(q)->>'distinct_values', '')::numeric) AS numerator,
       sum(NULLIF(to_jsonb(q)->>'total_rows', '')::numeric) AS denominator,
       COALESCE(jsonb_agg(to_jsonb(q)), '[]'::jsonb) AS details
FROM quality.v_clean_uniqueness_s1_consumption_id_adr AS q
UNION ALL
SELECT 'coherence.key'::text AS metric_key, 'clean.population_paris'::text AS object_key,
       sum(NULLIF(to_jsonb(q)->>'distinct_values', '')::numeric) / NULLIF(sum(NULLIF(to_jsonb(q)->>'total_rows', '')::numeric), 0) AS value,
       sum(NULLIF(to_jsonb(q)->>'distinct_values', '')::numeric) AS numerator,
       sum(NULLIF(to_jsonb(q)->>'total_rows', '')::numeric) AS denominator,
       COALESCE(jsonb_agg(to_jsonb(q)), '[]'::jsonb) AS details
FROM quality.v_clean_uniqueness_s1_population_id_personne AS q
UNION ALL
SELECT 'coherence.key'::text AS metric_key, 'clean.consommation_evry'::text AS object_key,
       sum(NULLIF(to_jsonb(q)->>'distinct_values', '')::numeric) / NULLIF(sum(NULLIF(to_jsonb(q)->>'total_rows', '')::numeric), 0) AS value,
       sum(NULLIF(to_jsonb(q)->>'distinct_values', '')::numeric) AS numerator,
       sum(NULLIF(to_jsonb(q)->>'total_rows', '')::numeric) AS denominator,
       COALESCE(jsonb_agg(to_jsonb(q)), '[]'::jsonb) AS details
FROM quality.v_clean_uniqueness_s2_consumption_id_adr AS q
UNION ALL
SELECT 'coherence.key'::text AS metric_key, 'clean.population_evry'::text AS object_key,
       sum(NULLIF(to_jsonb(q)->>'distinct_values', '')::numeric) / NULLIF(sum(NULLIF(to_jsonb(q)->>'total_rows', '')::numeric), 0) AS value,
       sum(NULLIF(to_jsonb(q)->>'distinct_values', '')::numeric) AS numerator,
       sum(NULLIF(to_jsonb(q)->>'total_rows', '')::numeric) AS denominator,
       COALESCE(jsonb_agg(to_jsonb(q)), '[]'::jsonb) AS details
FROM quality.v_clean_uniqueness_s2_population_id_personne AS q
UNION ALL
SELECT 'coherence.key'::text AS metric_key, 'clean.csp'::text AS object_key,
       sum(NULLIF(to_jsonb(q)->>'distinct_values', '')::numeric) / NULLIF(sum(NULLIF(to_jsonb(q)->>'total_rows', '')::numeric), 0) AS value,
       sum(NULLIF(to_jsonb(q)->>'distinct_values', '')::numeric) AS numerator,
       sum(NULLIF(to_jsonb(q)->>'total_rows', '')::numeric) AS denominator,
       COALESCE(jsonb_agg(to_jsonb(q)), '[]'::jsonb) AS details
FROM quality.v_clean_uniqueness_s3_csp_id_csp AS q
UNION ALL
SELECT 'coherence.key'::text AS metric_key, 'clean.iris'::text AS object_key,
       sum(NULLIF(to_jsonb(q)->>'distinct_values', '')::numeric) / NULLIF(sum(NULLIF(to_jsonb(q)->>'total_rows', '')::numeric), 0) AS value,
       sum(NULLIF(to_jsonb(q)->>'distinct_values', '')::numeric) AS numerator,
       sum(NULLIF(to_jsonb(q)->>'total_rows', '')::numeric) AS denominator,
       COALESCE(jsonb_agg(to_jsonb(q)), '[]'::jsonb) AS details
FROM quality.v_clean_uniqueness_s4_iris_composite AS q
UNION ALL
SELECT 'accuracy.postal_city'::text AS metric_key, 'clean.consommation_paris'::text AS object_key,
       sum(NULLIF(to_jsonb(q)->>'accurate_values', '')::numeric) / NULLIF(sum(NULLIF(to_jsonb(q)->>'total_rows', '')::numeric), 0) AS value,
       sum(NULLIF(to_jsonb(q)->>'accurate_values', '')::numeric) AS numerator,
       sum(NULLIF(to_jsonb(q)->>'total_rows', '')::numeric) AS denominator,
       COALESCE(jsonb_agg(to_jsonb(q)), '[]'::jsonb) AS details
FROM quality.v_accuracy_s1_postal_city_clean AS q
UNION ALL
SELECT 'accuracy.postal_city'::text AS metric_key, 'clean.consommation_evry'::text AS object_key,
       sum(NULLIF(to_jsonb(q)->>'accurate_values', '')::numeric) / NULLIF(sum(NULLIF(to_jsonb(q)->>'total_rows', '')::numeric), 0) AS value,
       sum(NULLIF(to_jsonb(q)->>'accurate_values', '')::numeric) AS numerator,
       sum(NULLIF(to_jsonb(q)->>'total_rows', '')::numeric) AS denominator,
       COALESCE(jsonb_agg(to_jsonb(q)), '[]'::jsonb) AS details
FROM quality.v_accuracy_s2_postal_city_clean AS q;
