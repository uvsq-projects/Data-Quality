INSERT INTO quality_meta.quality_factor (factor_key, factor_name, description) VALUES
    ('completeness', 'Complétude', 'Présence des attributs, clés et liens requis.'),
    ('coherence', 'Cohérence', 'Conformité de format, validité numérique, intégrité et unicité.'),
    ('accuracy', 'Exactitude', 'Conformité à un benchmark et diagnostics de rapprochement.'),
    ('freshness', 'Fraîcheur', 'Délai entre mise à jour métier et mesure, non scoré faute de dates fiables.')
ON CONFLICT (factor_key) DO UPDATE SET factor_name=EXCLUDED.factor_name, description=EXCLUDED.description;

INSERT INTO quality_meta.quality_object (object_key, comparison_key, object_name, object_type, data_layer, schema_name, relation_name, description) VALUES
    ('clean.consommation_evry', 'consommation_evry', 'clean.consommation_evry', 'table', 'clean', 'clean', 'consommation_evry', 'Objet de données clean.consommation_evry.'),
    ('clean.consommation_paris', 'consommation_paris', 'clean.consommation_paris', 'table', 'clean', 'clean', 'consommation_paris', 'Objet de données clean.consommation_paris.'),
    ('clean.csp', 'csp', 'clean.csp', 'table', 'clean', 'clean', 'csp', 'Objet de données clean.csp.'),
    ('clean.iris', 'iris', 'clean.iris', 'table', 'clean', 'clean', 'iris', 'Objet de données clean.iris.'),
    ('clean.population_evry', 'population_evry', 'clean.population_evry', 'table', 'clean', 'clean', 'population_evry', 'Objet de données clean.population_evry.'),
    ('clean.population_paris', 'population_paris', 'clean.population_paris', 'table', 'clean', 'clean', 'population_paris', 'Objet de données clean.population_paris.'),
    ('clean.population_resolved', 'population_resolved', 'Population résolue', 'table', 'clean', 'clean', 'population_resolved', 'Population dédoublonnée pour les agrégats CSP.'),
    ('diagnostic.cross_source_person_candidates', 'cross_source_person_candidates', 'Candidats de rapprochement inter-source', 'diagnostic', 'cross_source', 'quality', 'v_cross_source_person_candidates', 'Paires candidates de personnes entre S1 et S2.'),
    ('diagnostic.exact_duplicates', 'exact_duplicates', 'Audit des doublons exacts', 'diagnostic', 'diagnostic', 'quality', 'v_duplicate_detection', 'Détection des lignes exactes en double par source.'),
    ('diagnostic.person_match_review', 'person_match_review', 'Décisions de rapprochement inter-source', 'diagnostic', 'cross_source', 'quality', 'v_person_match_review', 'Décisions retenues sur les paires candidates.'),
    ('raw.consommation_evry', 'consommation_evry', 'raw.consommation_evry', 'table', 'raw', 'raw', 'consommation_evry', 'Objet de données raw.consommation_evry.'),
    ('raw.consommation_paris', 'consommation_paris', 'raw.consommation_paris', 'table', 'raw', 'raw', 'consommation_paris', 'Objet de données raw.consommation_paris.'),
    ('raw.csp', 'csp', 'raw.csp', 'table', 'raw', 'raw', 'csp', 'Objet de données raw.csp.'),
    ('raw.iris', 'iris', 'raw.iris', 'table', 'raw', 'raw', 'iris', 'Objet de données raw.iris.'),
    ('raw.population_evry', 'population_evry', 'raw.population_evry', 'table', 'raw', 'raw', 'population_evry', 'Objet de données raw.population_evry.'),
    ('raw.population_paris', 'population_paris', 'raw.population_paris', 'table', 'raw', 'raw', 'population_paris', 'Objet de données raw.population_paris.'),
    ('relation.clean.consumption_iris.s1', 'relation.consumption_iris.s1', 'clean consumption iris S1', 'relationship', 'clean', 'quality', 'v_clean_relation_consumption_iris_s1', 'Lien consumption vers iris S1 sur la couche clean.'),
    ('relation.clean.consumption_iris.s2', 'relation.consumption_iris.s2', 'clean consumption iris S2', 'relationship', 'clean', 'quality', 'v_clean_relation_consumption_iris_s2', 'Lien consumption vers iris S2 sur la couche clean.'),
    ('relation.clean.population_consumption.s1', 'relation.population_consumption.s1', 'clean population consumption S1', 'relationship', 'clean', 'quality', 'v_clean_relation_population_consumption_s1', 'Lien population vers consumption S1 sur la couche clean.'),
    ('relation.clean.population_consumption.s2', 'relation.population_consumption.s2', 'clean population consumption S2', 'relationship', 'clean', 'quality', 'v_clean_relation_population_consumption_s2', 'Lien population vers consumption S2 sur la couche clean.'),
    ('relation.raw.consumption_iris.s1', 'relation.consumption_iris.s1', 'raw consumption iris S1', 'relationship', 'raw', 'quality', 'v_relation_consumption_iris_s1', 'Lien consumption vers iris S1 sur la couche raw.'),
    ('relation.raw.consumption_iris.s2', 'relation.consumption_iris.s2', 'raw consumption iris S2', 'relationship', 'raw', 'quality', 'v_relation_consumption_iris_s2', 'Lien consumption vers iris S2 sur la couche raw.'),
    ('relation.raw.population_consumption.s1', 'relation.population_consumption.s1', 'raw population consumption S1', 'relationship', 'raw', 'quality', 'v_relation_population_consumption_s1', 'Lien population vers consumption S1 sur la couche raw.'),
    ('relation.raw.population_consumption.s2', 'relation.population_consumption.s2', 'raw population consumption S2', 'relationship', 'raw', 'quality', 'v_relation_population_consumption_s2', 'Lien population vers consumption S2 sur la couche raw.'),
    ('stage.consommation_evry', 'consommation_evry', 'Consommation Évry', 'table', 'stage', 'stage', 'consommation_evry', 'Consommation S2 typée.'),
    ('stage.consommation_paris', 'consommation_paris', 'Consommation Paris', 'table', 'stage', 'stage', 'consommation_paris', 'Consommation S1 typée.'),
    ('stage.csp', 'csp', 'Catégories CSP', 'table', 'stage', 'stage', 'csp', 'Catégories socio-professionnelles typées.'),
    ('stage.iris', 'iris', 'Correspondances IRIS', 'table', 'stage', 'stage', 'iris', 'Rues, villes et IRIS typés.'),
    ('stage.population_evry', 'population_evry', 'Population Évry', 'table', 'stage', 'stage', 'population_evry', 'Population S2 typée.'),
    ('stage.population_paris', 'population_paris', 'Population Paris', 'table', 'stage', 'stage', 'population_paris', 'Population S1 typée.'),
    ('target.consommation_csp', 'consommation_csp', 'Cible consommation CSP', 'table', 'target', 'target', 'consommation_csp', 'Agrégat annuel par CSP.'),
    ('target.consommation_iris_evry', 'consommation_iris_evry', 'Cible consommation IRIS Évry', 'table', 'target', 'target', 'consommation_iris_evry', 'Agrégat annuel par IRIS Évry.'),
    ('target.consommation_iris_paris', 'consommation_iris_paris', 'Cible consommation IRIS Paris', 'table', 'target', 'target', 'consommation_iris_paris', 'Agrégat annuel par IRIS Paris.')
ON CONFLICT (object_key) DO UPDATE SET comparison_key=EXCLUDED.comparison_key, object_name=EXCLUDED.object_name, object_type=EXCLUDED.object_type, data_layer=EXCLUDED.data_layer, schema_name=EXCLUDED.schema_name, relation_name=EXCLUDED.relation_name, description=EXCLUDED.description;

INSERT INTO quality_meta.quality_metric (metric_key, factor_key, metric_name, description, formula, unit, scoring_enabled) VALUES
    ('completeness.attribute', 'completeness', 'Complétude des attributs', 'Part des valeurs renseignées dans les attributs mesurés.', 'Valeurs non vides / lignes', 'proportion', TRUE),
    ('completeness.density', 'completeness', 'Densité des enregistrements', 'Part des attributs sélectionnés qui sont renseignés.', 'Attributs renseignés / attributs sélectionnés', 'proportion', TRUE),
    ('completeness.relation', 'completeness', 'Complétude relationnelle', 'Part des cellules renseignées dans l’objet mesuré.', 'Cellules renseignées / cellules possibles', 'proportion', TRUE),
    ('completeness.key', 'completeness', 'Complétude des clés', 'Part des lignes dont tous les éléments de clé sont présents.', 'Lignes avec clé complète / lignes', 'proportion', TRUE),
    ('completeness.link', 'completeness', 'Couverture des liens', 'Part des lignes source ayant une correspondance.', 'Lignes liées / lignes source', 'proportion', TRUE),
    ('coherence.format.postal_code', 'coherence', 'Format du code postal', 'Part des codes postaux respectant le format à cinq chiffres.', 'Codes conformes / lignes', 'proportion', TRUE),
    ('coherence.format.address_id.s1', 'coherence', 'Format de l’identifiant d’adresse S1', 'Part des identifiants S1 respectant le format attendu.', 'Valeurs conformes / lignes', 'proportion', TRUE),
    ('coherence.format.address_id.s2', 'coherence', 'Format de l’identifiant d’adresse S2', 'Part des identifiants S2 respectant le format numérique.', 'Valeurs conformes / lignes', 'proportion', TRUE),
    ('coherence.format.population_csp', 'coherence', 'Domaine CSP de la population S2', 'Part des codes CSP compris entre 1 et 6.', 'Valeurs conformes / lignes', 'proportion', TRUE),
    ('coherence.numeric', 'coherence', 'Validité numérique', 'Part des valeurs lisibles comme nombres.', 'Valeurs parseables / lignes', 'proportion', FALSE),
    ('coherence.integrity', 'coherence', 'Consommation positive', 'Part des consommations positives parmi les lignes testées.', 'Lignes positives / lignes testées', 'proportion', FALSE),
    ('coherence.integrity.salary_order', 'coherence', 'Ordre des salaires', 'Part des lignes satisfaisant minimum ≤ moyen ≤ maximum.', 'Lignes valides / lignes testées', 'proportion', TRUE),
    ('coherence.key', 'coherence', 'Unicité des clés', 'Part des lignes avec une clé non vide et distincte.', 'Clés distinctes non vides / lignes', 'proportion', TRUE),
    ('accuracy.postal_city', 'accuracy', 'Exactitude ciblée du code postal', 'Part des codes postaux respectant le préfixe local attendu.', 'Codes conformes au préfixe de ville / lignes', 'proportion', TRUE),
    ('coherence.exact_duplicates', 'coherence', 'Doublons de lignes exactes', 'Diagnostic du nombre de lignes excédant les tuples distincts.', 'Lignes totales moins tuples distincts', 'lignes', FALSE),
    ('accuracy.identity_candidates', 'accuracy', 'Candidats d’identité inter-source', 'Diagnostic des paires ayant le même nom et prénom normalisés.', 'Égalité des noms et prénoms normalisés', 'paires', FALSE),
    ('accuracy.identity_review', 'accuracy', 'Revue des identités candidates', 'Diagnostic des décisions de rapprochement examinées.', 'Nombre de paires examinées par statut', 'paires', FALSE)
ON CONFLICT (metric_key) DO UPDATE SET factor_key=EXCLUDED.factor_key, metric_name=EXCLUDED.metric_name, description=EXCLUDED.description, formula=EXCLUDED.formula, unit=EXCLUDED.unit, scoring_enabled=EXCLUDED.scoring_enabled;

INSERT INTO quality_meta.cleaning_proposal (proposal_code, description, transform_sql_path, status) VALUES
    ('postal-s1-750050', 'Normaliser le code postal Paris 750050 vers 75005.', 'clean/3-consumption.sql', 'executed'),
    ('postal-s2-invalid-default', 'Normaliser le code postal Évry 91000a vers 91000.', 'clean/3-consumption.sql', 'executed'),
    ('postal-s2-truncation', 'Normaliser les codes Évry 9100000 et 910000 vers 91000.', 'clean/3-consumption.sql', 'executed'),
    ('consumption-s2-median-imputation', 'Imputer les consommations S2 manquantes par la médiane S2.', 'clean/3-consumption.sql', 'executed'),
    ('consumption-s1-unit-conversion', 'Convertir la consommation S1 de Wh/jour en kWh/jour selon l’hypothèse de source.', 'clean/3-consumption.sql', 'executed'),
    ('population-s1-csp-unmapped-labels', 'Revoir les libellés S1 Etudiant et Retraitée non couverts par S3.', 'create/3-populate-stage.sql; clean/4-population.sql', 'proposed'),
    ('csp-s3-salary-imputation', 'Imputer le salaire moyen CSP 6 par la moyenne du minimum et du maximum.', 'clean/1-csp.sql', 'executed'),
    ('population-s2-2bis-address', 'Normaliser 2bis rue Voltaire pour améliorer le lien à la consommation.', 'clean/4-population.sql', 'executed'),
    ('population-cross-source-match-review', 'Conserver Paris pour Martin Claire; garder les cinq autres paires en correspondance possible.', 'clean/6-resolve-population-duplicates.sql', 'executed'),
    ('iris-s1-ambiguous-broca', 'Revoir les lignes S1 BROCA avec deux IRIS candidats.', 'clean/5-consumption-iris-mappings.sql', 'proposed'),
    ('iris-s2-unmatched-rows', 'Revoir les quatre consommations S2 sans correspondance IRIS.', 'clean/5-consumption-iris-mappings.sql', 'proposed')
ON CONFLICT (proposal_code) DO UPDATE SET description=EXCLUDED.description, transform_sql_path=EXCLUDED.transform_sql_path, status=EXCLUDED.status;
