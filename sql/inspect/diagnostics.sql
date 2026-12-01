SELECT * FROM quality.v_scale_difference_s1_vs_s2_consumption;
SELECT * FROM quality.v_duplicate_detection;
SELECT * FROM quality.v_cross_source_person_candidates;
SELECT * FROM quality.v_person_match_review ORDER BY source_a, person_id_a;
SELECT * FROM quality.v_person_match_review_counts ORDER BY match_status;
SELECT * FROM quality.v_before_after_quality;
SELECT m.run_id, m.phase, m.measured_at, f.factor_name, q.metric_name, o.object_name,
       m.value, m.numerator, m.denominator, m.details
FROM quality_meta.quality_measurement AS m
JOIN quality_meta.quality_metric AS q USING (metric_key)
JOIN quality_meta.quality_factor AS f USING (factor_key)
JOIN quality_meta.quality_object AS o USING (object_key)
ORDER BY m.measured_at, m.phase, f.factor_key, q.metric_key;
