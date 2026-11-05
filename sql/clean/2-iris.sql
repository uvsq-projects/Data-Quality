TRUNCATE TABLE clean.iris CASCADE;

INSERT INTO clean.iris (
    id_ville,
    id_rue,
    id_iris
)
SELECT DISTINCT
    NULLIF(TRIM(id_ville), ''),
    NULLIF(TRIM(id_rue), ''),
    NULLIF(TRIM(id_iris), '')
FROM stage.iris
WHERE NULLIF(TRIM(id_ville), '') IS NOT NULL
  AND NULLIF(TRIM(id_rue), '') IS NOT NULL
  AND NULLIF(TRIM(id_iris), '') IS NOT NULL;
