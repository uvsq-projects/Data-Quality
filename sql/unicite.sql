CREATE TABLE IF NOT EXISTS Resultats_Qualite (
    Facteur TEXT,
    Table_Source TEXT,
    Attribut TEXT,
    Metrique TEXT,
    Valeur REAL,
    Commentaire TEXT
);

DELETE FROM Resultats_Qualite
WHERE Facteur = 'Unicite';

INSERT INTO Resultats_Qualite
SELECT
    'Unicite',
    'Consommation_Paris',
    'ID_Adr',
    'Taux d unicite (%)',
    COUNT(DISTINCT ID_Adr) * 100.0 / COUNT(*),
    'Pourcentage d identifiants adresse uniques'
FROM Consommation_Paris;

INSERT INTO Resultats_Qualite
SELECT
    'Unicite',
    'Consommation_Evry',
    'ID_Adr',
    'Taux d unicite (%)',
    COUNT(DISTINCT ID_Adr) * 100.0 / COUNT(*),
    'Pourcentage d identifiants adresse uniques'
FROM Consommation_Evry;

INSERT INTO Resultats_Qualite
SELECT
    'Unicite',
    'Population_Paris',
    'ID_Personne',
    'Taux d unicite (%)',
    COUNT(DISTINCT ID_Personne) * 100.0 / COUNT(*),
    'Pourcentage d identifiants personne uniques'
FROM Population_Paris;

INSERT INTO Resultats_Qualite
SELECT
    'Unicite',
    'Population_Evry',
    'ID_Personne',
    'Taux d unicite (%)',
    COUNT(DISTINCT ID_Personne) * 100.0 / COUNT(*),
    'Pourcentage d identifiants personne uniques'
FROM Population_Evry;
