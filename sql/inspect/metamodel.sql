SELECT factor_key, factor_name, description
FROM quality_meta.quality_factor
ORDER BY factor_key;

SELECT metric_key, factor_key, metric_name, description,
       formula, unit, scoring_enabled
FROM quality_meta.quality_metric
ORDER BY factor_key, metric_key;

SELECT object_key, comparison_key, object_name, object_type, data_layer,
       schema_name, relation_name, description
FROM quality_meta.quality_object
ORDER BY data_layer, object_key;

SELECT proposal_code, description, transform_sql_path, status
FROM quality_meta.cleaning_proposal
ORDER BY status, proposal_code;

SELECT m.measurement_id, m.run_id, m.phase, m.measured_at,
       f.factor_name, q.metric_key, q.metric_name,
       o.object_key, o.object_name, m.value, m.numerator,
       m.denominator, m.details
FROM quality_meta.quality_measurement AS m
JOIN quality_meta.quality_metric AS q
  ON q.metric_key = m.metric_key
JOIN quality_meta.quality_factor AS f
  ON f.factor_key = q.factor_key
JOIN quality_meta.quality_object AS o
  ON o.object_key = m.object_key
ORDER BY m.run_id, m.phase, f.factor_key, q.metric_key, o.object_key;

SELECT b.run_id, metric.metric_key, metric.metric_name,
       bo.comparison_key,
       b.value AS before_value,
       a.value AS after_value,
       b.numerator AS before_numerator,
       b.denominator AS before_denominator,
       a.numerator AS after_numerator,
       a.denominator AS after_denominator
FROM quality_meta.quality_measurement AS b
JOIN quality_meta.quality_metric AS metric
  ON metric.metric_key = b.metric_key
JOIN quality_meta.quality_object AS bo
  ON bo.object_key = b.object_key
LEFT JOIN quality_meta.quality_object AS ao
  ON ao.comparison_key = bo.comparison_key
 AND ao.data_layer = 'clean'
LEFT JOIN quality_meta.quality_measurement AS a
  ON a.run_id = b.run_id
 AND a.metric_key = b.metric_key
 AND a.object_key = ao.object_key
 AND a.phase = 'after_clean'
WHERE b.phase = 'before_clean'
  AND bo.data_layer = 'raw'
ORDER BY b.run_id, metric.metric_key, bo.comparison_key;

SELECT run_id, phase, COUNT(*) AS measurement_count,
       COUNT(*) FILTER (WHERE value IS NOT NULL) AS numeric_measure_count
FROM quality_meta.quality_measurement
GROUP BY run_id, phase
ORDER BY run_id, phase;
