CREATE SCHEMA IF NOT EXISTS quality_meta;

CREATE TABLE IF NOT EXISTS quality_meta.quality_factor (
    factor_key text PRIMARY KEY
        CHECK (factor_key IN ('completeness', 'coherence', 'accuracy', 'freshness')),
    factor_name text NOT NULL,
    description text NOT NULL
);

CREATE TABLE IF NOT EXISTS quality_meta.quality_metric (
    metric_key text PRIMARY KEY,
    factor_key text NOT NULL
        REFERENCES quality_meta.quality_factor (factor_key),
    metric_name text NOT NULL,
    description text NOT NULL,
    formula text NOT NULL,
    unit text NOT NULL,
    scoring_enabled boolean NOT NULL DEFAULT true
);

CREATE TABLE IF NOT EXISTS quality_meta.quality_object (
    object_key text PRIMARY KEY,
    comparison_key text NOT NULL,
    object_name text NOT NULL,
    object_type text NOT NULL
        CHECK (object_type IN ('table', 'relationship', 'diagnostic')),
    data_layer text NOT NULL
        CHECK (data_layer IN ('raw', 'stage', 'clean', 'target', 'cross_source', 'diagnostic')),
    schema_name text,
    relation_name text,
    description text NOT NULL
);

CREATE TABLE IF NOT EXISTS quality_meta.cleaning_proposal (
    proposal_code text PRIMARY KEY,
    description text NOT NULL,
    transform_sql_path text NOT NULL,
    status text NOT NULL DEFAULT 'proposed'
        CHECK (status IN ('proposed', 'approved', 'rejected', 'executed'))
);

CREATE TABLE IF NOT EXISTS quality_meta.quality_measurement (
    measurement_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    run_id text NOT NULL,
    metric_key text NOT NULL
        REFERENCES quality_meta.quality_metric (metric_key),
    object_key text NOT NULL
        REFERENCES quality_meta.quality_object (object_key),
    phase text NOT NULL CHECK (phase IN ('before_clean', 'after_clean')),
    measured_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    value numeric,
    numerator numeric,
    denominator numeric,
    details jsonb NOT NULL DEFAULT '[]'::jsonb,
    UNIQUE (run_id, metric_key, object_key, phase)
);
