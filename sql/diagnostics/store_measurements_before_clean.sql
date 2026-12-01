DELETE FROM quality_meta.quality_measurement
WHERE run_id = '{{ dag_run.conf.get("pipeline_run_id", run_id) }}'
  AND phase = 'before_clean';

INSERT INTO quality_meta.quality_measurement (
    run_id, metric_key, object_key, phase, value, numerator, denominator, details
)
SELECT
    '{{ dag_run.conf.get("pipeline_run_id", run_id) }}',
    result.metric_key,
    result.object_key,
    'before_clean',
    result.value,
    result.numerator,
    result.denominator,
    result.details
FROM quality.v_metric_results AS result
JOIN quality_meta.quality_metric AS metric
  ON metric.metric_key = result.metric_key
JOIN quality_meta.quality_object AS object
  ON object.object_key = result.object_key
WHERE object.data_layer IN ('raw', 'cross_source', 'diagnostic');
