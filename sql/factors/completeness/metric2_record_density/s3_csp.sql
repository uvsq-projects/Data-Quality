CREATE SCHEMA IF NOT EXISTS quality;

CREATE OR REPLACE VIEW quality.v_density_s3_csp AS
SELECT
    "ID_CSP" AS row_identifier,

    (
        (NULLIF(TRIM("Desc"), '') IS NOT NULL)::integer
        + (NULLIF(TRIM("Salair_Moyen"), '') IS NOT NULL)::integer
        + (NULLIF(TRIM("Salaire_Min"), '') IS NOT NULL)::integer
        + (NULLIF(TRIM("Salaire_Max"), '') IS NOT NULL)::integer
    ) AS non_null_attributes,

    4 AS total_attributes,

    (
        (
            (NULLIF(TRIM("Desc"), '') IS NOT NULL)::integer
            + (NULLIF(TRIM("Salair_Moyen"), '') IS NOT NULL)::integer
            + (NULLIF(TRIM("Salaire_Min"), '') IS NOT NULL)::integer
            + (NULLIF(TRIM("Salaire_Max"), '') IS NOT NULL)::integer
        )::numeric / 4
    ) AS record_density

FROM raw.csp;