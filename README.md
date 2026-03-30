# appli-agent-demo

Application mobile et web de gestion des relations professionnelles d'un **agent sportif**.

Couvre l'ensemble de l'écosystème d'un agent : joueurs, entraîneurs, clubs, contrats, mandats, matchs, détections, statistiques et sponsors — le tout dans une 
interface mobile Flutter cross-platform et un backend NestJS/GraphQL robuste.

---

## Stack technique

| Couche | Technologie |
|--------|-------------|
| Mobile | Flutter (iOS & Android) |
| Backend API | NestJS (Node.js / TypeScript) |
| API | GraphQL (Hasura + Apollo) |
| Base de données | PostgreSQL |
| Temps réel | Hasura Subscriptions |
| Auth | JWT / Firebase |
| Infrastructure | Docker, Docker Compose |

---

## Fonctionnalités principales

### 👤 Gestion des relations professionnelles
- Gestion des **joueurs** : profil, statistiques, historique de carrière
- Gestion des **entraîneurs** et **clubs** partenaires
- Gestion des **autres agents** et mandats croisés
- Réseau de contacts et suivi des relations

### 📄 Gestion contractuelle
- Création et suivi des **contrats** (durée, clauses, montants)
- Gestion des **mandats** de représentation
- Suivi des **sponsors** et partenariats autour d'un joueur ou club
- Alertes sur les échéances contractuelles

### 📅 Vie sportive
- Calendrier des **matchs** et résultats
- Planification des **entraînements**
- Sessions de **détection** de talents
- Gestion des **rendez-vous** et agendas

### 📊 Statistiques
- Suivi des **performances** par joueur
- Évolution des statistiques dans le temps
- Tableaux de bord par joueur / club / saison

---

## Architecture

```
┌─────────────────────────────────────────────────────┐
│                  Flutter App (iOS/Android)           │
│            Apollo Client · GraphQL · BLoC            │
└─────────────────────┬───────────────────────────────┘
                      │ GraphQL / WebSocket
┌─────────────────────▼───────────────────────────────┐
│              Hasura GraphQL Engine                   │
│         Permissions · Subscriptions · REST           │
└─────────────────────┬───────────────────────────────┘
                      │
┌─────────────────────▼───────────────────────────────┐
│              NestJS Backend (TypeScript)             │
│    Business Logic · Auth · Services · Guards         │
└─────────────────────┬───────────────────────────────┘
                      │
┌─────────────────────▼───────────────────────────────┐
│                  PostgreSQL                          │
│         Modèle relationnel · Triggers                │
└─────────────────────────────────────────────────────┘
```

### Structure du projet

```
appli-agent/
├── mobile/                    # Application Flutter
│   ├── lib/
│   │   ├── features/          # Modules par domaine métier
│   │   │   ├── players/
│   │   │   ├── contracts/
│   │   │   ├── clubs/
│   │   │   ├── matches/
│   │   │   └── stats/
│   │   ├── graphql/           # Queries, mutations, subscriptions
│   │   ├── core/              # Auth, navigation, theme
│   │   └── shared/            # Widgets réutilisables
│   └── pubspec.yaml
│
├── backend/                   # NestJS API
│   ├── src/
│   │   ├── modules/           # Modules NestJS par domaine
│   │   ├── graphql/           # Resolvers et types GraphQL
│   │   ├── auth/              # Guards, JWT, stratégies
│   │   └── common/            # Interceptors, pipes, filtres
│   └── package.json
│
├── hasura/                    # Configuration Hasura
│   ├── migrations/
│   └── metadata/
│
└── docker-compose.yml
```

---

## Lancer le projet

### Prérequis
- Flutter SDK 3.x
- Node.js 18+
- Docker & Docker Compose
- PostgreSQL (via Docker)

### Backend + Base de données

```bash
# Démarrer PostgreSQL + Hasura
docker-compose up -d

# Installer les dépendances NestJS
cd backend
npm install

# Lancer le backend en développement
npm run start:dev
```

### Application Flutter

```bash
cd mobile

# Installer les dépendances
flutter pub get

# Lancer sur émulateur ou device
flutter run

# Build APK
flutter build apk --release

# Build iOS
flutter build ios --release
```

---

## Variables d'environnement

```env
# Backend NestJS
DATABASE_URL=postgresql://user:password@localhost:5432/agent_app
JWT_SECRET=your-jwt-secret
HASURA_ADMIN_SECRET=your-hasura-secret

# Hasura
HASURA_GRAPHQL_DATABASE_URL=postgresql://user:password@postgres:5432/agent_app
HASURA_GRAPHQL_ADMIN_SECRET=your-hasura-secret
HASURA_GRAPHQL_JWT_SECRET={"type":"RS256","jwk_url":"..."}
```

---

## Choix techniques

**Pourquoi Flutter ?**
Code unique pour iOS et Android, performances natives, écosystème riche. Idéal pour une application avec des interfaces riches et des interactions complexes 
(calendrier, stats, formulaires contractuels).

**Pourquoi NestJS ?**
Architecture modulaire TypeScript inspirée d'Angular — injection de dépendances, guards, interceptors, pipes. Facilite la séparation des responsabilités et la 
montée en charge. Complément naturel à Hasura pour la logique métier complexe.

**Pourquoi Hasura ?**
API GraphQL instantanée sur PostgreSQL avec subscriptions temps réel et gestion fine des permissions par rôle. Réduit considérablement le boilerplate API tout 
en gardant la flexibilité via les Actions NestJS pour la logique métier.

---

## Auteur

**Lomdjel Mawo** — Développeur Full Stack Senior  
PHP/Symfony · Vue.js · NestJS · Flutter  
[github.com/lomdjel](https://github.com/lomdjel)
