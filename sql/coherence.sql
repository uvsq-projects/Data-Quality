CREATE TABLE IF NOT EXISTS Resultats_Qualite (
    Facteur TEXT,
    Table_Source TEXT,
    Attribut TEXT,
    Metrique TEXT,
    Valeur REAL,
    Commentaire TEXT
);

DELETE FROM Resultats_Qualite
WHERE Facteur = 'Coherence';

-- Cohérence des salaires
INSERT INTO Resultats_Qualite
SELECT
    'Coherence',
    'CSP',
    'Salaire_Min / Salair_Moyen / Salaire_Max',
    'Taux de coherence (%)',
    SUM(
        CASE
            WHEN Salair_Moyen IS NOT NULL
             AND TRIM(Salair_Moyen) <> ''
             AND CAST(REPLACE(Salaire_Min, ',', '.') AS REAL)
                 <= CAST(REPLACE(Salair_Moyen, ',', '.') AS REAL)
             AND CAST(REPLACE(Salair_Moyen, ',', '.') AS REAL)
                 <= CAST(REPLACE(Salaire_Max, ',', '.') AS REAL)
            THEN 1
            ELSE 0
        END
    ) * 100.0 / COUNT(*),
    'Salaire_Min <= Salaire_Moyen <= Salaire_Max'
FROM CSP;

-- Pourcentage des consommations d'Evry rattachées à un IRIS
INSERT INTO Resultats_Qualite
SELECT
    'Coherence',
    'Mapping_IRIS_Evry',
    'ID_IRIS',
    'Taux de mapping (%)',
    SUM(
        CASE
            WHEN ID_IRIS IS NOT NULL
            THEN 1
            ELSE 0
        END
    ) * 100.0 / COUNT(*),
    'Consommations correctement rattachees a un IRIS'
FROM Mapping_IRIS_Evry;

-- Pourcentage des CSP Paris qui trouvent une correspondance
INSERT INTO Resultats_Qualite
SELECT
    'Coherence',
    'Mapping_CSP_Paris',
    'ID_CSP',
    'Taux de mapping (%)',
    SUM(
        CASE
            WHEN ID_CSP IS NOT NULL
            THEN 1
            ELSE 0
        END
    ) * 100.0 / COUNT(*),
    'Population Paris rattachee au referentiel CSP'
FROM Mapping_CSP_Paris;
