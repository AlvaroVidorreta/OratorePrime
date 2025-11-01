# Project Structure

## Root Directory Organization

```
├── client/          # React frontend application
├── server/          # Express.js backend API
├── shared/          # Shared TypeScript types and schemas
├── .kiro/           # Kiro AI assistant configuration
└── dist/            # Production build output (generated)
```

## Client Structure (`client/`)
- **`index.html`**: Main HTML entry point
- **`src/`**: React application source code
- **`public/`**: Static assets and PWA manifest

## Server Structure (`server/`)
- **`index.ts`**: Main server entry point and Express setup
- **`routes.ts`**: API route definitions and handlers
- **`storage.ts`**: Database operations and Drizzle ORM setup
- **`gemini.ts`**: Google Gemini AI integration for speech analysis
- **`vite.ts`**: Development server integration with Vite

## Shared Structure (`shared/`)
- **`schema.ts`**: Zod schemas and TypeScript types for data validation
  - Practice session models
  - Audio analysis results
  - Configuration objects for modes, difficulty, duration

## Configuration Files

### Build & Development
- **`vite.config.ts`**: Vite configuration with React plugin and path aliases
- **`tsconfig.json`**: TypeScript configuration with strict mode
- **`package.json`**: Dependencies and npm scripts

### Styling & UI
- **`tailwind.config.ts`**: Tailwind CSS configuration with custom theme
- **`components.json`**: shadcn/ui component configuration
- **`postcss.config.js`**: PostCSS configuration for Tailwind

### Database
- **`drizzle.config.ts`**: Drizzle ORM configuration for PostgreSQL

## Path Aliases
- `@/*` → `client/src/*` (frontend components and utilities)
- `@shared/*` → `shared/*` (shared types and schemas)
- `@assets/*` → `attached_assets/*` (static assets)

## Key Conventions
- **TypeScript**: All source files use `.ts` or `.tsx` extensions
- **ESM**: Project uses ES modules throughout (type: "module")
- **Monorepo Style**: Client and server share types via `shared/` directory
- **API Routes**: All backend routes prefixed with `/api`
- **Component Organization**: Follow shadcn/ui patterns for UI components