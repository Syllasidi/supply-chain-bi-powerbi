# Pilotage de la supply chain GlobalTech — Power BI

Tableau de bord Power BI d'analyse de la supply chain d'une entreprise fictive d'importation de composants électroniques (GlobalTech), construit à partir de données hétérogènes (SQL, CSV, Excel, XML, JSON) nettoyées, transformées et modélisées avec Power Query et DAX.

**Stack :** Power BI · Power Query (langage M) · DAX · SQL

Projet académique réalisé dans le cadre du M1 MIAGE (IDMC, Université de Lorraine), sur un sujet commun à la promotion — réalisation individuelle.

## Aperçu du dashboard

![Vue globale — Tour de contrôle](images/tour_de_controle.png)
*Vue globale — Tour de contrôle : synthèse des KPI d'activité, de douane, de transport et de qualité des données.*

![Commandes & Produits](images/analyse_commande.png)
*Commandes & Produits : montants et quantités par catégorie, produits générant le plus de valeur, part des produits inconnus.*

![Fournisseurs & Fiabilité](images/fournisseurs.png)
*Fournisseurs & Fiabilité : fournisseurs principaux, score de fiabilité, SLA.*

![Douane & Coûts d'approche](images/analyse_douane.png)
*Douane & Coûts d'approche : coûts douaniers par pays d'origine, par catégorie et par produit.*

![Transport & IoT](images/transport_iot.png)
*Transport & IoT : comparaison des transporteurs selon les chocs et les conditions de transport.*

## Problème

GlobalTech est une entreprise spécialisée dans l'importation de composants électroniques depuis l'Asie vers l'Europe. Son activité repose sur une logistique internationale impliquant des volumes importants de marchandises et de données, issues de sources variées (bases de données, fichiers plats, Excel, capteurs IoT, documents XML/JSON).

Malgré la disponibilité de ces données, leur exploitation restait difficile en raison de leur hétérogénéité et de leur manque de structuration : coûts de transport et de douane mal maîtrisés, retards de livraison non anticipés, taux de casse élevé sur certains trajets sans cause identifiée. L'objectif du projet est de concevoir une solution décisionnelle transformant ces données brutes en informations exploitables, via un entrepôt de données en modèle en étoile et un tableau de bord Power BI.

## Données

Les données proviennent de plusieurs sources hétérogènes, reflétant les différentes étapes de la chaîne logistique, de la commande à la livraison :

| Source | Données exploitées | Rôle dans le projet |
|---|---|---|
| orders | order_id, order_date, customer_id, supplier_id | Table centrale des commandes |
| order_details | order_id, line_num, product_id, quantity, unit_price | Calcul des montants et quantités, analyse des produits commandés |
| products | product_id, catégorie, coût, poids | Caractéristiques produits pour les analyses par catégorie |
| fournisseurs | nom, pays, score de fiabilité, SLA | Analyse et évaluation de la performance fournisseurs |
| customs_declarations | order_id, pays d'origine, pays de destination, frais (douane, TVA), produits | Analyse des coûts douaniers et des flux internationaux |
| iot_tracking (part1/part2) | date, température, humidité, chocs, localisation | Analyse des conditions de transport et de la qualité logistique |
| exchange_rates | date, devise, taux de change | Conversion des montants en devise commune (euros) |
| tarifs_transport | transporteur, type de transport, coût/kg, délai moyen | Informations complémentaires (non intégrées au modèle principal) |

Les formats sont variés (SQL, CSV, Excel, XML, JSON), à l'image d'un contexte réaliste d'entreprise où les systèmes ne sont pas intégrés entre eux.

## Traitement (ETL)

La préparation des données a été réalisée avec Power Query, intégré à Power BI, selon une démarche ETL (Extract, Transform, Load) :

- **Extraction** : les fichiers CSV et Excel ont été importés directement ; les fichiers JSON et XML ont été transformés en tables en développant leurs structures imbriquées ; les fichiers SQL ont été traités comme des fichiers texte, avec filtrage des lignes d'instructions d'insertion pour n'extraire que les données utiles.
- **Transformation** : restructuration des données SQL en tables, renommage des champs, typage des identifiants et des dates, calcul d'un montant par ligne de commande (quantité × prix unitaire), correction des valeurs aberrantes ou non exploitables, harmonisation et fusion des deux fichiers IoT en une seule table, nettoyage et standardisation des champs texte (produits, fournisseurs), développement des structures JSON/XML en tables exploitables.
- **Choix méthodologique** : deux approches étaient possibles — exécuter les scripts SQL dans une base de données puis charger le résultat, ou transformer directement les données dans Power Query. La seconde a été retenue afin de mettre en pratique les techniques de préparation des données ; le script SQL (`sql/script_bi.sql`) documente le schéma relationnel cible mais n'a pas été exécuté dans une base pour ce pipeline.
- **Intégration** : les tables nettoyées ont été organisées pour être reliées entre elles lors de la modélisation, formant une base cohérente pour les indicateurs et le tableau de bord.

## Modélisation

Le modèle s'inspire d'une logique proche du modèle en étoile, adaptée à la structure réelle des données. La table `orders_sql` constitue le pivot central, reliant les fournisseurs, produits, lignes de commande, déclarations douanières et données IoT.

![Modèle de données](docs/modele-de-donnees.png)

**Types de tables :**

| Type | Tables | Rôle |
|---|---|---|
| Faits | orders_sql, order_details, customs_declarations, iot_tracking | Événements et mesures analysées |
| Dimensions | products, Fournisseurs, exchange_rates | Descriptif produits, fournisseurs, dates/taux |
| Isolée | Tarifs Transport | Conservée pour référence ; non reliable de manière fiable au reste du modèle (absence du type de transport dans la table IoT) |

**Relations principales :**

| Table (plusieurs) | Colonne | Table (un) | Colonne |
|---|---|---|---|
| orders_sql | supplier_id | Fournisseurs | ID Fournisseur |
| order_details | order_id | orders_sql | order_id |
| order_details | product_id | products | product_id |
| customs_declarations | order_id | orders_sql | order_id |
| customs_declarations | items.item.product_id | products | product_id |
| iot_tracking | order_id | orders_sql | order_id |
| orders_sql | order_date | exchange_rates | date |

Toutes les relations sont actives et configurées en filtrage à sens unique, pour éviter les ambiguïtés dans les calculs.

## Mesures DAX

Les indicateurs de performance couvrent l'activité et les volumes (nombre de commandes, lignes, quantités, produits, fournisseurs), la performance financière (montant des commandes, panier moyen, prix moyen unitaire, coûts douaniers), la qualité des données (montant et taux de produits inconnus), le transport (température, humidité, chocs), les fournisseurs (score de fiabilité, SLA) et les déclarations douanières.

Exemples de mesures utilisées :

```dax
Montant commandes = SUM(order_details[line_amount])
```
Somme des montants de toutes les lignes de commande, utilisée pour mesurer l'activité commerciale globale.

```dax
Panier moyen commande =
DIVIDE([Montant commandes], [Nb commandes])
```
Valeur moyenne d'une commande ; `DIVIDE` évite les erreurs de division par zéro.

```dax
Taux montant produit inconnu =
DIVIDE([Montant produit inconnu], [Montant commandes])
```
Part du montant total liée aux produits identifiés comme `PROD_UNKNOWN`, utilisée pour suivre la qualité du référentiel produit.

```dax
Coût douanier total EUR =
[Droits de douane EUR] + [TVA douane EUR]
```
Somme des droits de douane et de la TVA douanière, pour évaluer les coûts d'approche liés aux importations.

```dax
Droits de douane EUR =
SUMX(
    VALUES(customs_declarations[Attribute:id]),
    CALCULATE(MAX(customs_declarations[fees.customs_duty_eur]))
)
```
Calcul évitant le double comptage : une même déclaration douanière pouvant apparaître plusieurs fois dans `customs_declarations` à cause des lignes produits, le montant n'est retenu qu'une seule fois par déclaration.

## Dashboard

Le dashboard Power BI est organisé en cinq pages, chacune répondant à une problématique spécifique :

| Page | Objectif |
|---|---|
| Vue globale — Tour de contrôle | Synthèse des KPI principaux : activité, douane, transport, qualité des données |
| Commandes & Produits | Produits et catégories générant le plus de valeur |
| Fournisseurs & Fiabilité | Fournisseurs importants et risques liés à la fiabilité ou au SLA |
| Douane & Coûts d'approche | Coûts douaniers par pays, catégorie et produit |
| Transport & IoT | Comparaison des transporteurs selon les chocs et les conditions de transport |

## Résultats

- Montant total des commandes : **2,2 milliards d'euros**, pour un panier moyen élevé de **430 K€** — des commandes peu nombreuses mais de forte valeur.
- Répartition par catégorie : batteries (**0,57 Md€**) et connectors (**0,43 Md€**) dominent le chiffre d'affaires ; la catégorie « Unknown » reste marginale (**0,04 Md€**, taux de produits inconnus de **2,1 %**, ≈ **40 M€**), mais représente un enjeu de qualité de données non négligeable.
- Concentration fournisseurs : le fournisseur le plus important atteint près de **91 M€** de commandes, suivi de plusieurs autres autour de **80 M€**, révélant une dépendance à un nombre restreint de partenaires.
- Coût douanier total : environ **996 K€** (droits de douane **725,5 K€**, TVA douanière **270,96 K€**), soit **0,05 %** du montant total — mais concentré sur certains pays d'origine : Taïwan (**147 K€**), Japon (**140 K€**), Chine (**133 K€**).
- Transport : taux de chocs de **4,8 %**, soit environ une expédition sur vingt affectée par un incident.

Recommandations issues de l'analyse : contrôler les identifiants produit à l'intégration pour réduire le taux de produits inconnus, diversifier les fournisseurs sur les catégories principales, optimiser les pays d'origine et regrouper les flux d'importation pour réduire les coûts douaniers, sélectionner les transporteurs les plus fiables et suivre les incidents IoT, et mettre en place des seuils d'alerte de pilotage (ex. chocs > 5 %, produits inconnus > 2 %).

## Limites

Les données utilisées présentent plusieurs limites qui compliquent leur exploitation directe :

- **Hétérogénéité** : sources et formats variés (SQL, CSV, Excel, XML, JSON), nécessitant une adaptation pour chaque type de fichier.
- **Formats non tabulaires** : les fichiers SQL sont fournis sous forme d'instructions textuelles, les fichiers XML présentent une structure hiérarchique imbriquée — aucun des deux n'est directement exploitable pour l'analyse.
- **Qualité des données** : valeurs incohérentes ou aberrantes (notamment issues des capteurs), valeurs manquantes ou mal formatées, différences de types, de séparateurs et de caractères parasites.
- **Multi-devises** : l'utilisation de plusieurs devises impose une harmonisation préalable pour permettre des analyses comparables.
- **Absence de date de livraison réelle** : les données disponibles contiennent des dates de commande, des dates de déclaration douanière, des timestamps IoT et des SLA fournisseurs, mais aucune date de livraison finale réelle. Il n'est donc pas possible de calculer avec certitude un retard de livraison réel ; l'analyse des délais a été abordée indirectement à travers les SLA fournisseurs, dans la page « Fournisseurs & Fiabilité ».
- **Table Tarifs Transport isolée** : elle n'a pas pu être reliée de façon fiable au reste du modèle, faute de type de transport disponible dans la table IoT.

Ces limites définissent aussi le périmètre valide des conclusions : le dashboard permet d'évaluer la fiabilité et les délais contractuels des fournisseurs (SLA), mais pas de mesurer un retard de livraison réel faute de donnée de livraison effective.
