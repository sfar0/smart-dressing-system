# SmartDress API Contract

The Express API is the boundary between the frontend and recommendation
logic. The frontend consumes the response and does not calculate a second
result locally.

## Recommendation

```http
POST /api/recommendations
Content-Type: application/json
```

For this static prototype, each recommendation request sends the selected
scenario ID. The backend loads the corresponding scenario, wardrobe, and
current profile data.

```http
POST /api/recommendations
```

### Request body

```json
{
  "scenarioId": "rainy-interview"
}
```

The scenario ID is the recommendation input. Scenario data remains on the
backend.

### Success response

```json
{
  "status": "acceptable_with_warning",
  "scenario": {
    "id": "rainy-interview",
    "name": "Rainy interview"
  },
  "situation": {
    "eventType": "interview",
    "activity": "formal",
    "temperature": "cold",
    "precipitation": "rainy"
  },
  "outfit": {
    "top": {},
    "bottom": {},
    "outerLayer": {},
    "shoes": {}
  },
  "score": {
    "final": 78,
    "itemAverage": 80,
    "compatibility": 6
  },
  "warnings": [
    "No clean waterproof coat was available."
  ],
  "explanation": "A clean water-resistant coat was selected instead."
}
```

The exact clothing objects are returned by the backend so the frontend can
render names, attributes, and image paths without duplicating data access.

## Replacement

```http
POST /api/recommendations/replacements
Content-Type: application/json
```

Request body:

```json
{
  "scenarioId": "rainy-interview",
  "category": "outerLayer",
  "itemId": "gray-wool-coat"
}
```

The backend loads the scenario and interprets its context, keeps the
situation and other outfit items unchanged, recalculates the complete outfit,
and returns the same response shape.

## Complete outfit alternative

```http
POST /api/recommendations/alternatives
Content-Type: application/json
```

```json
{
  "scenarioId": "rainy-interview",
  "excludedIds": [
    "gray-wool-sweater",
    "dark-formal-trousers",
    "brown-ankle-boots",
    "gray-wool-coat"
  ]
}
```

The backend excludes the current items while recalculating. This endpoint
can change items across multiple categories and returns a complete alternative
outfit rather than replacing only one category.

## Status values

```text
complete
acceptable_with_warning
blocked
```

The backend determines the status. The frontend only displays it.

## Wardrobe status lifecycle

The interface can manually mark a clean item dirty, send a dirty item to
laundry, and mark an in-laundry item clean:

```http
PATCH /api/wardrobe/:itemId/status
Content-Type: application/json

{ "status": "dirty" }
```

The supported transitions are `clean` → `dirty` → `inLaundry` → `clean`.
Manually marking an item dirty does not change its last-worn date. The
separate `POST /api/wardrobe/worn` operation marks all selected clean outfit
items dirty and updates their last-worn dates using simulated time.

## Profile preferences

The Preferences screen updates the user's preferred style and selected colors
through:

```http
PATCH /api/profile
Content-Type: application/json

{
  "preferredStyle": "casual",
  "preferredColors": ["blue", "black"]
}
```

Either field may be updated independently. Supported styles are `classic`,
`casual`, and `sporty`; supported colors are `beige`, `black`, `blue`, `brown`,
`gray`, `green`, `navy`, and `white`. An empty color list is allowed. Updated
preferences are used by subsequent recommendations and are held in server
memory until restart, like wardrobe status changes.

## Errors

### Invalid request

```http
400 Bad Request
```

```json
{
  "error": {
    "code": "INVALID_REQUEST",
    "message": "A valid scenarioId is required."
  }
}
```

The frontend must show an explicit error state instead of silently using a
local or outdated recommendation.

## Supporting data endpoints

The presentation layer uses these endpoints to populate and update the
interface:

```http
GET /api/scenarios
GET /api/wardrobe
GET /api/profile
GET /api/health
PATCH /api/profile
```

The recommendation rules are not exposed through these endpoints. They remain
inside the backend domain and application services.
