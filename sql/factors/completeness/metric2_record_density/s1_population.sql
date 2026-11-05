CREATE SCHEMA IF NOT EXISTS quality;

CREATE OR REPLACE VIEW quality.v_density_s1_population AS
SELECT
    "ID_Personne" AS row_identifier,

    (
        (NULLIF(TRIM("Nom"), '') IS NOT NULL)::integer
        + (NULLIF(TRIM("Prénom"), '') IS NOT NULL)::integer
        + (NULLIF(TRIM("Adresse"), '') IS NOT NULL)::integer
        + (NULLIF(TRIM("CSP"), '') IS NOT NULL)::integer
    ) AS non_null_attributes,

    4 AS total_attributes,

    (
        (
            (NULLIF(TRIM("Nom"), '') IS NOT NULL)::integer
            + (NULLIF(TRIM("Prénom"), '') IS NOT NULL)::integer
            + (NULLIF(TRIM("Adresse"), '') IS NOT NULL)::integer
            + (NULLIF(TRIM("CSP"), '') IS NOT NULL)::integer
        )::numeric / 4
    ) AS record_density

FROM raw.population_paris;