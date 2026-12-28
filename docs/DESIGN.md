# Traffic Law KH — Design

> **Status: draft for team review.** ✅ = decided together. 📝 = proposal, please approve or change.

## 1. Decisions so far

| Item | Decision | Status |
|---|---|---|
| Style | Dark blue + white: calm, official, trustworthy | ✅ |
| Font | Flutter default font (Kantumruy Pro dropped with Khmer, D-002) | ✅ |
| Figma frame | **390 × 844** (iPhone 14 size, fits most Android phones too) | ✅ |
| Prototype | Clickable Figma prototype, all 9 screens, due **Sun Nov 8** | ✅ |
| App language | English only | ✅ |

## 2. Colors 📝

All text/background pairs below pass **WCAG AA** (an accessibility rule: contrast of at least 4.5 to 1, so text is easy to read).

| Name | Hex | Use | Contrast |
|---|---|---|---|
| `primary` | `#0D2B55` | Top bar, primary buttons, headings | White text on it: 14.1 |
| `primaryLight` | `#1F4E8C` | Links, selected tab, progress bar fill | On white: 8.3 |
| `background` | `#FFFFFF` | Screen background | – |
| `surface` | `#F4F6FA` | Lesson cards, list tiles, explanation box | `primary` on it: 13.0 |
| `line` | `#D5DCE6` | Dividers, empty part of the score bar, locked badge, locked frames | Decoration only |
| `textMain` | `#1A1A1A` | Body text | On white: 17.4 |
| `textSub` | `#5B6573` | Secondary text, captions | On white: 5.9 |
| `correct` | `#1B7F3A` | Correct answer: border and icon on white | On white: 5.1 |
| `wrong` | `#C62828` | Wrong answer: border and icon on white | On white: 5.6 |
| `weak` | `#8A5A00` on `#FFF4D6` | "Weak topic" tag (under 70%) | 5.4 |

**Rule:** never use color alone to show right or wrong. Always add an icon too (✓ / ✗).

## 3. Typography (text styles) 📝

Line height 1.5 or more keeps long explanations easy to read.

| Style | Size | Weight | Line height | Use |
|---|---|---|---|---|
| `title` | 22 | SemiBold | 1.5 | Screen titles |
| `heading` | 18 | SemiBold | 1.5 | Card titles, question text |
| `body` | 16 | Regular | 1.6 | Normal text, answers, explanations |
| `label` | 14 | Medium | 1.5 | Buttons, chips, tags |
| `caption` | 13 | Regular | 1.5 | Small info ("Question 3/10") |

Minimum size: 13.

## 4. Spacing, shape, touch 📝

- **Spacing scale:** 4 · 8 · 12 · 16 · 24 · 32 (use only these numbers)
- **Screen side padding:** 16
- **Corner radius:** fully rounded (buttons), 12 (cards, answer options), 8 (chips, tags)
- **Touch targets:** at least **48 × 48** (easy to tap with a thumb)
- **Shadows:** none or very light. Use the `surface` color to separate cards. Quiz tiles and the quiz dashboard stay white.
- **Icons:** Material Icons (built into Flutter), outlined style

## 5. Reusable components 📝

| Component | Looks like | States | Used on |
|---|---|---|---|
| **Top bar** | `primary` background, white title, back arrow | – | All screens except Home |
| **Feature card** | Big card: icon + title + short line | default, pressed | Home |
| **List tile** | Number badge + title + › arrow | default, pressed | Chapter list |
| **Sign card** | `surface` square with the sign image only; the name is for screen readers | default, pressed | Lesson overview (sign lessons) |
| **Category chip** | Rounded label | selected (`primaryLight`), not selected | Sign categories |
| **Topic tile** | Topic name + progress bar + % + optional "weak" tag | not started, in progress, weak | Topic list, My Progress |
| **Answer option** | Full-width white box with text, or a white image card in a 2-column grid. No numbers. After answering, only the border and icon change. | default, **correct ✓** (green border), **wrong ✗** (red border), disabled | Question screen |
| **Explanation box** | `surface` box, 💡 icon, explanation text, "Law page 21" link (nice-to-have) | – | Question screen, mistakes list |
| **Primary button** | Full width, `primary`, white text, height 52 | enabled, disabled, pressed | Next, Start, Try again |
| **Secondary button** | White, `primary` border and text | enabled, pressed | My Progress, Reset |
| **Score summary** | Big "7 of 10", one line about passing, a solid bar with a "Pass" mark at 80%. Works for any number of questions. | passed, not passed | Quiz dashboard |
| **Review tile** | Question text + › arrow, thin line below. No red. | to review, reviewed (grey with ✓) | Quiz dashboard |
| **Lesson card tile** | `surface` box: card title and a 2-line preview. | default, pressed | Lesson overview |
| **Badge image** | One picture for each quiz, from `imagePath` of the quiz in the JSON, files in `assets/badge/`: round badge, one color per topic, one icon per lesson (Material Icons). No picture: `primary` with a trophy. Locked: `line` color with a lock. The screen gives the size. | earned, locked | Pass screen, quiz dashboard, Badges |
| **Badge tile** | Card with a border: badge image, quiz title, then the score or "Locked". 3 in a row, 8 apart. | earned, locked | Badges |
| **Certificate card** | Double frame, title, name on a line. Locked: grey, "Your name", and what is left to do. Earned: `primary` frame, holder name, practice-only text. | locked, earned | Badges |
| **Empty state** | Icon + short message + one button | – | My Progress (no results), errors |
| **Confirm dialog** | Title + message + Cancel / Confirm | – | Quit quiz, reset progress |

## 6. Screens (wireframes) 📝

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
│  │ 30 km/h                │  │  answer option
│  └────────────────────────┘  │
│  ┌────────────────────────┐  │
│  │ 40 km/h             ✓  │  │  correct (green border)
│  └────────────────────────┘  │
│  ┌────────────────────────┐  │
│  │ 60 km/h             ✗  │  │  user's wrong choice (red border)
│  └────────────────────────┘  │
│  ┌ 💡 ───────────────────┐   │
│  │ Explanation text …     │   │  shows after answering
│  └────────────────────────┘   │
│  [          Next          ]   │  disabled until answered
└──────────────────────────────┘
```
(The answers here are only examples. Use real law content.)

### 1. Home
```
┌──────────────────────────────┐
│  Traffic Law KH              │
│  Learn the rules of the road │
│  ┌────────────────────────┐  │
│  │ 📖  Law                 │  │  feature card
│  └────────────────────────┘  │
│  ┌────────────────────────┐  │
│  │ 🚸  Road Signs          │  │
│  └────────────────────────┘  │
│  ┌────────────────────────┐  │
│  │ ✅  Quiz                │  │
│  └────────────────────────┘  │
└──────────────────────────────┘
```

### 2. Chapter list → 3. PDF reader
```
┌──────────────────────────────┐   ┌──────────────────────────────┐
│ ←  Traffic Law (2017)        │   │ ←  Chapter 3       p. 21/80  │
│ ┌──┐                         │   │                              │
│ │1 │ General provisions   ›  │   │      (PDF page, scroll       │
│ └──┘                         │   │       and pinch zoom)        │
│ ┌──┐                         │   │                              │
│ │2 │ …                    ›  │   │                              │
│ └──┘                         │   │                              │
└──────────────────────────────┘   └──────────────────────────────┘
```

### 4. Sign categories → 5. Sign detail
```
┌──────────────────────────────┐   ┌──────────────────────────────┐
│ ←  Road Signs                │   │ ←  Sign                      │
│ (Warning)(Ban)(Must)(Info)   │   │      ┌──────────────┐        │
│ ┌──────┐ ┌──────┐ ┌──────┐   │   │      │  big image   │        │
│ │ img  │ │ img  │ │ img  │   │   │      └──────────────┘        │
│ │ name │ │ name │ │ name │   │   │  Name (heading)              │
│ └──────┘ └──────┘ └──────┘   │   │  Meaning (body)              │
└──────────────────────────────┘   └──────────────────────────────┘
```

### 6. Topic list → 8. Result
```
┌──────────────────────────────┐   ┌──────────────────────────────┐
│ ←  Quiz                      │   │          Your score          │
│ [   📊 My Progress        ]  │   │            7 / 10            │
│ Speed          ▓▓▓▓░  80% ›  │   │             70%              │
│ Right of way   ▓▓░░░  45%    │   │                              │
│                [weak]     ›  │   │ [        Try again        ]  │
│ Parking        not started › │   │ [       My Progress       ]  │
└──────────────────────────────┘   └──────────────────────────────┘
```

### 8b. Quiz dashboard → Review
```
┌──────────────────────────────┐   ┌──────────────────────────────┐
│ Traffic Law Quiz             │   │ ←  Review                    │
│ 7 of 10                      │   │ (picture, only if set)       │
│ Not passed yet. You need 8.. │   │ Question text                │
│ ▓▓▓▓▓▓▓▓▓▓▓▓▓▓░░|░░░         │   │ [ answers: list, or 2-column │
│                Pass          │   │   grid when they are images ]│
│ (X) Badge, only when earned  │   │ 💡 Explanation               │
│ Questions to review   3 left │   │                              │
│ Question text              › │   │ [     Mark as reviewed     ] │
│ ✓ Reviewed (1)             ⌄ │   └──────────────────────────────┘
│ [        Try again         ] │
└──────────────────────────────┘
```
- "Mark as reviewed" moves the question to "Reviewed". Back does not mark it. A new attempt starts a new list.
- "Try again" is outlined while mistakes are left, filled when all are reviewed.
- The score, bar and review list always show the latest attempt.
- The badge is given as soon as the learner passes and is never lost. It keeps the attempt that earned it: "Earned on attempt 2 with 9 of 10".
- Failed retry after the badge: "Attempt 3. Below the 8 needed to pass.", never "Not passed yet".
- Before the first quiz: number of questions, time, pass score, and "Start quiz".

### 8c. Badges → Badge details
```
┌──────────────────────────────┐   ┌──────────────────────────────┐
│ Badges                       │   │ (Badges, dimmed)             │
│ Total XP                     │   │┌────────────────────────────┐│
│ 2625                         │   ││           (lock)           ││
│ ▬▬▬ ▬▬▬ ▬▬▬ ─── ─── ───      │   ││      Road signs Badge      ││
│ 3 of 6 badges                │   ││  Get 8 of 10 right in this ││
├──────────────────────────────┤   ││  quiz to earn the badge.   ││
│ Your badges                  │   ││ [       Go to quiz       ] ││
│ ┌──────┐ ┌────────┐ ┌──────┐ │   │└────────────────────────────┘│
│ │ (X)  │ │  (X)   │ │ (X)  │ │   └──────────────────────────────┘
│ │Speed │ │Right of│ │Park- │ │
│ │      │ │  way   │ │ing   │ │
│ │9of10 │ │ 9of10  │ │9of10 │ │
│ └──────┘ └────────┘ └──────┘ │
│ (3 more cards, locked)       │
│ Certificate                  │
│ ╔══════════════════════════╗ │
│ ║ (lock) Certificate of    ║ │
│ ║        Completion        ║ │
│ ║        Your name         ║ │
│ ║     ───────────────      ║ │
│ ║ Pass 3 more quizzes,     ║ │
│ ║ then the final exam.     ║ │
│ ╚══════════════════════════╝ │
└──────────────────────────────┘
```
- The top bar goes on into a `primary` header with the XP and a road line: one dash for each badge, white when earned.
- A tab in the bottom bar. Not linked from the quiz dashboard.
- Locked badge of a quiz not reached yet: "Finish the steps before this quiz on the roadmap first."
- Every locked badge has the button "Show on roadmap": Home slides to that quiz, open or not. It does not open the quiz.
- One badge for each quiz. XP comes only from quizzes. No streak.
- Earned badge details: "Earned with 9 of 10 on 25/12/2026" and "Close".

### 9. My Progress
```
┌──────────────────────────────┐
│ ←  My Progress               │
│ Score per topic              │
│ Speed          ▓▓▓▓░  80%    │
│ Right of way   ▓▓░░░  45% weak
│ My mistakes (4)              │
│ [   Practice my mistakes   ] │
│ ┌────────────────────────┐   │
│ │ Q: …                    │   │
│ │ ✓ Correct: …            │   │
│ │ 💡 Explanation …        │   │
│ └────────────────────────┘   │
│               [Reset progress]│
└──────────────────────────────┘
Empty state: "No results yet" + [Start a quiz]
```

### 10a. Lesson overview → Lesson card stack
```
┌──────────────────────────────┐
│ ←  Lesson title           ✓  │
│ ┌──────────────────────────┐ │
│ │ Card title               │ │
│ │ Preview, 2 lines at most │ │
│ └──────────────────────────┘ │
│ ┌──────────────────────────┐ │
│ │ Card title               │ │
│ │ Preview, 2 lines at most │ │
│ └──────────────────────────┘ │
└──────────────────────────────┘
```
Sign lesson (every card has a picture): a grid, 3 per row.
```
┌──────────────────────────────┐
│ ←  Lesson title           ✓  │
│ ┌──────┐ ┌──────┐ ┌──────┐   │
│ │ sign │ │ sign │ │ sign │   │
│ └──────┘ └──────┘ └──────┘   │
│ ┌──────┐ ┌──────┐ ┌──────┐   │
│ │ sign │ │ sign │ │ sign │   │
│ └──────┘ └──────┘ └──────┘   │
└──────────────────────────────┘
```
- Pictures on some cards only: the list.
- All cards in law order. ✓ in the top bar = the lesson is finished. Nothing there before.
- Tap a card: swiping starts at that card, then all the other cards. Same for a review.
- Leaving halfway: the round is not kept, it starts again with every card.
- 0 cards: "No cards yet".

### 10. Lesson card stack
```
┌──────────────────────────────┐
│ ←  Lesson title      [ 2 / 8 ]│
│                              │
│   ┌──────────────────────┐   │
│   │ Article 5            │   │
│   │ [ image, only if set ]│  │
│   │ Card title           │   │
│   │ Card body text …     │   │
│   │ (scrolls if long)    │   │
│   └──────────────────────┘   │
│ [  Know  ]  [ Don't know ]   │
│  swipe left = known          │
│  swipe right = back of stack │
└──────────────────────────────┘
Card: centered box, max width 360, 60% of screen height.
Swipe: the card follows the finger and tilts; the next card shows behind it.
Let go before the card has moved 80 px (speed does not count): the card springs back.
Buttons: Know (left), Don't know (right). A tap slides the card to that side. Hidden when the stack is empty.
No card left (last card swiped left or Know): lesson is done, once, then "All cards known" + [Back]
Opened from the overview (10a): the tapped card first, then the rest in law order
Empty (0 cards, or no card left): "All cards known" + [Back]
Missing image: grey icon placeholder
```

## 7. Figma file structure

- **Page "Styles":** color styles + text styles (section 2 and 3)
- **Page "Components":** all components from section 5, with variants for states
- **Page "Screens":** 9 screens + empty and error states
- **Prototype:** starting point = Home

## 8. Open questions for our next design talk
1. Approve the color hex values? (Section 2)
2. ~~Answer letters~~ — decided: none (was 1 2 3 4).
3. App icon and name on the home screen: "Traffic Law KH" or a Khmer name?
4. Sign categories: what are the exact official category names from your source?
