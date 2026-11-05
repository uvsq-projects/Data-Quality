CREATE SCHEMA IF NOT EXISTS target;

DROP TABLE IF EXISTS target.consommation_csp CASCADE;
DROP TABLE IF EXISTS target.consommation_iris_evry CASCADE;
DROP TABLE IF EXISTS target.consommation_iris_paris CASCADE;

-- T1: annual average consumption by IRIS for Paris.
CREATE TABLE target.consommation_iris_paris (
    id_iris text PRIMARY KEY,
    conso_moyenne_annuelle numeric NOT NULL
);

INSERT INTO target.consommation_iris_paris (
    id_iris,
    conso_moyenne_annuelle
)
SELECT
    LOWER(TRIM(m.id_iris)) AS id_iris,
    AVG(c.nb_kw_jour) * 365
FROM clean.consommation_iris_paris AS m
JOIN clean.consommation_paris AS c
    ON c.id_adr = m.id_adr
WHERE c.nb_kw_jour IS NOT NULL
GROUP BY LOWER(TRIM(m.id_iris));

-- T2: annual average consumption by IRIS for Évry-Courcouronnes.
CREATE TABLE target.consommation_iris_evry (
    id_iris text PRIMARY KEY,
    conso_moyenne_annuelle numeric NOT NULL
);

INSERT INTO target.consommation_iris_evry (
    id_iris,
    conso_moyenne_annuelle
)
SELECT
    LOWER(TRIM(m.id_iris)) AS id_iris,
    AVG(c.nb_kw_jour) * 365
FROM clean.consommation_iris_evry AS m
JOIN clean.consommation_evry AS c
    ON c.id_adr = m.id_adr
WHERE c.nb_kw_jour IS NOT NULL
GROUP BY LOWER(TRIM(m.id_iris));

-- T3: annual average consumption and average salary by CSP.
CREATE TABLE target.consommation_csp (
    id_csp integer PRIMARY KEY REFERENCES clean.csp (id_csp),
    conso_moyenne_annuelle numeric NOT NULL,
    salaire_moyen numeric
);

INSERT INTO target.consommation_csp (
    id_csp,
    conso_moyenne_annuelle,
    salaire_moyen
)
SELECT
    p.id_csp,
    AVG(c.nb_kw_jour) * 365,
    MAX(s.salaire_moyen)
FROM (
    SELECT id_csp, id_adr
    FROM clean.population_paris
    WHERE id_adr IS NOT NULL
    UNION ALL
    SELECT id_csp, id_adr
    FROM clean.population_evry
    WHERE id_adr IS NOT NULL
) AS p
JOIN (
    SELECT id_adr, nb_kw_jour
    FROM clean.consommation_paris
    UNION ALL
    SELECT id_adr, nb_kw_jour
    FROM clean.consommation_evry
) AS c
    ON c.id_adr = p.id_adr
JOIN clean.csp AS s
    ON s.id_csp = p.id_csp
WHERE c.nb_kw_jour IS NOT NULL
GROUP BY p.id_csp;
