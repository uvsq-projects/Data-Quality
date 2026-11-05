TRUNCATE TABLE
    clean.consommation_iris_paris,
    clean.consommation_iris_evry;

INSERT INTO clean.consommation_iris_paris (
    id_adr,
    id_ville,
    id_rue,
    id_iris
)
SELECT DISTINCT
    c.id_adr,
    i.id_ville,
    i.id_rue,
    i.id_iris
FROM clean.consommation_paris AS c
JOIN clean.iris AS i
    ON i.id_ville = 'paris'
   AND c.nom_rue = i.id_rue;

INSERT INTO clean.consommation_iris_evry (
    id_adr,
    id_ville,
    id_rue,
    id_iris
)
SELECT DISTINCT
    c.id_adr,
    i.id_ville,
    i.id_rue,
    i.id_iris
FROM clean.consommation_evry AS c
JOIN clean.iris AS i
    ON i.id_ville = 'evry courcouronnes'
   AND c.nom_rue = i.id_rue;
