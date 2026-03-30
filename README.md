# Vyntrak Website (Frontend + Backend Setup)

This repository contains:
- Frontend (multi-page HTML/CSS/JS at project root)
- Backend (Node.js + Express + Prisma in `backend/`)

Frontend and backend are independent apps. Running Vite for frontend does not modify or break backend APIs.

## 1) Prerequisites

Install:
- Node.js 20+
- npm 10+
- Git

## 2) Project Structure

- Frontend pages: `/Users/shivanshuamitabh/Downloads/Vyntrak_new/*.html`
- Frontend assets: `/Users/shivanshuamitabh/Downloads/Vyntrak_new/assets`
- Frontend partials: `/Users/shivanshuamitabh/Downloads/Vyntrak_new/partials`
- Frontend build config: `/Users/shivanshuamitabh/Downloads/Vyntrak_new/vite.config.js`
- Backend app: `/Users/shivanshuamitabh/Downloads/Vyntrak_new/backend`

## 3) Frontend Setup (Vite + HTML Partials)

Install frontend deps:

```bash
cd /Users/shivanshuamitabh/Downloads/Vyntrak_new
npm install
```

Run dev server:

```bash
npm run dev
```

Open:
- `http://localhost:5173/`

Build production frontend:

```bash
npm run build
```

Preview build:

```bash
npm run preview
```

### Partials System

Vite resolves these tags at dev/build time:

```html
<include src="./partials/header.html"></include>
<include src="./partials/footer.html"></include>
<include src="./partials/scripts-common.html"></include>
```

Shared files:
- `/Users/shivanshuamitabh/Downloads/Vyntrak_new/partials/header.html`
- `/Users/shivanshuamitabh/Downloads/Vyntrak_new/partials/footer.html`
- `/Users/shivanshuamitabh/Downloads/Vyntrak_new/partials/scripts-common.html`

To update header/footer globally, edit only those partial files.

## 4) Backend Setup (Local)

```bash
cd /Users/shivanshuamitabh/Downloads/Vyntrak_new/backend
npm install
cp .env.example .env
npm run dev
```

Backend URL:
- `http://localhost:4000`

Health check:
- `GET http://localhost:4000/api/v1/health`

## 5) Backend Environment Variables (`backend/.env`)

Minimum to boot:
- `NODE_ENV=development`
- `PORT=4000`
- `CORS_ORIGINS=http://localhost:5173,http://localhost:5500,http://localhost:3000`

Feature vars:
- `DATABASE_URL`
- `ADMIN_API_KEY`
- `GOOGLE_SHEETS_SPREADSHEET_ID`
- `GOOGLE_SHEETS_CONTACT_TAB`
- `GOOGLE_SHEETS_LEADS_TAB`
- `GOOGLE_SERVICE_ACCOUNT_EMAIL`
- `GOOGLE_SERVICE_ACCOUNT_PRIVATE_KEY`
- `SMTP_HOST`
- `SMTP_PORT`
- `SMTP_USER`
- `SMTP_PASS`
- `SMTP_FROM`
- `CONTACT_NOTIFY_TO`

## 6) Run Frontend + Backend Together

Use two terminals.

Terminal 1 (frontend):

```bash
cd /Users/shivanshuamitabh/Downloads/Vyntrak_new
npm run dev
```

Terminal 2 (backend):

```bash
cd /Users/shivanshuamitabh/Downloads/Vyntrak_new/backend
npm install
npm run dev
```

## 7) Important Notes

- Frontend Vite config only affects files in project root and `partials/`.
- Backend remains in `backend/` with its own `package.json` and dependencies.
- API calls from frontend still point to backend endpoints (for example `/api/v1/public/contact`).

## 8) Common Issues

### Include not rendering
- Ensure page uses `<include src="..."></include>` syntax.
- Ensure partial file exists in `/Users/shivanshuamitabh/Downloads/Vyntrak_new/partials`.

### CORS blocked
- Add frontend URL to `CORS_ORIGINS` in `backend/.env`.
- Restart backend.

### Port conflict
- Change backend `PORT` in `backend/.env`.
- Keep frontend and backend on separate ports.

## 9) Deployment Targets

- Frontend: static hosting/CDN (build output from `npm run build`)
- Backend: Railway
- Database: Neon Postgres
