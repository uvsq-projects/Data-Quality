CREATE SCHEMA IF NOT EXISTS stage;


DROP TABLE IF EXISTS stage.population_paris CASCADE;
DROP TABLE IF EXISTS stage.population_evry CASCADE;
DROP TABLE IF EXISTS stage.population_consommation_candidates_paris CASCADE;
DROP TABLE IF EXISTS stage.population_consommation_candidates_evry CASCADE;
DROP TABLE IF EXISTS stage.consommation_iris_paris CASCADE;
DROP TABLE IF EXISTS stage.consommation_iris_evry CASCADE;
DROP TABLE IF EXISTS stage.consommation_paris CASCADE;
DROP TABLE IF EXISTS stage.consommation_evry CASCADE;
DROP TABLE IF EXISTS stage.iris CASCADE;
DROP TABLE IF EXISTS stage.csp CASCADE;


CREATE TABLE stage.csp (
    id_csp integer PRIMARY KEY,
    description text,
    salaire_moyen numeric,
    salaire_min numeric,
    salaire_max numeric
);


CREATE TABLE stage.iris (
    id_ville text NOT NULL,
    id_rue text NOT NULL,
    id_iris text NOT NULL,

    PRIMARY KEY (id_ville, id_rue, id_iris)
);


CREATE TABLE stage.consommation_paris (
    id_adr text PRIMARY KEY,
    numero integer,
    nom_rue text,
    code_postal integer,
    nb_kw_jour numeric
);


CREATE TABLE stage.consommation_evry (
    id_adr text PRIMARY KEY,
    numero integer,
    nom_rue text,
    code_postal integer,
    nb_kw_jour numeric
);


CREATE TABLE stage.population_paris (
    id_personne text PRIMARY KEY,
    nom text,
    prenom text,
    adresse text,
    csp text,
    id_csp integer,
    id_adr text,

    CONSTRAINT fk_population_paris_csp
        FOREIGN KEY (id_csp)
        REFERENCES stage.csp (id_csp),

    CONSTRAINT fk_population_paris_consommation
        FOREIGN KEY (id_adr)
        REFERENCES stage.consommation_paris (id_adr)
);


CREATE TABLE stage.population_evry (
    id_personne text PRIMARY KEY,
    nom text,
    prenom text,
    adresse text,
    id_csp integer,
    id_adr text,

    CONSTRAINT fk_population_evry_csp
        FOREIGN KEY (id_csp)
        REFERENCES stage.csp (id_csp),

    CONSTRAINT fk_population_evry_consommation
        FOREIGN KEY (id_adr)
        REFERENCES stage.consommation_evry (id_adr)
);

CREATE TABLE stage.population_consommation_candidates_paris (
    id_personne text NOT NULL
        REFERENCES stage.population_paris (id_personne),
    id_adr text NOT NULL
        REFERENCES stage.consommation_paris (id_adr),
    PRIMARY KEY (id_personne, id_adr)
);

CREATE TABLE stage.population_consommation_candidates_evry (
    id_personne text NOT NULL
        REFERENCES stage.population_evry (id_personne),
    id_adr text NOT NULL
        REFERENCES stage.consommation_evry (id_adr),
    PRIMARY KEY (id_personne, id_adr)
);


CREATE TABLE stage.consommation_iris_paris (
    id_adr text NOT NULL,
    id_ville text NOT NULL,
    id_rue text NOT NULL,
    id_iris text NOT NULL,

    PRIMARY KEY (id_adr, id_ville, id_rue, id_iris),

    CONSTRAINT fk_iris_paris_consommation
        FOREIGN KEY (id_adr)
        REFERENCES stage.consommation_paris (id_adr),

    CONSTRAINT fk_iris_paris_rue
        FOREIGN KEY (id_ville, id_rue, id_iris)
        REFERENCES stage.iris (id_ville, id_rue, id_iris)
);


CREATE TABLE stage.consommation_iris_evry (
    id_adr text NOT NULL,
    id_ville text NOT NULL,
    id_rue text NOT NULL,
    id_iris text NOT NULL,

    PRIMARY KEY (id_adr, id_ville, id_rue, id_iris),

    CONSTRAINT fk_iris_evry_consommation
        FOREIGN KEY (id_adr)
        REFERENCES stage.consommation_evry (id_adr),

    CONSTRAINT fk_iris_evry_rue
        FOREIGN KEY (id_ville, id_rue, id_iris)
        REFERENCES stage.iris (id_ville, id_rue, id_iris)
);