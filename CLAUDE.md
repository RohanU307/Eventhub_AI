# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview
EventHub is a full-stack event ticket booking platform built for QA training. Users can browse events, book tickets, manage bookings, and create events. Each user operates in an isolated sandbox.

## Tech Stack
- **Frontend**: Next.js 14 (App Router), React 18, TypeScript, Tailwind CSS, React Query v5
- **Backend**: Node.js, Express.js, Prisma ORM, MySQL 8+
- **Auth**: JWT (7-day expiry), bcryptjs — Bearer token required for all `/api/events` and `/api/bookings` routes
- **Testing**: Playwright E2E (Chromium only)

## Project Structure
```
eventhub/
├── frontend/          # Next.js 14 app (port 3000)
│   ├── app/           # Pages (App Router)
│   ├── components/    # React components
│   ├── lib/           # API clients, hooks, providers
│   └── types/         # TypeScript interfaces
├── backend/           # Express API (port 3001)
│   ├── src/
│   │   ├── routes/        # HTTP endpoints
│   │   ├── controllers/   # Request handlers
│   │   ├── services/      # Business logic
│   │   ├── repositories/  # Data access (Prisma)
│   │   ├── validators/    # Input validation
│   │   └── middleware/    # Auth (authMiddleware.js), error handling
│   └── prisma/            # Schema + seed
├── tests/             # Playwright E2E tests
└── .claude/skills/    # Skill documents and agent definitions
```

## Architecture Pattern
Backend follows layered architecture: Routes → Controllers → Services → Repositories → Database

Error types in `backend/src/utils/errors.js`: `NotFoundError` (404), `ValidationError` (400), `InsufficientSeatsError` (400), `ForbiddenError` (403).

## Commands

```bash
npm run dev          # Start frontend + backend concurrently
npm run setup        # Install deps in /backend and /frontend
npm run seed         # Seed 10 static events
npm run db:push      # Push Prisma schema (non-interactive)
npm run migrate      # prisma migrate dev (interactive, creates migration files)
npm run build        # Build Next.js frontend for production
npm run lint         # Lint the frontend
npm run test         # Run all Playwright tests
npm run test:ui      # Playwright with UI mode
npm run test:report  # Open last Playwright HTML report
npx playwright test tests/<file>.spec.js --reporter=line  # Run a single test
```

## Playwright Testing

**Target URL**: Tests run against `https://eventhub.rahulshettyacademy.com` (configured in `playwright.config.ts`), not localhost. The skill docs reference localhost — the config file is authoritative.

- Test files go in `tests/` as `<feature-name>.spec.js`
- Follow guidelines in `.claude/skills/playwright-best-practices/`
- Locator priority: `data-testid` > role > label/placeholder > ID > CSS class
- No `page.waitForTimeout()` — use `expect().toBeVisible()`
- Tests must be self-contained: login → action → assert
- Test accounts:
  - Primary: `rahulshetty1@gmail.com` / `Magiclife1!`
  - Cross-user isolation: `rahulshetty1@yahoo.com` / `Magiclife1!`

## Key Business Rules
- Max 6 user-created events (FIFO pruning on overflow)
- Max 9 bookings per user (FIFO pruning on overflow)
- Booking ref first character = event title first character (uppercase), format: `[LETTER]-[6_ALPHANUMERIC]`
- Seat count reduces on booking, restores on cancellation
- Refund eligibility: 1 ticket = eligible, >1 ticket = not eligible (client-side only, 4-second spinner)
- Cross-user booking access returns "Access Denied" (403)
- Static events (seeded) are immutable

## API Routes Summary
- `POST /api/auth/register`, `POST /api/auth/login` — no auth required; return `{ token, user }`
- `GET /api/auth/me` — returns decoded token payload
- `GET|POST|PUT|DELETE /api/events` — Bearer token required
- `GET|POST|DELETE /api/bookings` — Bearer token required; `DELETE /api/bookings` clears all bookings
- `GET /api/health`, `GET /api/config` — public
- Swagger UI: `http://localhost:3001/api/docs`

## Custom Slash Commands (Agents)
- `/generate-tests <feature>` — AI Test Automation Engineer: generates Playwright tests
- `/review-tests <file>` — AI Code Reviewer: reviews test code quality
- `/create-scenarios <area>` — AI Functional Tester: creates test scenario documents
- `/test-strategy <scenarios>` — AI Test Architect: assigns tests to optimal pyramid layers

## Skill Documents
- `.claude/skills/playwright-best-practices/` — Playwright testing standards
- `.claude/skills/eventhub-domain/` — Domain knowledge, business rules, API reference, UI selectors, user flows

## Code Style
- Backend: JavaScript with JSDoc, Express patterns
- Frontend: TypeScript, React hooks, Tailwind utility classes
- Tests: JavaScript with Playwright test runner
- Use `// -- Step N: Description --` comment blocks in multi-step tests
