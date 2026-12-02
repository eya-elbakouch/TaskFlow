# TaskFlow — Flutter + Spring Boot REST + MongoDB + SOAP JAX-WS

Projet pédagogique de gestion des tâches avec :
- Flutter Android + Web
- Spring Boot 2.7.18 (Java 8) / MongoDB
- JWT pour sécuriser les routes REST
- SOAP JAX-WS déployé sur GlassFish 5
- Tests Postman et SoapUI

## 1. Prérequis
- Java JDK 8 (JAVA_HOME configuré)
- Maven 3.6+
- Flutter et Dart installés
- MongoDB local sur `mongodb://localhost:27017`
- GlassFish 5 démarré
- Postman et SoapUI

Ports utilisés :
- REST : `8081`
- SOAP : `8080` (GlassFish)
- MongoDB : `27017`

## 2. Démarrer MongoDB
Démarrer ton service MongoDB ou MongoDB Community Server. Vérifier :
```bash
mongosh
```
La base `taskflow_db` et ses collections sont créées automatiquement au premier enregistrement.

## 3. Lancer l'API REST
Depuis `backend_rest` :
```bash
mvn clean spring-boot:run
```
API : `http://localhost:8081`
Swagger UI : `http://localhost:8081/swagger-ui.html`
OpenAPI JSON : `http://localhost:8081/v3/api-docs`

Créer un compte :
```http
POST http://localhost:8081/auth/register
Content-Type: application/json

{"name":"Eya","email":"eya@example.com","password":"TaskFlow123!"}
```
Se connecter :
```http
POST http://localhost:8081/auth/login
Content-Type: application/json

{"email":"eya@example.com","password":"TaskFlow123!"}
```
La réponse contient `token`. Dans Postman, pour les routes protégées :
`Authorization: Bearer <token>`.

## 4. Déployer SOAP sur GlassFish 5
Depuis `service_soap` :
```bash
mvn clean package
```
Le WAR se trouve dans `target/PlanificationTache.war`.
Déployer dans GlassFish :
```bash
asadmin deploy --force=true target/PlanificationTache.war
```
Ou utiliser l'interface d'administration GlassFish (Applications > Deploy).
WSDL :
`http://localhost:8080/PlanificationTache/PlanificationTacheService?wsdl`

Opérations SOAP :
- `joursRestants(dateEcheance)` — format `yyyy-MM-dd`
- `niveauUrgence(priorite,dateEcheance)` — priorité `HAUTE`, `MOYENNE` ou `BASSE`

Exemple de résultat : `Urgent : il reste 2 jours`.

## 5. Lancer Flutter
Dans `frontend_flutter` :
```bash
flutter pub get
flutter run -d chrome
```
Pour Android, démarrer un émulateur puis :
```bash
flutter run
```
Configuration des adresses :
- Chrome : REST `http://localhost:8081`, SOAP `http://localhost:8080/PlanificationTache/PlanificationTacheService`
- Android Emulator : REST `http://10.0.2.2:8081`, SOAP `http://10.0.2.2:8080/PlanificationTache/PlanificationTacheService`

Si tu utilises un téléphone physique, remplace `10.0.2.2` par l'adresse IP locale du PC et vérifie le pare-feu Windows.

## 6. Parcours de démonstration
1. Créer un compte et se connecter.
2. Ajouter une tâche avec titre, priorité et date limite.
3. Modifier une tâche, la supprimer et la marquer terminée.
4. Filtrer par statut et priorité.
5. Ouvrir le détail d'une tâche et demander le niveau d'urgence : Flutter envoie une enveloppe SOAP XML à GlassFish.
6. Montrer la même tâche enregistrée dans MongoDB.
7. Montrer Swagger, Postman et SoapUI.

## 7. Règles métier
- Une tâche appartient à l'utilisateur connecté.
- Une tâche possède un titre, une description, une priorité, un statut et une échéance.
- Le PATCH `/taches/{id}` marque la tâche comme terminée.
- Une échéance passée retourne `En retard`.
- Priorité HAUTE : urgente si échéance dans 2 jours ou moins.
- Priorité MOYENNE : attention si échéance dans 3 jours ou moins.
- Priorité BASSE : faible urgence, sauf échéance dépassée.

## 8. Sécurité et configuration
Le secret JWT de démonstration est défini dans `application.properties`. Pour un vrai déploiement, remplace-le par une valeur longue et secrète, et utilise HTTPS. Les règles CORS sont volontairement ouvertes pour le TP local ; limite-les au domaine de ton application avant production.

## 9. Structure
- `frontend_flutter/` : interface mobile/web.
- `backend_rest/` : API REST, authentification JWT, MongoDB, Swagger.
- `service_soap/` : service JAX-WS déployable sur GlassFish 5.
- `tests/` : exemples de requêtes Postman et tests SOAP.
