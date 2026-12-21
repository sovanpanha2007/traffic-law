# Traffic Law KH — Design

> **Status: draft for team review.** ✅ = decided together. 📝 = proposal, please approve or change.

## 1. Decisions so far

| Item | Decision | Status |
|---|---|---|
| Style | White + one strong blue: clean, formal, premium. Rounded light-gray cards, little text (see Look and feel). Chosen 21 Dec 2026, replaces "dark blue + white" | ✅ |
| Font | **Kantumruy Pro** (Khmer and English), files bundled in the app | ✅ |
| Figma frame | **390 × 844** (iPhone 14 size, fits most Android phones too) | ✅ |
| Prototype | Clickable Figma prototype, all 9 screens, due **Sun Nov 8** | ✅ |
| App language | Khmer only (English is a nice-to-have) | ✅ |

## 2. Colors 📝

All text/background pairs below pass **WCAG AA** (an accessibility rule: contrast of at least 4.5 to 1, so text is easy to read).

| Name | Hex | Use | Contrast |
|---|---|---|---|
| `primary` | `#1F5EFF` | Buttons, icons, progress ring and bars, selected tab, "Continue" card | White on it: 5.1 · On white: 5.1 · On `surface`: 4.6 |
| `background` | `#FFFFFF` | Screen background | – |
| `surface` | `#F2F4F7` | Cards, answer options, pills (timer, XP) | `textMain` on it: 17.1 |
| `line` | `#E3E7EE` | Dividers, empty part of bars and ring, phone-frame border | Not for text |
| `textMain` | `#111111` | Titles and body text | On white: 18.9 |
| `textSub` | `#5B6573` | Labels under numbers, captions | On white: 5.9 · On `surface`: 5.4 |
| `correct` | `#17803D` solid fill, white text + ✓ | Correct answer | White on it: 5.0 |
| `wrong` | `#C62F35` solid fill, white text + ✗ | Wrong answer | White on it: 5.4 |
| `weak` | `#8A5A00` solid fill, white text | "Weak topic" tag (under 70%) | White on it: 5.9 |

**Solid colors only.** No tinted (pale) backgrounds for status. Correct, wrong and weak are solid fills with white text and icon.

**Rule:** never use color alone to show right or wrong. Always add an icon too (✓ / ✗).

### Look and feel 📝

The learner should feel they are in an official, premium app: clean, calm, formal. Not playful. Style reference: a modern profile screen (big rounded cards, one accent color, numbers with small labels), in light mode.

- **Color:** white screen, `surface` cards, one accent: `primary` blue. Status colors only on answers and tags. No second accent.
- **Minimal text:** show a number or icon with a short label under it (e.g. "85%" / "Quiz"). Short titles. No long sentences on main screens.
- **Cards:** rounded `surface` cards, no border, no shadow. The main action is one solid `primary` card or button per screen (e.g. "Continue").
- **No decoration:** no gradients, glow, cartoon images, emoji or confetti. Flat solid fills.
- **Type:** Kantumruy Pro only. Few weights (Regular, Medium, SemiBold). No all-caps.
- **Icons:** one outlined icon set, in `primary` or `textMain`.
- **Tone of copy:** polite, formal Khmer. Short, clear sentences. No slang or exclamation marks.
- **Rewards (badges, certificate):** simple line icons in `primary`, like an official seal.

## 3. Typography (text styles) 📝

Khmer has vowels and subscript letters above and below the line, so it needs **more line height** than English. Use 1.5 or more, or the letters get cut off.

| Style | Size | Weight | Line height | Use |
|---|---|---|---|---|
| `title` | 22 | SemiBold | 1.5 | Screen titles |
| `heading` | 18 | SemiBold | 1.5 | Card titles, question text |
| `body` | 16 | Regular | 1.6 | Normal text, answers, explanations |
| `label` | 14 | Medium | 1.5 | Buttons, chips, tags |
| `caption` | 13 | Regular | 1.5 | Small info ("Question 3/10") |

Minimum size: 13. Never write Khmer below 13 pt.

## 4. Spacing, shape, touch 📝

- **Spacing scale:** 4 · 8 · 12 · 16 · 24 · 32 (use only these numbers)
- **Screen side padding:** 16
- **Corner radius:** 20 (cards, main buttons), 16 (answer options), pill / full round (timer, XP, tags), 32 (phone frame in Figma)
- **Touch targets:** at least **48 × 48** (easy to tap with a thumb)
- **Shadows:** none. Use the `surface` color to separate cards from the white screen.
- **Icons:** Material Icons (built into Flutter), outlined style

## 5. Reusable components 📝

| Component | Looks like | States | Used on |
|---|---|---|---|
| **Top bar** | `primary` background, white title, back arrow | – | All screens except Home |
| **Bottom nav** | 3 tabs: Home, Badges, Dashboard | selected, not selected | All main screens |
| **Roadmap node** | Round icon (📖 lesson, ✅ quiz, 📜 final certificate) on a path | done ✓, open, locked 🔒 | Home |
| **Badge tile** | Badge picture + quiz name | earned, locked | Badges |
| **Progress ring** | Circle with % in the middle | – | Dashboard |
| **Topic tile** | Topic name + progress bar + % + optional "weak" tag | not started, in progress, weak | Dashboard |
| **Answer option** | Full-width box with letter (ក ខ គ ឃ) + text | default, selected, **correct ✓**, **wrong ✗**, disabled | Question screen |
| **Explanation box** | `surface` box, 💡 icon, explanation text, "Law page 21" link (nice-to-have) | – | Question screen |
| **Primary button** | Full width, `primary`, white text, height 52 | enabled, disabled, pressed | Next, Start, Try again |
| **Secondary button** | White, `primary` border and text | enabled, pressed | Try again, Reset |
| **Empty state** | Icon + short message + one button | – | Dashboard (no results), errors |
| **Confirm dialog** | Title + message + Cancel / Confirm | – | Quit quiz, reset progress |

## 6. Screens (wireframes) 📝

In the app, all labels are in Khmer. They are written in English here so both of us can review quickly.

### Flagship screen: Question (design this first, Thu Nov 5)

```
┌──────────────────────────────┐
│ ←  Speed              3 / 10 │  top bar
│ ▓▓▓▓▓▓░░░░░░░░░░░░░░░░░░░░░ │  progress bar
│                              │
│  What is the speed limit for │  heading
│  cars in a city?             │
│  ┌────────────────────────┐  │
│  │      (optional image)  │  │
│  └────────────────────────┘  │
│  ┌────────────────────────┐  │
│  │ ក  30 km/h              │  │  answer option
│  └────────────────────────┘  │
│  ┌────────────────────────┐  │
│  │ ខ  40 km/h          ✓  │  │  correct (green)
│  └────────────────────────┘  │
│  ┌────────────────────────┐  │
│  │ គ  60 km/h          ✗  │  │  user's wrong choice (red)
│  └────────────────────────┘  │
│  ┌ 💡 ───────────────────┐   │
│  │ Explanation text …     │   │  shows after answering
│  └────────────────────────┘   │
│  [          Next          ]   │  disabled until answered
└──────────────────────────────┘
```
(The answers here are only examples. Use real law content.)

### App shell: bottom navigation (3 tabs)
`Home` (the roadmap) · `Badges` · `Dashboard`. There is no separate Law, Signs or Library screen: law text and signs appear **only inside lesson points on the roadmap**.

### 1. Home = roadmap
```
┌──────────────────────────────┐
│  Traffic Law KH        ⭐ XP │
│  ── Topic 1: General rules ──│  topic section
│        (📖)                  │  lesson point ✓ done
│          \                   │
│          (📖)                │  lesson point, open
│          /                   │
│        (✅)  🔒              │  quiz point, locked
│  ── Topic 2: … ─────────────│
│        (📖)  🔒              │
│          …                   │
│        (📜)  🔒              │  final certificate point (last)
├──────────────────────────────┤
│  🏠 Home   🏅 Badges   📊 Dashboard │  bottom nav
└──────────────────────────────┘
```
- The roadmap is a path of **points**. A point is a **lesson point** (📖) or a **quiz point** (✅). The **last point** of the roadmap is the **final certificate point** (📜).
- Each topic is a section of the path. Signs are not a separate point: they are content inside lesson points.
- Node states: done ✓, open, locked 🔒. Points unlock in order (`isAvailable`).
- Tapping a lesson point opens its categories. Tapping a quiz point opens the quiz dashboard. Tapping the final certificate point opens the final exam.
- **Current point:** the furthest learning point the learner has reached. Home opens scrolled to it and marks it as current. The Dashboard "Continue learning" goes to the same point.

### 2. Lesson point → categories → lesson details
```
┌──────────────────────────────┐   ┌──────────────────────────────┐
│ ←  General rules     ( 40% ) │   │ ←  General rules        3/8  │
│  ✓ Category 1                │   │  Title / question            │
│  ✓ Category 2                │   │  Description / answer        │
│    Category 3             ›  │   │  (optional image)            │
│    …                         │   │ [ ‹ Back ]      [ Next › ]   │
└──────────────────────────────┘   └──────────────────────────────┘
```
- The categories screen lists the point's categories, with a progress ring and ✓ on each viewed one.
- Tapping a category opens its lesson details ("3/8", Back / Next). Opening it marks it viewed. The point is **done when every category is viewed** (no "Done" button).
- Traffic signs are shown here too, as categories / lesson details with images.

### 3. Final certificate point (last point of the roadmap)
- Opens after every quiz point before it is passed. It leads to the final exam (1 hour), then the certificate.
- Final exam and certificate screens: not designed yet.

### 4. Quiz point → quiz dashboard → questions → Pass / Fail
```
┌──────────────────────────────┐   ┌──────────────────────────────┐
│ ←  Speed quiz                │   │ ←  Speed      ⏱ 08:12   3/10 │
│  Attempts: 2                 │   │  Question text or image      │
│  Last: 70% · +XP 150         │   │  ┌ ក answer (text/image) ┐   │
│  ✓ 7  ✗ 3                    │   │  ┌ ខ …                  ┐   │
│  Wrong answers               │   │  …                           │
│  · Question …     review ›   │   │ [          Next          ]   │
│ [      Attempt quiz       ]  │   └──────────────────────────────┘
└──────────────────────────────┘
```
- Opening a quiz step first checks that it is unlocked.
- One question per page, with the timer. Three question types: text → text answers, image → text answers, text → image answers.
- **Wrong answer "review ›"** opens the related lesson content and marks that wrong answer as **reviewed**.
- **Time up** → the quiz is submitted automatically → Pass or Fail.
- **Back during a quiz** → "Quit quiz?" dialog. Quitting does **not** count as an attempt.

```
Pass                                 Fail
┌──────────────────────────────┐   ┌──────────────────────────────┐
│           🏅 Badge title      │   │            6 / 10            │
│            8 / 10   80%       │   │             60%              │
│ [      Receive badge      ]  │   │ [       View board        ]  │
└──────────────────────────────┘   │ [     Review content      ]  │
                                     └──────────────────────────────┘
```
- **Receive badge** → the next point unlocks → back to the roadmap.
- **View board** → the quiz dashboard. **Review content** → the learning point before this quiz.
- A passed quiz can be retaken (see the XP rule in `.claude/docs/decisions.md`).

### 5. Badges tab
```
┌──────────────────────────────┐
│  Badges                      │
│  ⭐ Total XP 3,250             │
│  ┌────┐ ┌────┐ ┌────┐        │
│  │ 🏅 │ │ 🏅 │ │ 🔒 │        │  one badge per passed quiz
│  └────┘ └────┘ └────┘        │
│  📜 Certificate              │  after passing the final exam
└──────────────────────────────┘
```
- Unlocked badge → details (score, Close). Locked badge → "Acquire badge" → its quiz.
- Final exam and certificate screens: not designed yet (see Final certificate point).

### 6. Dashboard tab
```
┌──────────────────────────────┐
│  Dashboard                   │
│        ( 62% )               │  overall progress ring
│  Topics 3/8 · Quizzes 5/8 · XP │
│  Quiz performance            │
│  Accuracy 78% · Answered 90  │
│  Correct 70 · Wrong 20       │
│  Per topic                   │
│  Speed         ▓▓▓▓░  80%    │
│  Right of way  ▓▓░░░  45%    │
└──────────────────────────────┘
Empty state: "No results yet" + [Start learning]
```
- Tap the progress ring → "You are at point X" + [Continue learning] → the roadmap at the current point.
- Tap a topic bar → its badge + [Retake quiz] → that topic's quiz.

Streaks: skipped for now (not on the Badges tab in the MVP).
TODO: what does "weak" mean on the Dashboard per-topic bars?

## 7. Figma file structure

- **Page "Styles":** color styles + text styles (section 2 and 3)
- **Page "Components":** all components from section 5, with variants for states
- **Page "Screens":** 9 screens + empty and error states
- **Prototype:** starting point = Home

## 8. Open questions for our next design talk
1. Approve the color hex values? (Section 2)
2. Answer letters: Khmer **ក ខ គ ឃ** or **1 2 3 4**?
3. App icon and name on the home screen: "Traffic Law KH" or a Khmer name?
4. Sign categories: what are the exact official category names from your source?
