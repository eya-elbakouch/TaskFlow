# Guide de démarrage détaillé — TaskFlow

## A. Ordre de lancement (à respecter)
Lancer les composants dans cet ordre :
1. MongoDB
2. API Spring Boot (port 8081)
3. GlassFish 5 et déploiement SOAP (port 8080)
4. Flutter (Chrome ou Android)

Les serveurs REST et SOAP sont deux applications distinctes. L'arrêt de l'une ne doit pas arrêter l'autre.

## B. Vérifier Java et Maven
Dans CMD :
```bat
java -version
javac -version
mvn -version
```
Le projet est compilé pour Java 8. Si `java -version` affiche une autre version, sélectionner ton JDK 8 dans `JAVA_HOME` avant de lancer Maven.

## C. Démarrer le backend REST
Ouvrir CMD dans `TaskFlow\backend_rest` :
```bat
mvn clean spring-boot:run
```
Attendre le message `Started TaskFlowApplication`. Ouvrir Swagger :
`http://localhost:8081/swagger-ui.html`

Créer un compte avec `POST /auth/register`, puis appeler `POST /auth/login`. Copier le champ `token` de la réponse. Pour tester les routes `/taches`, mettre dans Postman > Authorization > Bearer Token ce jeton.

## D. Déployer le SOAP
Dans un deuxième terminal, ouvrir `TaskFlow\service_soap` :
```bat
mvn clean package
```
Dans le terminal GlassFish (ou `glassfish5\bin`) :
```bat
asadmin start-domain
asadmin deploy --force=true "CHEMIN_COMPLET\TaskFlow\service_soap\target\PlanificationTache.war"
```
Si le domaine est déjà démarré, ne relance pas `start-domain`. Vérifier le WSDL dans le navigateur :
`http://localhost:8080/PlanificationTache/PlanificationTacheService?wsdl`

Pour SoapUI : File > New SOAP Project > coller l'URL WSDL > OK. SoapUI génère les requêtes des opérations. Dans `niveauUrgence`, saisir `HAUTE` et une date au format `yyyy-MM-dd`, puis cliquer sur Submit.

## E. Flutter
Ouvrir un troisième terminal :
```bat
cd TaskFlow\frontend_flutter
flutter pub get
flutter run -d chrome
```
Pour Android :
```bat
flutter devices
flutter run -d <ID_DE_L_EMULATEUR>
```
L'émulateur Android utilise `10.0.2.2` pour joindre le PC hôte. Chrome utilise `localhost`. Le fichier `api_service.dart` et `soap_service.dart` choisissent automatiquement l'adresse selon la plateforme.

## F. Vérification de bout en bout
- Créer un compte.
- Ajouter une tâche "Réviser le chapitre SOA", priorité HAUTE, échéance dans deux jours.
- Vérifier qu'elle apparaît dans la liste.
- Appuyer sur "Analyser urgence" : l'application envoie un POST XML SOAP à GlassFish et affiche le texte renvoyé.
- Appuyer sur "Terminer" : Flutter envoie PATCH à Spring Boot.
- Dans MongoDB Compass, ouvrir `taskflow_db` puis `taches` : vérifier le document et le statut `TERMINEE`.

## G. Requêtes Postman utiles
Inscription :
```json
{"name":"Eya","email":"eya@example.com","password":"TaskFlow123!"}
```
Connexion :
```json
{"email":"eya@example.com","password":"TaskFlow123!"}
```
Création (avec Bearer token) :
```json
{"titre":"Préparer la soutenance","description":"Préparer la démo REST et SOAP","priorite":"HAUTE","dateEcheance":"2026-12-05"}
```
Filtres :
- `GET /taches?statut=EN_ATTENTE`
- `GET /taches?priorite=HAUTE`
- `GET /taches?statut=EN_ATTENTE&priorite=HAUTE`

## H. Dépannage
- `Connection refused` sur 8081 : Spring Boot n'est pas démarré ou le port est occupé.
- `Connection refused` sur 8080 : GlassFish n'est pas démarré ou le WAR n'est pas déployé.
- Android ne joint pas le serveur : utiliser `10.0.2.2`, pas `localhost`, dans l'émulateur.
- Chrome bloque SOAP par CORS : vérifier que `CorsFilter` est présent dans le WAR et redéployer après `mvn clean package`.
- MongoDB refuse la connexion : démarrer MongoDB et vérifier `spring.data.mongodb.uri`.
- `401` sur `/taches` : refaire `/auth/login`, puis utiliser le token frais dans `Authorization: Bearer ...`.
- Date invalide : utiliser impérativement `yyyy-MM-dd`.

## I. Limites pédagogiques à connaître
Cette version est une base fonctionnelle de TP. Le jeton est conservé localement avec SharedPreferences et le secret JWT est un secret de développement. Pour une mise en production, prévoir stockage sécurisé du jeton, HTTPS, limitation CORS, gestion du renouvellement JWT et tests automatisés supplémentaires.
