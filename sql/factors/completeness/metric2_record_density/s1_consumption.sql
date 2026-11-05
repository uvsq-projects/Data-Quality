CREATE SCHEMA IF NOT EXISTS quality;

CREATE OR REPLACE VIEW quality.v_density_s1_consumption AS
SELECT
    "ID_Adr" AS row_identifier,

    (
        (NULLIF(TRIM("N"), '') IS NOT NULL)::integer
        + (NULLIF(TRIM("Nom_Rue"), '') IS NOT NULL)::integer
        + (NULLIF(TRIM("Code_Postal"), '') IS NOT NULL)::integer
        + (NULLIF(TRIM("NB_KW_Jour"), '') IS NOT NULL)::integer
    ) AS non_null_attributes,

    4 AS total_attributes,

    (
        (
            (NULLIF(TRIM("N"), '') IS NOT NULL)::integer
            + (NULLIF(TRIM("Nom_Rue"), '') IS NOT NULL)::integer
            + (NULLIF(TRIM("Code_Postal"), '') IS NOT NULL)::integer
            + (NULLIF(TRIM("NB_KW_Jour"), '') IS NOT NULL)::integer
        )::numeric / 4
    ) AS record_density

FROM raw.consommation_paris;