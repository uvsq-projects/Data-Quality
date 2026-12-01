TRUNCATE TABLE clean.csp CASCADE;

INSERT INTO clean.csp (
    id_csp,
    description,
    salaire_moyen,
    salaire_min,
    salaire_max
)
SELECT
    id_csp,
    NULLIF(TRIM(description), ''),
    COALESCE(
        salaire_moyen,
        CASE
            WHEN salaire_min IS NOT NULL AND salaire_max IS NOT NULL
            THEN ROUND((salaire_min + salaire_max) / 2.0, 2)
        END
    ),
    salaire_min,
    salaire_max
FROM stage.csp
WHERE id_csp IS NOT NULL
  AND (salaire_min IS NULL OR salaire_max IS NULL OR salaire_min <= salaire_max)
ON CONFLICT (id_csp) DO UPDATE SET
    description = EXCLUDED.description,
    salaire_moyen = EXCLUDED.salaire_moyen,
    salaire_min = EXCLUDED.salaire_min,
    salaire_max = EXCLUDED.salaire_max;
