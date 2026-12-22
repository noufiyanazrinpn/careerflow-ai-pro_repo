# Architecture overview

CareerFlow AI starts as a modular monolith with separate clients.

- `apps/web`: React SPA, TypeScript, Redux Toolkit and Axios.
- `apps/api`: Express REST API, Mongoose persistence, JWT auth and AI adapter.
- `apps/mobile`: Flutter starter using BLoC.
- MongoDB stores user-owned job records and AI analysis results.

## Trust boundaries

The browser and mobile client are untrusted. The API validates requests and checks ownership on every protected record query. AI provider credentials stay server-side.

## AI provider boundary

`AIProvider` is an internal interface. `OpenAICompatibleProvider` is the initial adapter. Services should depend on the interface rather than a provider SDK. The current adapter uses a compatible Chat Completions API.

## Planned improvements

Add refresh-token rotation, centralized error codes, structured logs, integration tests, file storage and malware scanning before production deployment.
