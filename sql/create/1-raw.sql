CREATE SCHEMA IF NOT EXISTS raw;

CREATE TABLE IF NOT EXISTS raw.consommation_paris (
    "ID_Adr" text,
    "N" text,
    "Nom_Rue" text,
    "Code_Postal" text,
    "NB_KW_Jour" text
);

CREATE TABLE IF NOT EXISTS raw.population_paris (
    "ID_Personne" text,
    "Nom" text,
    "Prénom" text,
    "Adresse" text,
    "CSP" text
);

CREATE TABLE IF NOT EXISTS raw.consommation_evry (
    "ID_Adr" text,
    "N" text,
    "Nom_Rue" text,
    "Code_Postal" text,
    "NB_KW_Jour" text
);

CREATE TABLE IF NOT EXISTS raw.population_evry (
    "ID_Personne" text,
    "Nom" text,
    "Prénom" text,
    "Adresse" text,
    "CSP" text
);

CREATE TABLE IF NOT EXISTS raw.csp (
    "ID_CSP" text,
    "Desc" text,
    "Salair_Moyen" text,
    "Salaire_Min" text,
    "Salaire_Max" text
);

CREATE TABLE IF NOT EXISTS raw.iris (
    "ID_Rue" text,
    "ID_Ville" text,
    "ID_IRIS" text
);

TRUNCATE TABLE
    raw.consommation_paris,
    raw.population_paris,
    raw.consommation_evry,
    raw.population_evry,
    raw.csp,
    raw.iris;