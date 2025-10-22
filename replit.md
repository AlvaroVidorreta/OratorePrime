# RhetoricPro - Progressive Web App for Rhetoric Training

## Overview
RhetoricPro is a mobile-first progressive web application designed to help users improve their public speaking, rhetoric, dialectic, and eloquence through AI-powered practice sessions. Inspired by Duolingo's engagement model, but focused on serious learners who want to develop professional communication skills.

## Purpose
- Help users practice and improve their speaking skills with real-time AI feedback
- Provide personalized analysis of pronunciation, pauses, argument structure, and clarity
- Track progress over time with detailed metrics and scoring
- Offer multiple practice modes for different learning goals

## Current State
**Phase 1 Complete**: All frontend components built with beautiful, polished UI
- Home dashboard with streak tracking and mode selection
- Practice setup with duration, difficulty, and topic configuration
- Active practice screen with audio recording and waveform visualization
- Results screen with detailed AI feedback and metrics
- History and progress tracking screens
- Settings with theme toggle and data management

**Next Steps**: Backend implementation and integration

## Recent Changes
- 2025-10-22: Initial project setup with complete schema and frontend components
- All React components created with mobile-first responsive design
- Theme system with light/dark mode support
- Bottom navigation for mobile UX
- localStorage-based session persistence (to be replaced with API calls)

## Project Architecture

### Tech Stack
- **Frontend**: React with TypeScript, Tailwind CSS, Shadcn UI
- **Backend**: Express.js, Gemini AI for audio analysis
- **Storage**: In-memory storage (MemStorage) for practice sessions
- **Audio**: Web Audio API for recording and waveform visualization

### Data Models (shared/schema.ts)
- **PracticeSession**: Complete session data with mode, duration, difficulty, feedback
- **AudioAnalysisResult**: AI-generated feedback with scores and suggestions
- **Practice Modes**: free, random, bullet, debate, explanation
- **Difficulty Levels**: relaxed, moderate, demanding
- **Durations**: 3, 5, 10 minutes

### Key Features
1. **Practice Modes**
   - Free Practice: User chooses topic
   - Random Topic: AI assigns surprise topic
   - Bullet Questions: Quick response practice
   - Debate: Defend a position
   - Explanation: Explain complex concepts

2. **AI Analysis** (Gemini-powered)
   - Speech transcription
   - Filler word detection ("eh", "um", etc.)
   - Pause and silence analysis
   - Argument structure evaluation
   - Clarity and coherence scoring
   - Fluency assessment
   - Personalized suggestions

3. **Metrics Tracked**
   - Overall score (0-100)
   - Structure score
   - Clarity score
   - Fluency score
   - Filler word count
   - Long pause count
   - Average gap between words

4. **User Experience**
   - Streak tracking for daily practice
   - Progress visualization
   - Session history with detailed results
   - Dark/light theme support
   - Mobile-optimized with bottom navigation
   - PWA capabilities for installation

### File Structure
```
client/src/
├── components/
│   ├── mobile-layout.tsx      # Main layout with bottom nav
│   ├── theme-provider.tsx     # Dark/light mode management
│   ├── theme-toggle.tsx       # Theme switcher component
│   └── ui/                    # Shadcn UI components
├── pages/
│   ├── home.tsx              # Dashboard with modes and recent activity
│   ├── practice-setup.tsx    # Configure practice session
│   ├── practice.tsx          # Active recording screen
│   ├── results.tsx           # Detailed feedback and scores
│   ├── history.tsx           # Past sessions list
│   ├── progress.tsx          # Stats and averages
│   ├── settings.tsx          # App preferences
│   └── not-found.tsx         # 404 page
├── App.tsx                   # Main router
└── index.css                 # Design tokens and theme

server/
├── routes.ts                 # API endpoints (to be implemented)
├── storage.ts                # In-memory data storage
└── gemini.ts                 # Gemini AI integration (to be created)

shared/
└── schema.ts                 # TypeScript types and Zod schemas
```

## User Preferences
- Mobile-first design approach
- Duolingo-inspired UI with professional polish
- Spanish language for all user-facing text
- Emphasis on visual quality and smooth interactions
- Gemini AI as primary provider (with future OpenAI option)

## API Routes (To Be Implemented)
- `POST /api/practice/analyze` - Analyze audio and generate feedback
- `GET /api/practice/sessions` - Get all practice sessions
- `GET /api/practice/sessions/:id` - Get specific session
- `POST /api/practice/sessions` - Save new session

## Environment Variables
- `GEMINI_API_KEY` - Google Gemini API key for AI analysis
- `SESSION_SECRET` - Express session secret

## Design System
- **Primary Color**: Purple (#8B5CF6) - Used for CTAs, active states
- **Typography**: Plus Jakarta Sans (headings), Inter (body)
- **Spacing**: Consistent 4/6/8/12px scale
- **Border Radius**: Rounded corners (md = 6px)
- **Elevation**: Hover and active states with subtle overlays
- **Mobile Navigation**: Fixed bottom nav with 4 main sections

## Notes
- Audio recording uses MediaRecorder API (webm format)
- Base64 encoding for audio transmission to backend
- localStorage used temporarily for session persistence
- PWA manifest and service workers to be added for offline support
- All components include data-testid attributes for testing
