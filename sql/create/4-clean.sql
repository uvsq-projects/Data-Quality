CREATE SCHEMA IF NOT EXISTS clean;

DROP TABLE IF EXISTS clean.population_paris CASCADE;
DROP TABLE IF EXISTS clean.population_evry CASCADE;
DROP TABLE IF EXISTS clean.consommation_iris_paris CASCADE;
DROP TABLE IF EXISTS clean.consommation_iris_evry CASCADE;
DROP TABLE IF EXISTS clean.consommation_paris CASCADE;
DROP TABLE IF EXISTS clean.consommation_evry CASCADE;
DROP TABLE IF EXISTS clean.iris CASCADE;
DROP TABLE IF EXISTS clean.csp CASCADE;

CREATE TABLE clean.csp (
    id_csp integer PRIMARY KEY,
    description text,
    salaire_moyen numeric,
    salaire_min numeric,
    salaire_max numeric
);

CREATE TABLE clean.iris (
    id_ville text NOT NULL,
    id_rue text NOT NULL,
    id_iris text NOT NULL,
    PRIMARY KEY (id_ville, id_rue, id_iris)
);

CREATE TABLE clean.consommation_paris (
    id_adr text PRIMARY KEY,
    numero integer,
    nom_rue text,
    code_postal integer,
    nb_kw_jour numeric
);

CREATE TABLE clean.consommation_evry (
    id_adr text PRIMARY KEY,
    numero integer,
    nom_rue text,
    code_postal integer,
    nb_kw_jour numeric
);

CREATE TABLE clean.population_paris (
    id_personne text PRIMARY KEY,
    nom text,
    prenom text,
    adresse text,
    csp text,
    id_csp integer REFERENCES clean.csp (id_csp),
    id_adr text REFERENCES clean.consommation_paris (id_adr)
);

CREATE TABLE clean.population_evry (
    id_personne text PRIMARY KEY,
    nom text,
    prenom text,
    adresse text,
    id_csp integer REFERENCES clean.csp (id_csp),
    id_adr text REFERENCES clean.consommation_evry (id_adr)
);

CREATE TABLE clean.consommation_iris_paris (
    id_adr text NOT NULL REFERENCES clean.consommation_paris (id_adr),
    id_ville text NOT NULL,
    id_rue text NOT NULL,
    id_iris text NOT NULL,
    PRIMARY KEY (id_adr, id_iris),
    FOREIGN KEY (id_ville, id_rue, id_iris)
        REFERENCES clean.iris (id_ville, id_rue, id_iris)
);

CREATE TABLE clean.consommation_iris_evry (
    id_adr text NOT NULL REFERENCES clean.consommation_evry (id_adr),
    id_ville text NOT NULL,
    id_rue text NOT NULL,
    id_iris text NOT NULL,
    PRIMARY KEY (id_adr, id_iris),
    FOREIGN KEY (id_ville, id_rue, id_iris)
        REFERENCES clean.iris (id_ville, id_rue, id_iris)
);
