# SmartDress

SmartDress is a context-aware outfit recommendation prototype.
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

## Report

The documentation is in [`report/`](./report/) (source: `report/main.typ`, PDF: `report/main.pdf`).
