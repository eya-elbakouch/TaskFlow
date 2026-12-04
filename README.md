# TaskFlow --- Application de gestion des tâches

> **Projet académique intégrant Flutter, REST, SOAP et MongoDB**\
> Réalisé par : **Eya Elbakouch et Hayet Mhemdi**\
> Établissement : **ISET Tataouine**\
> Année universitaire : **2026--2027**

------------------------------------------------------------------------

## 1. Présentation du projet

**TaskFlow** est une application de gestion des tâches qui permet à un
utilisateur de créer, consulter, modifier, supprimer, filtrer et
terminer ses tâches. L'application associe une interface multiplateforme
développée avec **Flutter**, un backend **REST avec Spring Boot**, un
service **SOAP avec JAX-WS**, et une base de données **MongoDB**.

Le projet met en pratique deux modes de communication entre applications
:

-   **REST/JSON** pour les opérations principales de gestion des tâches
    et l'authentification.
-   **SOAP/XML** pour les opérations de planification et de calcul liées
    aux échéances.

L'application Flutter joue le rôle du client : elle communique avec le
backend REST et appelle également le service SOAP.

## 2. Objectifs pédagogiques

### Partie SOA

-   Concevoir et exposer un service Web SOAP en Java avec JAX-WS.
-   Déployer le service sur GlassFish 5.
-   Publier et consulter le contrat WSDL.
-   Appeler les opérations SOAP depuis un client Flutter.
-   Tester les opérations SOAP avec SoapUI.

### Partie Flutter

-   Développer une interface multiplateforme avec Flutter et Dart.
-   Organiser l'application en écrans et services.
-   Consommer des API REST qui échangent des données JSON.
-   Envoyer une requête SOAP contenant un message XML et exploiter la
    réponse.
-   Gérer les données de session nécessaires à l'authentification.

## 3. Fonctionnalités principales

-   Inscription et connexion.
-   Affichage de la liste des tâches.
-   Ajout d'une tâche.
-   Modification d'une tâche.
-   Suppression d'une tâche.
-   Filtrage des tâches selon leur statut ou leur priorité.
-   Marquage d'une tâche comme terminée.
-   Calcul du nombre de jours restants avant une échéance.
-   Évaluation du niveau d'urgence d'une tâche selon sa priorité et sa
    date d'échéance.

> Les fonctionnalités visibles dépendent de la version du code
> effectivement installée et exécutée. Les captures d'écran de ce
> document doivent être remplacées par celles de la version finale
> présentée.

## 4. Architecture générale

``` text
                         UTILISATEUR
                              |
                              v
                    APPLICATION FLUTTER
                       (Android / Web)
                         /          \
                        /            \
                 REST / JSON       SOAP / XML
                      /                \
                     v                  v
             BACKEND SPRING BOOT    SERVICE JAX-WS
                  Port 8081          GLASSFISH 5
                     |               Port 8080
                     |                  |
                     v                  v
                MONGODB             Réponses SOAP
              taskflow_db
```

### Rôle de chaque composant

  -----------------------------------------------------------------------
  Composant               Technologie             Responsabilité
  ----------------------- ----------------------- -----------------------
  Interface utilisateur   Flutter / Dart          Afficher les écrans et
                                                  permettre les
                                                  interactions

  API REST                Spring Boot             Authentification et
                                                  gestion des tâches

  Base de données         MongoDB                 Persister les données
                                                  de l'application

  Service SOAP            Java / JAX-WS           Fournir les calculs de
                                                  planification

  Serveur SOAP            GlassFish 5             Héberger le service
                                                  SOAP et publier son
                                                  WSDL

  Documentation REST      Swagger / OpenAPI       Consulter et tester les
                                                  endpoints REST
  -----------------------------------------------------------------------

### Deux communications distinctes

**Communication REST :**

`Flutter → HTTP/JSON → Spring Boot → MongoDB`

Flutter envoie des requêtes HTTP au backend Spring Boot. Le backend
traite les demandes, accède à MongoDB et renvoie une réponse JSON.

**Communication SOAP :**

`Flutter → HTTP avec enveloppe XML SOAP → GlassFish/JAX-WS`

Flutter construit une requête SOAP XML et l'envoie à l'endpoint du
service déployé sur GlassFish. Le service exécute l'opération demandée
et retourne une réponse SOAP XML. Flutter analyse ensuite cette réponse
pour afficher le résultat.

Le service SOAP est indépendant du backend REST : il est hébergé sur
GlassFish et appelé directement par Flutter.

## 5. Partie SOA --- Service Web SOAP

### Technologies utilisées

-   Java 8
-   JAX-WS (Java API for XML Web Services)
-   GlassFish Server Open Source Edition 5.0.1
-   SOAP
-   WSDL
-   SoapUI pour les tests

### Opérations exposées

Le service `PlanificationTache` expose les opérations suivantes :

  -----------------------------------------------------------------------
  Opération               Paramètres              Rôle
  ----------------------- ----------------------- -----------------------
  `joursRestants`         `dateEcheance`          Calculer le nombre de
                                                  jours restants avant la
                                                  date d'échéance

  `niveauUrgence`         `priorite`,             Déterminer un niveau
                          `dateEcheance`          d'urgence à partir de
                                                  la priorité et de la
                                                  date d'échéance
  -----------------------------------------------------------------------

Les paramètres exacts et les types retournés sont définis dans le WSDL
généré par le service déployé.

### Endpoint SOAP

``` text
http://localhost:8080/PlanificationTache/PlanificationTacheService
```

### Adresse du WSDL

``` text
http://localhost:8080/PlanificationTache/PlanificationTacheService?wsdl
```

Le **WSDL (Web Services Description Language)** est le contrat
descriptif du service SOAP. Il présente notamment les opérations
disponibles, leurs paramètres, les types de données, les messages
échangés et l'adresse du service. Il permet à un outil comme SoapUI de
comprendre le service et de préparer des requêtes de test.

### Emplacement du code SOAP

Dans le projet, le fichier de service est prévu ici :

``` text
service_soap/
└── src/
    └── main/
        └── java/
            └── tn/
                └── taskflow/
                    └── soap/
                        └── PlanificationTache.java
```

### Tester le service avec SoapUI

1.  Démarrer GlassFish.

2.  Ouvrir SoapUI.

3.  Créer un projet SOAP.

4.  Donner un nom au projet.

5.  Coller l'adresse du WSDL :

    `http://localhost:8080/PlanificationTache/PlanificationTacheService?wsdl`

6.  Valider la création du projet.

7.  Développer l'arborescence du service et choisir `joursRestants` ou
    `niveauUrgence`.

8.  Renseigner les paramètres demandés dans le XML généré.

9.  Cliquer sur **Submit**.

10. Examiner la réponse XML retournée par le service.


## 6. Partie Flutter --- Application cliente

### Technologies et dépendances

-   Flutter
-   Dart
-   `http` pour les appels HTTP/REST
-   `xml` pour construire ou analyser les messages XML SOAP
-   `shared_preferences` pour conserver les informations de session
    utilisées par l'application
-   `intl` pour le formatage des dates


### Fonctionnement côté Flutter

1.  L'utilisateur interagit avec l'interface.
2.  Pour les opérations de gestion des tâches, Flutter appelle les
    endpoints REST du backend Spring Boot.
3.  Le backend renvoie les données au format JSON.
4.  Flutter transforme les réponses JSON en données utilisables par
    l'interface.
5.  Pour les calculs de planification, Flutter appelle le service SOAP
    sur GlassFish.
6.  Flutter envoie une enveloppe XML SOAP, reçoit une réponse XML et en
    extrait le résultat.
7.  Le résultat est affiché à l'utilisateur.

### Captures d'écran --- Partie Flutter


#### Capture 1 --- Écran de connexion

![Écran de connexion TaskFlow](docs/captures/flutter-login.png)



#### Capture 2 --- Écran d'inscription

![Écran d'inscription TaskFlow](docs/captures/flutter-inscription.png)



#### Capture 3 --- Tableau de bord / liste des tâches

![Tableau de bord TaskFlow](docs/captures/flutter-dashboard.png)


#### Capture 4 --- Ajout ou modification d'une tâche

![Formulaire de tâche
TaskFlow](docs/captures/flutter-formulaire-tache.png)


#### Capture 5 --- Filtrage des tâches

![Filtres TaskFlow](docs/captures/flutter-filtres.png)


#### Capture 6 --- Résultat du calcul SOAP dans Flutter

![Résultat SOAP dans Flutter](docs/captures/flutter-resultat-soap.png)


## 7. Partie REST et base de données

### Backend REST

Le backend Spring Boot est lancé sur le port `8081`.

Adresse de base :

``` text
http://localhost:8081
```

Interface Swagger :

``` text
http://localhost:8081/swagger-ui/index.html
```

Les routes prévues comprennent notamment :

  -----------------------------------------------------------------------
  Méthode HTTP            Route                   Utilité
  ----------------------- ----------------------- -----------------------
  `POST`                  `/auth/register`        Inscription

  `POST`                  `/auth/login`           Connexion

  `GET`                   `/taches`               Récupérer les tâches

  `POST`                  `/taches`               Ajouter une tâche

  `PUT`                   `/taches/{id}`          Modifier une tâche

  `PATCH`                 `/taches/{id}`          Effectuer une mise à
                                                  jour partielle,
                                                  notamment terminer une
                                                  tâche

  `DELETE`                `/taches/{id}`          Supprimer une tâche
  -----------------------------------------------------------------------

Des filtres sont prévus sur la liste des tâches, par exemple :

``` text
GET /taches?statut=A_FAIRE
GET /taches?priorite=HAUTE
```

Les noms exacts des champs, les valeurs acceptées et le comportement de
chaque endpoint sont à confirmer dans les contrôleurs et modèles de la
version du backend utilisée.

### Authentification

Le backend utilise une authentification par token JWT. Après la
connexion, le client récupère un token et l'envoie dans l'en-tête des
requêtes protégées :

``` http
Authorization: Bearer VOTRE_TOKEN
```


### Documentation et test des API REST avec Swagger (OpenAPI)

**Swagger UI** est une interface Web qui permet de consulter la documentation des API REST et, lorsque les opérations sont configurées, de les tester directement depuis le navigateur. La spécification **OpenAPI** décrit les routes, les méthodes HTTP, les paramètres, les corps de requête et les réponses.

Dans TaskFlow, Swagger facilite la vérification des endpoints REST exposés par le backend Spring Boot.

**Adresse de Swagger UI :**

```text
http://localhost:8081/swagger-ui/index.html
```

#### Étapes d'utilisation

1. Démarrer le backend Spring Boot.
2. Ouvrir l'adresse Swagger UI dans le navigateur.
3. Examiner les groupes et endpoints affichés.
4. Développer l'endpoint à tester.
5. Cliquer sur **Try it out**.
6. Renseigner les paramètres ou le corps JSON requis.
7. Cliquer sur **Execute**.
8. Examiner la requête envoyée, le code de réponse HTTP et le contenu de la réponse.

#### Exemples d'endpoints à vérifier

| Méthode HTTP | Endpoint | Description |
|---|---|---|
| `POST` | `/auth/register` | Inscrire un utilisateur |
| `POST` | `/auth/login` | Authentifier un utilisateur |
| `GET` | `/taches` | Consulter les tâches |
| `POST` | `/taches` | Ajouter une tâche |
| `PUT` | `/taches/{id}` | Modifier une tâche |
| `PATCH` | `/taches/{id}` | Effectuer une mise à jour partielle |
| `DELETE` | `/taches/{id}` | Supprimer une tâche |

La liste affichée dans Swagger dépend des contrôleurs et de la configuration réellement présents dans la version exécutée du backend.

#### Authentification JWT dans Swagger

Si les endpoints nécessitent un token JWT et que le mécanisme de sécurité est déclaré dans la configuration OpenAPI :

1. Exécuter `POST /auth/login`.
2. Récupérer le token JWT retourné dans la réponse.
3. Cliquer sur **Authorize** dans Swagger UI.
4. Saisir le token dans le format demandé par la configuration de sécurité.
5. Valider, puis tester les endpoints protégés.

Si le bouton **Authorize** n'apparaît pas, cela peut signifier que le schéma de sécurité n'est pas déclaré dans la documentation Swagger. Dans ce cas, les endpoints protégés peuvent être testés avec Thunder Client ou Postman en ajoutant l'en-tête :

```http
Authorization: Bearer VOTRE_TOKEN
```

#### Capture d'écran — Swagger UI

Enregistrer une capture réelle de Swagger UI sous le nom `swagger-api.png` dans `docs/captures/`.

![Documentation et tests des API REST avec Swagger](docs/captures/swagger-api.png)


#### Différence entre REST, Swagger, SOAP et WSDL

| Élément | Rôle dans TaskFlow |
|---|---|
| REST | Style d'architecture utilisé pour les API de gestion des tâches |
| Swagger / OpenAPI | Décrire, visualiser et tester les API REST |
| SOAP | Protocole utilisé pour les opérations de planification |
| WSDL | Décrire le contrat du service SOAP |
| SoapUI | Tester les opérations SOAP |

### MongoDB

La base de données utilisée par la configuration du projet est :

``` text
taskflow_db
```

L'URI locale configurée est :

``` text
mongodb://localhost:27017/taskflow_db
```

Pour inspecter les données avec `mongosh` :

``` javascript
show dbs
use taskflow_db
show collections
```


## 8. Conclusion

TaskFlow met en œuvre une architecture qui associe une application
cliente Flutter, un backend REST, une base MongoDB et un service SOAP
déployé sur GlassFish. La partie REST prend en charge les opérations de
gestion des tâches, tandis que le service SOAP fournit des fonctions de
planification liées aux échéances.

Ce projet permet ainsi de mettre en pratique le développement d'une
application multiplateforme, la consommation d'API REST, l'intégration
d'un service Web SOAP, l'utilisation d'un contrat WSDL et la persistance
des données dans une base NoSQL.

------------------------------------------------------------------------
