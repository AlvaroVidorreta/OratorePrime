# Design Guidelines: Rhetoric Training PWA

## Design Approach

**Reference-Based**: Drawing primary inspiration from **Duolingo's** educational interface patterns, adapted for voice training and AI feedback. Secondary influences from **Linear** (clean typography, clear data presentation) and **Notion** (flexible content organization).

**Core Principle**: Create an encouraging, achievement-oriented interface that makes daily practice feel rewarding rather than clinical. Balance playfulness with professionalism to appeal to serious learners.

---

## Typography System

**Font Families**:
- Primary: `'Plus Jakarta Sans'` (Google Fonts) - Friendly, modern sans-serif for UI
- Secondary: `'Inter'` (Google Fonts) - Clean, highly legible for data/metrics

**Hierarchy**:
- **Headings**: 
  - H1: 2.5rem/40px, font-weight 800 (page titles)
  - H2: 1.75rem/28px, font-weight 700 (section headers)
  - H3: 1.25rem/20px, font-weight 600 (card titles)
- **Body Text**: 1rem/16px, font-weight 400, line-height 1.6
- **Captions/Metrics**: 0.875rem/14px, font-weight 500
- **Button Text**: 1rem/16px, font-weight 600, uppercase tracking

---

## Layout System

**Spacing Primitives**: Consistent use of Tailwind units **2, 4, 6, 8, 12, 16**
- Micro spacing (buttons, form fields): p-2, gap-2
- Component padding: p-4, p-6
- Section spacing: p-8, mb-8
- Large spacing (between major sections): mb-12, py-16

**Mobile-First Grid**:
- Single column layout as default (max-w-md centered)
- Cards stack vertically with mb-4 spacing
- Horizontal scrollable carousels for mode selection

---

## Core Layout Patterns

### 1. Bottom Navigation Bar
Fixed bottom navigation with 4-5 main tabs:
- Home/Practice
- Progress/History
- Settings/Profile
- Learn/Roadmaps

Design: h-16, items center-aligned, icon + label vertical stack, safe-area-inset-bottom for iOS

### 2. Top App Bar
Sticky top bar (h-14) with:
- Left: Back button or menu icon
- Center: Page title (font-weight 700)
- Right: Action button or profile avatar

### 3. Practice Mode Interface
Full-screen immersive view:
- Top: Timer display (large, prominent - text-4xl)
- Middle: Waveform visualization (h-48 to h-64)
- Bottom: Recording controls (large circular button, min-w-20, min-h-20)
- Floating card overlay for prompts/questions

### 4. Feedback Screen
Scrollable vertical layout:
- Hero metric card (overall score/grade)
- Grid of 2-column metric cards (lg:grid-cols-2)
- Full-width transcript section with highlights
- AI feedback paragraphs in clean cards

---

## Component Library

### Cards
**Practice Mode Cards** (mode selection):
- Rounded-2xl, p-6
- Icon top-left (w-12, h-12)
- Title + description stack
- Duration badge top-right
- Tap target: min-h-32

**Metric Cards**:
- Rounded-xl, p-4
- Large number display (text-3xl, font-bold)
- Label below (text-sm)
- Optional icon or trend indicator
- Grid layout: grid-cols-2 gap-4

**History/Session Cards**:
- Rounded-xl, p-4
- Date/time stamp (text-xs, opacity-70)
- Practice type badge
- Key metrics row (flex justify-between)
- Tap to expand for details

### Buttons

**Primary CTA** (Start Practice, Submit):
- Rounded-full, px-8, py-4
- Text-lg, font-semibold
- Shadow-lg for depth
- Full-width on mobile (w-full)

**Secondary Actions**:
- Rounded-lg, px-6, py-3
- Border variant for non-destructive actions

**Icon Buttons**:
- Square or circular, w-12, h-12
- Centered icon, text-xl

### Recording Interface

**Waveform Display**:
- Full-width container, h-48
- Real-time animated bars (using canvas or SVG)
- Centered vertically in viewport
- Subtle grid background

**Recording Button**:
- Large circular button (w-24, h-24)
- Icon scales on active state
- Pulsing animation when recording
- Bottom-centered with mb-8

**Timer Display**:
- Top of screen, sticky
- Large bold numbers (text-5xl)
- Progress ring visualization around timer
- Shows remaining time

### Progress Indicators

**Streak Counter**:
- Horizontal card, rounded-xl
- Flame icon + number
- "Day streak" label
- Positioned prominently on home screen

**Skill Bars**:
- Width: full
- Height: h-3, rounded-full
- Animated fill on load
- Label above (skill name + percentage)

### Forms & Inputs

**Duration Selector**:
- Segmented control: 3 buttons in flex row
- Each segment: flex-1, py-3, rounded-lg
- Selected state: distinct styling
- Gap-2 between segments

**Difficulty Slider**:
- Full-width range input
- Labels: Relajado, Moderado, Exigente
- Visual markers at each level
- Large thumb for touch (appearance-none customization)

**Topic Input**:
- Rounded-xl text input
- Placeholder text: "Escribe tu tema..."
- p-4 for comfortable touch target
- Full-width (w-full)

### Navigation & Tabs

**Horizontal Scrollable Tabs** (Roadmaps):
- Flex row, overflow-x-auto
- Each tab: px-6, py-3, rounded-full, whitespace-nowrap
- Gap-2 between tabs
- Snap scroll for better UX

**Bottom Sheet** (Settings, Details):
- Rounded-t-3xl
- Drag handle at top (w-12, h-1, rounded-full, centered)
- Max-height: 80vh
- Scroll within sheet

---

## Screen-Specific Layouts

### Home/Dashboard
- Top: Greeting + streak counter (mb-6)
- Quick start card with "Start Practice" CTA (mb-8)
- "Choose Your Mode" section with horizontal scroll cards
- Recent activity section (2 most recent sessions)
- Bottom navigation (fixed)

### Practice Setup
- Top bar with back button
- Mode icon + title (mb-8)
- Duration selector (mb-6)
- Topic configuration (conditional, mb-6)
- Difficulty slider (mb-8)
- Large "Begin Practice" button (sticky bottom, above nav)

### Active Practice
- Minimal UI, full focus
- Timer at top (sticky)
- Prompt card (if applicable, absolute top-1/4, with backdrop blur)
- Waveform visualization (center)
- Recording button (bottom-center, mb-24 to clear nav)
- Stop/Pause icon button (top-right)

### Feedback/Results
- Scroll container (pb-24 for nav clearance)
- Hero score card (mb-6, p-8, text-center)
- "Your Metrics" heading (mb-4)
- 2-column grid of metric cards (mb-8)
- Transcript section with expandable card (mb-6)
- AI Feedback section (p-6 card, mb-6)
- "Practice Again" button (mb-4)
- "Save & Exit" button

### History/Progress
- Filter tabs at top (mb-6)
- List of session cards (gap-4)
- Empty state: illustration + encouraging message
- Pull-to-refresh indicator

### Settings/Profile
- Avatar + name section (mb-8)
- Settings groups with dividers:
  - Preferences (mb-6)
  - Notifications (mb-6)
  - Account (mb-6)
- Each setting: flex justify-between, py-4, items-center

---

## Animations

**Purposeful Only**:
- Recording button pulse (subtle, 1.5s loop)
- Waveform bars animate during recording
- Progress bar fill on load (duration-1000)
- Card entrance: stagger fade-in (duration-300, delay incremental)
- Bottom sheet slide up (duration-500, ease-out)

**No Gratuitous Effects**: Avoid confetti, sparkles, or excessive celebrations. Keep feedback professional but positive.

---

## Accessibility & Touch Targets

- Minimum touch target: 44x44px (Tailwind: min-w-11, min-h-11)
- All interactive elements have clear focus states
- Adequate spacing between tappable elements (gap-4 minimum)
- Form labels always visible (no placeholder-only inputs)
- ARIA labels for icon-only buttons
- Sufficient contrast for all text (enforced via design system)

---

## Images

**Minimal Imagery Strategy**:
- **No hero images** - This is an app interface, not marketing
- **Iconography**: Use Heroicons (outline style for nav, solid for emphasis)
- **Empty States**: Simple illustrations (max h-48) for "No practice history yet"
- **Waveform**: Dynamic visualization, not static image
- **Avatar/Profile**: User uploaded or default initial circle

**Icon Library**: Heroicons via CDN - consistent 24x24px base size, scale to 32x32px or 48x48px for emphasis

---

## Mobile-Specific Considerations

- **Safe Areas**: Always account for iOS notch (safe-area-inset-top/bottom)
- **Landscape Mode**: Disable for practice sessions, allow for browsing
- **Pull to Refresh**: Implement on history/home screens
- **Swipe Gestures**: Back swipe navigation, card swipe to delete
- **Keyboard Management**: Auto-scroll focused input into view, dismiss on scroll
- **Haptic Feedback**: Subtle vibration on recording start/stop

---

This design creates a focused, achievement-driven educational app that respects the user's time while providing comprehensive feedback tools. The interface balances Duolingo's engaging patterns with the professional seriousness required for rhetoric training.