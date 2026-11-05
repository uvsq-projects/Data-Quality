CREATE TABLE IF NOT EXISTS Resultats_Qualite (
    Facteur TEXT,
    Table_Source TEXT,
    Attribut TEXT,
    Metrique TEXT,
    Valeur REAL,
    Commentaire TEXT
);

DELETE FROM Resultats_Qualite
WHERE Facteur = 'Homogeneite';

-- Correspondance des rues après normalisation
INSERT INTO Resultats_Qualite
SELECT
    'Homogeneite',
    'Consommation_Evry / IRIS',
    'Nom_Rue',
    'Taux de correspondance (%)',
    SUM(
        CASE
            WHEN ID_IRIS IS NOT NULL
            THEN 1
            ELSE 0
        END
    ) * 100.0 / COUNT(*),
    'Correspondance des noms de rues apres normalisation'
FROM Mapping_IRIS_Evry;

-- Paris
INSERT INTO Resultats_Qualite
SELECT
    'Homogeneite',
    'Consommation_Paris / IRIS',
    'Nom_Rue',
    'Taux de correspondance (%)',
    SUM(
        CASE
            WHEN ID_IRIS IS NOT NULL
            THEN 1
            ELSE 0
        END
    ) * 100.0 / COUNT(*),
    'Correspondance des noms de rues avec le referentiel IRIS'
FROM Mapping_IRIS_Paris;
