# grubby-web

React frontend for **Grubby** — an AI-powered Business Requirements Document (BRD) generator.

This replaces the Flutter (`grubbyflut`) frontend with a full browser-based React app
that communicates with the same Spring Boot backend over the same REST API.

---

## Pages

| Route | Description |
|-------|-------------|
| `/` | Dashboard — stats, recent BRDs, quick actions |
| `/generate` | New BRD form — repo URL, branch, feature context, options |
| `/brds` | All BRDs — searchable, filterable history |
| `/brds/:id` | BRD detail — live status polling, pipeline view, markdown preview, downloads |
| `/settings` | API URL config, endpoint reference, connection test |

---

## Quick Start

### 1. Install dependencies
```bash
npm install
```

### 2. Configure the backend URL
```bash
cp .env.example .env
# Edit .env:
#   VITE_API_BASE_URL=http://localhost:8080
```

### 3. Start the dev server
```bash
npm run dev
# App runs at http://localhost:3000
# API calls are proxied to VITE_API_BASE_URL
```

### 4. Build for production
```bash
npm run build
# Output in dist/
```

---

## Serving in Production

### Option A — Serve the `dist/` folder with any static host
```bash
npm run build
npx serve dist
```

### Option B — Nginx (recommended for self-hosted)
```nginx
server {
    listen 80;
    root /var/www/grubby-web/dist;
    index index.html;

    # React Router — serve index.html for all routes
    location / {
        try_files $uri $uri/ /index.html;
    }

    # Proxy API calls to Spring Boot
    location /api/ {
        proxy_pass http://localhost:8080;
        proxy_set_header Host $host;
    }
}
```

### Option C — Docker Compose (with the backend)
Add this service to the root `docker-compose.yml`:
```yaml
  web:
    build:
      context: ./grubby-web
      dockerfile: Dockerfile
    ports:
      - "3000:80"
    depends_on:
      - api
```

And a minimal `grubby-web/Dockerfile`:
```dockerfile
FROM node:20-alpine AS build
WORKDIR /app
COPY package*.json ./
RUN npm ci
COPY . .
ARG VITE_API_BASE_URL=http://localhost:8080
RUN npm run build

FROM nginx:alpine
COPY --from=build /app/dist /usr/share/nginx/html
COPY nginx.conf /etc/nginx/conf.d/default.conf
```

---

## Project Structure

```
grubby-web/
├── index.html
├── vite.config.js
├── package.json
├── .env.example
└── src/
    ├── main.jsx            # App entry — router + providers
    ├── index.css           # Global styles + design tokens
    ├── api/
    │   └── brdApi.ts       # All fetch calls — maps 1:1 to Spring Boot endpoints
    ├── hooks/
    │   ├── useBrdStatus.ts # Polls GET /api/v1/brd/:id/status every 3s
    │   └── useBrdHistory.ts# Persists BRD list in localStorage
    ├── types/
    │   └── index.ts        # TypeScript types matching Spring Boot DTOs exactly
    ├── components/
    │   ├── Sidebar.jsx
    │   ├── BrdListItem.jsx
    │   ├── Pipeline.jsx    # Visual pipeline: Clone → Analyze → AI → Format → Store
    │   └── Toast.jsx       # Toast notification system
    └── pages/
        ├── Dashboard.jsx
        ├── Generate.jsx
        ├── AllBrds.jsx
        ├── BrdDetail.jsx
        └── Settings.jsx
```

---

## API Contract

The React app communicates with these Spring Boot endpoints (unchanged):

| Method | Path | Used in |
|--------|------|---------|
| `POST` | `/api/v1/brd/generate` | Generate page |
| `GET`  | `/api/v1/brd/:id/status` | BrdDetail — polled every 3s |
| `GET`  | `/api/v1/brd/:id/preview?format=markdown` | BrdDetail preview tab |
| `GET`  | `/api/v1/brd/:id/download?format=pdf\|docx\|md` | Download buttons |
| `GET`  | `/actuator/health` | Settings connection test |

The optional `X-User-Id` request header is sent when a user ID is available.

---

## Flutter Parity

Every screen from `grubbyflut` has a direct equivalent:

| Flutter screen | React page |
|---------------|-----------|
| `generate_screen.dart` | `/generate` |
| `status_screen.dart` | `/brds/:id` (status card + pipeline) |
| `preview_screen.dart` | `/brds/:id` (preview tab) |
| `BrdApiClient` | `src/api/brdApi.ts` |
| `GenerateBrdRequest` | `src/types/index.ts` |
| `BrdStatusResponse` | `src/types/index.ts` |
| `BrdPreviewResponse` | `src/types/index.ts` |
