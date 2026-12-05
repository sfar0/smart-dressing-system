# SmartDress

SmartDress is a mobile-first context-aware outfit recommendation prototype.
It selects an outfit from the user's wardrobe based on the current situation
(agenda, weather, time) and user preferences.

## Run

```bash
cd server
npm install
npm start
```

Open `http://localhost:3000`. The Express app serves both the frontend and the
`/api` endpoints.

Run tests:

```bash
cd server
npm test
```

## How it works

```text
Scenario/context data → context interpretation → outfit scoring
→ recommendation + warnings → JSON API → UI
```

- Backend: Express API, rule-based context interpretation and scoring.
- Frontend: static HTML/CSS/vanilla JS that renders API responses.
- Data: JSON files for scenarios, wardrobe, and profile (simulated context).

## Project structure

```text
ihm/
├── index.html          # Frontend UI
├── styles.css
├── js/ui.js            # UI rendering / API client
├── server/
│   ├── app.js
│   ├── routes/         # API routes
│   ├── controllers/    # Request handling
│   ├── services/       # Recommendation orchestration
│   ├── domain/         # Context + scoring rules
│   ├── repositories/   # JSON data access
│   ├── data/           # Scenarios, wardrobe, profile
│   └── test/           # Automated tests
└── report/             # Project report (Typst/PDF)
```

## Demo scenarios

- Rainy interview
- Hot lecture day
- Busy agenda
- Unavailable clothing
- Weather unavailable
- Changing activity and weather

## Report

The detailed problem statement, context model, HMI design, and evaluation are
in [`report/`](./report/) (source: `report/main.typ`, PDF: `report/main.pdf`).
