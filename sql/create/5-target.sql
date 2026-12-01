CREATE SCHEMA IF NOT EXISTS target;

DROP TABLE IF EXISTS target.consommation_csp CASCADE;
DROP TABLE IF EXISTS target.consommation_iris_evry CASCADE;
DROP TABLE IF EXISTS target.consommation_iris_paris CASCADE;

-- T1: Consommation_IRIS_Paris (ID_IRIS, Conso_moyenne_annuelle) in kWh/year
CREATE TABLE target.consommation_iris_paris (
    id_iris text PRIMARY KEY,
    conso_moyenne_annuelle numeric NOT NULL
);

INSERT INTO target.consommation_iris_paris (id_iris, conso_moyenne_annuelle)
SELECT
    LOWER(TRIM(m.id_iris)) AS id_iris,
    ROUND(AVG(c.nb_kw_jour) * 365, 2)
FROM (
    SELECT id_adr, MIN(id_iris) AS id_iris
    FROM clean.consommation_iris_paris
    GROUP BY id_adr
    HAVING COUNT(DISTINCT id_iris) = 1
) AS m
JOIN clean.consommation_paris AS c ON c.id_adr = m.id_adr
WHERE c.nb_kw_jour IS NOT NULL
GROUP BY LOWER(TRIM(m.id_iris));

-- T2: Consommation_IRIS_Evry (ID_IRIS, Conso_moyenne_annuelle) in kWh/year
CREATE TABLE target.consommation_iris_evry (
    id_iris text PRIMARY KEY,
    conso_moyenne_annuelle numeric NOT NULL
);

INSERT INTO target.consommation_iris_evry (id_iris, conso_moyenne_annuelle)
SELECT
    LOWER(TRIM(m.id_iris)) AS id_iris,
    ROUND(AVG(c.nb_kw_jour) * 365, 2)
FROM (
    SELECT id_adr, MIN(id_iris) AS id_iris
    FROM clean.consommation_iris_evry
    GROUP BY id_adr
    HAVING COUNT(DISTINCT id_iris) = 1
) AS m
JOIN clean.consommation_evry AS c ON c.id_adr = m.id_adr
WHERE c.nb_kw_jour IS NOT NULL
GROUP BY LOWER(TRIM(m.id_iris));

-- T3: Consommation_CSP (ID_CSP, Conso_moyenne_annuelle, Salaire_Moyen) in kWh/year
CREATE TABLE target.consommation_csp (
    id_csp integer PRIMARY KEY REFERENCES clean.csp (id_csp),
    conso_moyenne_annuelle numeric NOT NULL,
    salaire_moyen numeric
);

INSERT INTO target.consommation_csp (id_csp, conso_moyenne_annuelle, salaire_moyen)
SELECT
    s.id_csp,
    ROUND(AVG(combined.nb_kw_jour) * 365, 2),
    MAX(s.salaire_moyen)
FROM (
    SELECT p.id_csp, c.nb_kw_jour
    FROM clean.population_resolved AS p
    JOIN clean.consommation_paris AS c ON c.id_adr = p.id_adr
    WHERE p.source_city = 'Paris'
      AND p.id_csp IS NOT NULL AND c.nb_kw_jour IS NOT NULL
    UNION ALL
    SELECT p.id_csp, c.nb_kw_jour
    FROM clean.population_resolved AS p
    JOIN clean.consommation_evry AS c ON c.id_adr = p.id_adr
    WHERE p.source_city = 'Evry'
      AND p.id_csp IS NOT NULL AND c.nb_kw_jour IS NOT NULL
) AS combined
JOIN clean.csp AS s ON s.id_csp = combined.id_csp
GROUP BY s.id_csp;
