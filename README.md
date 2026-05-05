# ItineraAI

AI-powered collaborative travel planning app. Plan trips, manage activities, split expenses, and chat with your travel group — all in one place.

## Stack

**Mobile** — Flutter 3 · Riverpod · go_router · Dio · Socket.IO · Firebase Messaging · flutter_map · Hive

**Backend** — NestJS 10 · Prisma · PostgreSQL · WebSockets · JWT (access + refresh) · Firebase Admin · OpenAI · Cloudinary · Swagger

**Infra** — Docker · Railway · Supabase/Neon

## Features

- JWT authentication with refresh token rotation
- Collaborative trips with member management
- Activities with Google Places integration
- Reservations tracking
- Group expense splitting with debt minimization algorithm
- Real-time chat via WebSockets
- AI-generated itineraries (OpenAI / Gemini)
- File uploads (Cloudinary)
- Push notifications (FCM)
- Offline mode (Hive)

## Project Structure

```
itineraai/
├── backend/    # NestJS REST API + WebSocket gateway
└── mobile/     # Flutter app
```

### Backend modules

`auth` · `users` · `trips` · `activities` · `reservations` · `expenses` · `chat` · `notifications` · `ai` · `maps` · `files`

### Mobile features

`auth` · `trips` · `activities` · `expenses` · `chat` · `profile`

## Getting Started

### Backend

```bash
cd backend
cp .env.example .env   # fill in your values
docker-compose up -d   # starts PostgreSQL
npm install
npm run db:migrate
npm run start:dev
```

Swagger docs available at `http://localhost:3000/api`.

### Mobile

```bash
cd mobile
flutter pub get
flutter run
```

> Set the API base URL in your environment config before running.

## Environment Variables

See [backend/.env.example](backend/.env.example) for all required variables:

- `DATABASE_URL` — PostgreSQL connection string
- `JWT_SECRET` / `JWT_REFRESH_SECRET`
- `OPENAI_API_KEY`
- `GOOGLE_MAPS_API_KEY`
- `CLOUDINARY_*`
- `FIREBASE_*`

## Roadmap

- [x] Week 1 — Scaffolding, JWT auth, User & Session models
- [x] Week 2 — Trips & Activities modules, Maps integration
- [x] Week 3 — Reservations, Expenses, Chat (WebSockets), Files
- [ ] Week 4 — AI itineraries, FCM notifications, offline mode, polish
