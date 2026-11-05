CREATE TABLE IF NOT EXISTS Resultats_Qualite (
    Facteur TEXT,
    Table_Source TEXT,
    Attribut TEXT,
    Metrique TEXT,
    Valeur REAL,
    Commentaire TEXT
);

DELETE FROM Resultats_Qualite
WHERE Facteur = 'Conformite';

-- Code postal : exactement 5 chiffres
INSERT INTO Resultats_Qualite
SELECT
    'Conformite',
    'Consommation_Evry',
    'Code_Postal',
    'Taux de conformite (%)',
    SUM(
        CASE
            WHEN LENGTH(Code_Postal) = 5
             AND Code_Postal GLOB '[0-9][0-9][0-9][0-9][0-9]'
            THEN 1
            ELSE 0
        END
    ) * 100.0 / COUNT(*),
    'Code postal compose exactement de 5 chiffres'
FROM Consommation_Evry;

-- Consommation valide : renseignée et >= 0
INSERT INTO Resultats_Qualite
SELECT
    'Conformite',
    'Consommation_Evry',
    'NB_KW_Jour',
    'Taux de conformite (%)',
    SUM(
        CASE
            WHEN NB_KW_Jour IS NOT NULL
             AND TRIM(NB_KW_Jour) <> ''
             AND CAST(REPLACE(NB_KW_Jour, ',', '.') AS REAL) >= 0
            THEN 1
            ELSE 0
        END
    ) * 100.0 / COUNT(*),
    'Consommation renseignee et positive'
FROM Consommation_Evry;
