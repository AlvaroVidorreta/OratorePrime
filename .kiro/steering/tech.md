# Technology Stack

## Architecture
Full-stack TypeScript application with Express.js backend and React frontend, built as a Progressive Web App (PWA).

## Frontend Stack
- **Framework**: React 18 with TypeScript
- **Routing**: Wouter (lightweight React router)
- **State Management**: TanStack Query for server state
- **Styling**: Tailwind CSS with shadcn/ui components
- **UI Components**: Radix UI primitives with custom styling
- **Build Tool**: Vite with React plugin

## Backend Stack
- **Runtime**: Node.js with Express.js
- **Database**: PostgreSQL with Drizzle ORM
- **AI Integration**: Google Gemini AI for speech analysis
- **Session Management**: Express sessions with PostgreSQL store
- **WebSocket**: ws library for real-time features

## Key Libraries
- **Validation**: Zod schemas for type-safe data validation
- **Forms**: React Hook Form with Zod resolvers
- **Audio**: Web Audio API for recording and waveform visualization
- **Animations**: Framer Motion for UI animations
- **Icons**: Lucide React icon library

## Development Tools
- **TypeScript**: Strict mode enabled with path aliases
- **Build**: esbuild for server bundling, Vite for client
- **Database**: Drizzle Kit for migrations and schema management
- **Dev Environment**: tsx for TypeScript execution

## Common Commands

### Development
```bash
npm run dev          # Start development server
npm run check        # TypeScript type checking
```

### Database
```bash
npm run db:push      # Push schema changes to database
```

### Production
```bash
npm run build        # Build for production
npm start           # Start production server
```

## Project Configuration
- **Module System**: ESM (type: "module" in package.json)
- **Path Aliases**: `@/*` for client src, `@shared/*` for shared types
- **Environment**: Replit-optimized with custom Vite plugins
- **Database**: Requires `DATABASE_URL` environment variable