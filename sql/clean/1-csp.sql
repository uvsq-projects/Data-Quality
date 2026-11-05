TRUNCATE TABLE clean.csp CASCADE;

INSERT INTO clean.csp (
    id_csp,
    description,
    salaire_moyen,
    salaire_min,
    salaire_max
)
VALUES (0, 'Inconnue', NULL, NULL, NULL);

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
    CASE
        WHEN id_csp = 6 AND salaire_moyen IS NULL THEN 24700
        ELSE salaire_moyen
    END,
    salaire_min,
    salaire_max
FROM stage.csp
WHERE id_csp IS NOT NULL AND (salaire_min IS NULL OR salaire_max IS NULL OR salaire_min <= salaire_max)
ON CONFLICT (id_csp) DO UPDATE SET
    description = EXCLUDED.description,
    salaire_moyen = EXCLUDED.salaire_moyen,
    salaire_min = EXCLUDED.salaire_min,
    salaire_max = EXCLUDED.salaire_max;
