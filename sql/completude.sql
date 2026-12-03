CREATE TABLE IF NOT EXISTS Resultats_Qualite (
    Facteur TEXT,
    Table_Source TEXT,
    Attribut TEXT,
    Metrique TEXT,
    Valeur REAL,
    Commentaire TEXT
);

DELETE FROM Resultats_Qualite
WHERE Facteur = 'Completude';

INSERT INTO Resultats_Qualite
SELECT
    'Completude',
    'Consommation_Evry',
    'NB_KW_Jour',
    'Taux de completude (%)',
    SUM(
        CASE
            WHEN NB_KW_Jour IS NOT NULL
             AND TRIM(NB_KW_Jour) <> ''
            THEN 1
            ELSE 0
        END
    ) * 100.0 / COUNT(*),
    'Pourcentage de consommations renseignees'
FROM Consommation_Evry;

INSERT INTO Resultats_Qualite
SELECT
    'Completude',
    'Population_Evry',
    'Adresse',
    'Taux de completude (%)',
    SUM(
        CASE
            WHEN Adresse IS NOT NULL
             AND TRIM(Adresse) <> ''
            THEN 1
            ELSE 0
        END
    ) * 100.0 / COUNT(*),
    'Pourcentage d adresses renseignees'
FROM Population_Evry;

INSERT INTO Resultats_Qualite
SELECT
    'Completude',
    'CSP',
    'Salair_Moyen',
    'Taux de completude (%)',
    SUM(
        CASE
            WHEN Salair_Moyen IS NOT NULL
             AND TRIM(Salair_Moyen) <> ''
            THEN 1
            ELSE 0
        END
    ) * 100.0 / COUNT(*),
    'Pourcentage de salaires moyens renseignes'
FROM CSP;
