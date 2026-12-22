<<<<<<< HEAD
# CareerFlow AI

**An open-source AI-powered career management platform.**

CareerFlow AI helps job seekers organize applications, understand how their experience aligns with job descriptions, and make more informed career decisions.

## Features

- Responsive React + TypeScript dashboard with a minimalist light theme.
- Job application CRUD, status tracking and search.
- JWT-based registration and login.
- MongoDB persistence with user-scoped records.
- Career overview and application analytics.
- AI resume-to-job-description analysis using a configurable OpenAI-compatible provider.
- Flutter mobile starter built with BLoC.
- API rate limiting, Helmet security headers and request validation.

> **MVP scope:** Resume analysis currently accepts pasted resume text and job-description text. File upload, full resume management, interview generation, refresh-token rotation, email verification and production mobile API integration are planned follow-ups.

## Architecture

```text
careerflow-ai/
├── apps/
│   ├── web/       React + TypeScript + Vite
│   ├── api/       Express + TypeScript + MongoDB
│   └── mobile/    Flutter + BLoC starter
├── docs/
└── .github/
```

The backend is a modular-monolith starting point. Web and mobile clients are intended to consume the same versioned REST API.

## Requirements

- Node.js 20.19+ (Node 22 LTS recommended)
- npm 10+
- MongoDB local instance or MongoDB Atlas
- Flutter stable SDK (optional, for mobile)
- An API key for an OpenAI-compatible AI provider (optional until AI analysis is used)

## Quick start

### 1. Clone and install

git clone https://github.com/noufiyanazrinpn/CareerFlow-Pro-Repo.git
cd CareerFlow-Pro-Repo
npm install

### 2. Configure the API

Copy-Item .env.example apps/api/.env

Example:

PORT=5000
CLIENT_URL=http://localhost:5173
MONGODB_URI=mongodb://127.0.0.1:27017/careerflow
JWT_SECRET=replace-with-a-long-random-secret-at-least-16-chars
JWT_EXPIRES_IN=7d
AI_BASE_URL=https://api.openai.com/v1
AI_API_KEY=your-provider-api-key
AI_MODEL=gpt-4o-mini
AI_TIMEOUT_MS=30000

The AI settings use an OpenAI-compatible Chat Completions endpoint. For another compatible provider, change `AI_BASE_URL`, `AI_API_KEY` and `AI_MODEL`. Provider-specific differences may require adapting `apps/api/src/ai.ts`.

### 3. Start MongoDB

Start your local MongoDB service, or use a MongoDB Atlas connection string in `MONGODB_URI`.

### 4. Run the web app and API

npm run dev

### 5. Use the application

- Explore sample data in demo mode.
- Select **Sign in** to create an account.
- Add, update or delete job applications.
- Open **AI Studio**, sign in, and paste resume text plus a job description to run analysis.

## API endpoints

| Method | Endpoint | Auth |
|---|---|---|
| GET | `/api/v1/health` | No |
| POST | `/api/v1/auth/register` | No |
| POST | `/api/v1/auth/login` | No |
| GET | `/api/v1/auth/me` | Yes |
| GET | `/api/v1/jobs` | Yes |
| POST | `/api/v1/jobs` | Yes |
| PATCH | `/api/v1/jobs/:id` | Yes |
| DELETE | `/api/v1/jobs/:id` | Yes |
| GET | `/api/v1/analytics/overview` | Yes |
| POST | `/api/v1/ai/resume-analysis` | Yes |
| GET | `/api/v1/ai/analyses` | Yes |

Protected endpoints expect `Authorization: Bearer <token>`.

## Flutter mobile starter

The mobile app currently includes a light-theme dashboard and BLoC-based sample state.

cd apps/mobile
flutter pub get
flutter run

## Build

From the repository root:

```bash
npm run build
```

## Security notes

- Never commit `.env` files or provider API keys.
- Use a unique, long `JWT_SECRET` in any deployed environment.
- Configure `CLIENT_URL` to trusted frontend origins only.
- Resume content is sensitive personal data. Do not submit real CVs to an AI provider unless you understand its data retention and privacy terms.
- AI output is guidance, not a hiring decision or a guarantee of job suitability.
- Before production use, add refresh-token rotation, email verification, password reset, stronger audit logging, automated tests, file scanning and hardened deployment settings.

## Roadmap

- [x] React dashboard and responsive layout
- [x] Job application CRUD
- [x] JWT registration and login
- [x] MongoDB persistence
- [x] Configurable AI provider adapter
- [x] Flutter dashboard starter with BLoC
- [ ] Resume file upload and parsing
- [ ] Career profile editor
- [ ] AI interview preparation
- [ ] Flutter authentication and API integration
- [ ] Automated test suite and CI
- [ ] Docker-based deployment

## Contributing

Issues and pull requests are welcome. Please describe the problem, include reproduction steps where applicable, and keep pull requests focused.

## License

Released under the MIT License. See [LICENSE](LICENSE).
=======
# ChatGpt-Pro-Repo
>>>>>>> origin/main

