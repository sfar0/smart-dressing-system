const test = require("node:test");
const assert = require("node:assert/strict");
const { createApp } = require("../app");
const scenarioData = require("../data/scenarios.json");
const { isRankWorseThanTopHalf } = require("../domain/scoring");

let server;
let baseUrl;
let clockNow = Date.UTC(2026, 10, 26, 8, 0, 0);

test.before(async () => {
  server = createApp({
    now: () => clockNow,
    minutesPerSecond: 60,
    logger: { logRecommendation() {} },
  }).listen(0);
  await new Promise((resolve) => server.once("listening", resolve));
  baseUrl = `http://127.0.0.1:${server.address().port}`;
});

test.after(() => {
  server.close();
});

test("returns a recommendation for every scenario", async () => {
  const scenariosResponse = await fetch(`${baseUrl}/api/scenarios`);
  const scenarios = await scenariosResponse.json();
  assert.equal(scenarios.length, Object.keys(scenarioData).length);

  for (const scenario of scenarios) {
    const scenarioDefinition = Object.values(scenarioData).find(({ id }) => id === scenario.id);
    assert.ok(scenarioDefinition.agenda.length >= 3, `${scenario.id} should have multiple events`);
    if (scenarioDefinition.weather || scenarioDefinition.weatherTimeline) {
      assert.ok(
        scenarioDefinition.weatherTimeline?.length >= 2,
        `${scenario.id} should have multiple weather readings`,
      );
      const distinctReadings = new Set(
        scenarioDefinition.weatherTimeline.map(({ weather }) =>
          `${weather.temperature}:${weather.rainProbability}`),
      );
      assert.ok(distinctReadings.size >= 2, `${scenario.id} weather should change`);
      for (const entry of scenarioDefinition.weatherTimeline) {
        assert.ok(entry.weather && Number.isFinite(entry.weather.temperature));
        assert.ok(Number.isFinite(entry.weather.rainProbability));
      }
    } else {
      assert.equal(scenarioDefinition.id, "weather-unavailable");
    }
    const response = await fetch(`${baseUrl}/api/recommendations`, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ scenarioId: scenario.id }),
    });
    const recommendation = await response.json();
    assert.equal(response.status, 200);
    assert.equal(recommendation.scenario.id, scenario.id);
    assert.ok(["complete", "acceptable_with_warning", "blocked"].includes(recommendation.status));
  }
});

test("rejects missing scenario IDs", async () => {
  const response = await fetch(`${baseUrl}/api/recommendations`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({}),
  });
  const body = await response.json();
  assert.equal(response.status, 400);
  assert.equal(body.error.code, "INVALID_REQUEST");
});

test("reports missing weather fields and returns a warning status", async () => {
  const response = await fetch(`${baseUrl}/api/recommendations`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ scenarioId: "weather-unavailable" }),
  });
  const recommendation = await response.json();

  assert.equal(response.status, 200);
  assert.ok(["acceptable_with_warning", "blocked"].includes(recommendation.status));
  assert.deepEqual(recommendation.situation.missingContext, ["temperature", "rain probability"]);
  assert.match(recommendation.warnings.join(" "), /Weather missing: temperature and rain probability/);
});

test("warns only below the top 50% rank", () => {
  assert.equal(isRankWorseThanTopHalf(2, 4), false);
  assert.equal(isRankWorseThanTopHalf(3, 4), true);
  assert.equal(isRankWorseThanTopHalf(50, 100), false);
  assert.equal(isRankWorseThanTopHalf(51, 100), true);
  assert.equal(isRankWorseThanTopHalf(1, 1), false);
});

test("weather timeline changes temperature and rain probability with simulated time", async () => {
  const initialWardrobeResponse = await fetch(`${baseUrl}/api/wardrobe`);
  const initialWardrobe = await initialWardrobeResponse.json();
  const firstResponse = await fetch(`${baseUrl}/api/recommendations`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ scenarioId: "changing-activity" }),
  });
  const first = await firstResponse.json();

  assert.equal(first.situation.currentTime, "08:00");
  assert.equal(first.situation.weather.temperature.temperature, 18);
  assert.equal(first.situation.weather.precipitation.rainProbability, 10);

  clockNow += 3000;
  const secondResponse = await fetch(`${baseUrl}/api/recommendations`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ scenarioId: "changing-activity" }),
  });
  const second = await secondResponse.json();
  assert.equal(second.situation.currentTime, "11:00");
  assert.equal(second.situation.referenceEvent.type, "interview");
  assert.equal(second.situation.referenceEvent.state, "upcoming");
  assert.equal(second.situation.weather.temperature.temperature, 18);
  assert.equal(second.situation.weather.precipitation.rainProbability, 35);

  clockNow += 3000;
  const thirdResponse = await fetch(`${baseUrl}/api/recommendations`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ scenarioId: "changing-activity" }),
  });
  const third = await thirdResponse.json();
  assert.equal(third.situation.currentTime, "14:00");
  assert.equal(third.situation.referenceEvent.type, "interview");
  assert.equal(third.situation.referenceEvent.state, "inProgress");
  assert.equal(third.situation.weather.temperature.temperature, 7);
  assert.equal(third.situation.weather.precipitation.rainProbability, 80);

  clockNow += 4000;
  const fourthResponse = await fetch(`${baseUrl}/api/recommendations`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ scenarioId: "changing-activity" }),
  });
  const fourth = await fourthResponse.json();
  assert.equal(fourth.situation.currentTime, "18:00");
  assert.equal(fourth.situation.referenceEvent.type, "sport");
  assert.equal(fourth.situation.weather.temperature.temperature, 30);
  assert.equal(fourth.situation.weather.precipitation.rainProbability, 0);

  const wornItemIds = Object.values(fourth.outfit).map((item) => item.id);
  const wornResponse = await fetch(`${baseUrl}/api/wardrobe/worn`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ scenarioId: "changing-activity", itemIds: wornItemIds }),
  });
  const worn = await wornResponse.json();
  assert.equal(wornResponse.status, 200);
  assert.ok(worn.items.every((item) => item.status === "clean"));

  const resetResponse = await fetch(`${baseUrl}/api/scenarios/reset`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ scenarioId: "changing-activity" }),
  });
  const reset = await resetResponse.json();
  assert.equal(resetResponse.status, 200);
  assert.equal(reset.situation.currentTime, "08:00");
  assert.equal(reset.situation.referenceEvent.type, "lecture");
  assert.equal(reset.situation.weather.temperature.temperature, 18);
  const resetWardrobe = new Map(reset.wardrobe.map((item) => [item.id, item]));
  for (const initialItem of initialWardrobe) {
    assert.equal(resetWardrobe.get(initialItem.id).status, initialItem.status);
    assert.equal(resetWardrobe.get(initialItem.id).lastWorn, initialItem.lastWorn);
  }
});

test("warns when the rainy outfit does not include a waterproof layer", async () => {
  const response = await fetch(`${baseUrl}/api/recommendations`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ scenarioId: "rainy-interview" }),
  });
  const recommendation = await response.json();
  const warnings = recommendation.warnings.join(" ");

  assert.equal(response.status, 200);
  assert.notEqual(recommendation.outfit.outerLayer.id, "navy-waterproof-coat");
  assert.match(warnings, /No clean waterproof coat was available/);
  assert.doesNotMatch(warnings, /Navy waterproof coat/);
  assert.doesNotMatch(warnings, /75th-percentile|suitability threshold|rank \d+ of \d+/);
});

test("shows one generic wardrobe note for multiple dirty clothing fallbacks", async () => {
  const itemsToMarkDirty = [
    "gray-wool-sweater",
    "white-oxford-shirt",
    "dark-formal-trousers",
    "beige-chinos",
    "brown-ankle-boots",
    "black-formal-shoes",
  ];
  const markedDirty = [];

  try {
    for (const itemId of itemsToMarkDirty) {
      const response = await fetch(`${baseUrl}/api/wardrobe/${itemId}/status`, {
        method: "PATCH",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ status: "dirty" }),
      });
      assert.equal(response.status, 200);
      markedDirty.push(itemId);
    }

    const response = await fetch(`${baseUrl}/api/recommendations`, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ scenarioId: "rainy-interview" }),
    });
    const recommendation = await response.json();
    const fallbackWarnings = recommendation.warnings.filter((warning) =>
      warning === "We chose the best clean clothes available. Please check your wardrobe for dirty clothes.");

    assert.equal(response.status, 200);
    assert.deepEqual(fallbackWarnings, [
      "We chose the best clean clothes available. Please check your wardrobe for dirty clothes.",
    ]);
    assert.match(recommendation.warnings.join(" "), /No clean waterproof coat was available/);
  } finally {
    for (const itemId of markedDirty) {
      await fetch(`${baseUrl}/api/wardrobe/${itemId}/status`, {
        method: "PATCH",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ status: "inLaundry" }),
      });
      await fetch(`${baseUrl}/api/wardrobe/${itemId}/status`, {
        method: "PATCH",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ status: "clean" }),
      });
    }
  }
});

test("does not count the outer layer toward the two-item wardrobe warning", async () => {
  const itemsToMarkDirty = [
    "gray-wool-sweater",
    "white-oxford-shirt",
    "gray-wool-coat",
  ];
  const markedDirty = [];

  try {
    for (const itemId of itemsToMarkDirty) {
      const response = await fetch(`${baseUrl}/api/wardrobe/${itemId}/status`, {
        method: "PATCH",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ status: "dirty" }),
      });
      assert.equal(response.status, 200);
      markedDirty.push(itemId);
    }

    const response = await fetch(`${baseUrl}/api/recommendations`, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ scenarioId: "rainy-interview" }),
    });
    const recommendation = await response.json();

    assert.equal(response.status, 200);
    assert.doesNotMatch(recommendation.warnings.join(" "), /We chose the best clean clothes available/);
    assert.match(recommendation.warnings.join(" "), /No clean waterproof coat was available/);
  } finally {
    for (const itemId of markedDirty) {
      await fetch(`${baseUrl}/api/wardrobe/${itemId}/status`, {
        method: "PATCH",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ status: "inLaundry" }),
      });
      await fetch(`${baseUrl}/api/wardrobe/${itemId}/status`, {
        method: "PATCH",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ status: "clean" }),
      });
    }
  }
});

test("supports item replacement", async () => {
  const response = await fetch(`${baseUrl}/api/recommendations/replacements`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({
      scenarioId: "rainy-interview",
      category: "outerLayer",
      itemId: "gray-wool-coat",
    }),
  });
  const body = await response.json();
  assert.equal(response.status, 200);
  assert.equal(body.outfit.outerLayer.id, "gray-wool-coat");
});

test("returns a complete alternative outfit with no current item IDs", async () => {
  const firstResponse = await fetch(`${baseUrl}/api/recommendations`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ scenarioId: "rainy-interview" }),
  });
  const first = await firstResponse.json();
  const excludedIds = Object.values(first.outfit).map((item) => item.id);

  const alternativeResponse = await fetch(`${baseUrl}/api/recommendations/alternatives`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ scenarioId: "rainy-interview", excludedIds }),
  });
  const alternative = await alternativeResponse.json();
  assert.equal(alternativeResponse.status, 200);
  for (const [category, item] of Object.entries(alternative.outfit)) {
    assert.ok(!excludedIds.includes(item.id), `${category} should differ from the current outfit`);
  }
});

test("clean clothing can be marked dirty manually", async () => {
  const itemsResponse = await fetch(`${baseUrl}/api/wardrobe`);
  const items = await itemsResponse.json();
  const cleanItem = items.find((item) => item.status === "clean");
  assert.ok(cleanItem);

  const response = await fetch(`${baseUrl}/api/wardrobe/${cleanItem.id}/status`, {
    method: "PATCH",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ status: "dirty" }),
  });
  const item = await response.json();

  assert.equal(response.status, 200);
  assert.equal(item.status, "dirty");
  assert.equal(item.lastWorn, cleanItem.lastWorn);
});

test("marking an outfit worn updates last-worn date and dirties it after three days", async () => {
  const resetResponse = await fetch(`${baseUrl}/api/scenarios/reset`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ scenarioId: "rainy-interview" }),
  });
  assert.equal(resetResponse.status, 200);

  const recommendationResponse = await fetch(`${baseUrl}/api/recommendations`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ scenarioId: "rainy-interview" }),
  });
  const recommendation = await recommendationResponse.json();
  const itemIds = Object.values(recommendation.outfit).map((item) => item.id);

  const response = await fetch(`${baseUrl}/api/wardrobe/worn`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ scenarioId: "rainy-interview", itemIds }),
  });
  const result = await response.json();
  assert.equal(response.status, 200);
  assert.equal(result.items.length, itemIds.length);
  assert.ok(result.items.every((item) => item.status === "clean"));
  assert.ok(result.items.every((item) => item.lastWorn === result.date));
  assert.equal(result.nextEvent.startTime, "14:00");

  const updatedRecommendationResponse = await fetch(`${baseUrl}/api/recommendations`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ scenarioId: "rainy-interview" }),
  });
  const updatedRecommendation = await updatedRecommendationResponse.json();
  assert.equal(updatedRecommendation.situation.currentTime, "14:00");
  assert.equal(updatedRecommendation.situation.referenceEvent.type, "lecture");

  clockNow += 2 * 24 * 60 * 1000 / 60;
  const beforeExpiryResponse = await fetch(`${baseUrl}/api/recommendations`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ scenarioId: "rainy-interview" }),
  });
  const beforeExpiry = await beforeExpiryResponse.json();
  const beforeExpiryWardrobe = new Map(beforeExpiry.wardrobe.map((item) => [item.id, item]));
  assert.ok(itemIds.every((itemId) => beforeExpiryWardrobe.get(itemId).status === "clean"));

  clockNow += 24 * 60 * 1000 / 60;
  const expiryResponse = await fetch(`${baseUrl}/api/recommendations`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ scenarioId: "rainy-interview" }),
  });
  const expired = await expiryResponse.json();
  const expiredWardrobe = new Map(expired.wardrobe.map((item) => [item.id, item]));
  assert.ok(itemIds.every((itemId) => expiredWardrobe.get(itemId).status === "dirty"));

  await fetch(`${baseUrl}/api/scenarios/reset`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ scenarioId: "rainy-interview" }),
  });
});

test("clothing can move through laundry and return to clean", async () => {
  const itemsResponse = await fetch(`${baseUrl}/api/wardrobe`);
  const items = await itemsResponse.json();
  const dirtyItem = items.find((item) => item.status === "dirty");

  const laundryResponse = await fetch(`${baseUrl}/api/wardrobe/${dirtyItem.id}/status`, {
    method: "PATCH",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ status: "inLaundry" }),
  });
  assert.equal((await laundryResponse.json()).status, "inLaundry");

  const cleanResponse = await fetch(`${baseUrl}/api/wardrobe/${dirtyItem.id}/status`, {
    method: "PATCH",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ status: "clean" }),
  });
  assert.equal((await cleanResponse.json()).status, "clean");
});

test("uses user-friendly clothing names when a category has no clean items", async () => {
  const itemsResponse = await fetch(`${baseUrl}/api/wardrobe`);
  const items = await itemsResponse.json();
  for (const item of items.filter((wardrobeItem) => wardrobeItem.category === "top" && wardrobeItem.status === "clean")) {
    const response = await fetch(`${baseUrl}/api/wardrobe/${item.id}/status`, {
      method: "PATCH",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ status: "dirty" }),
    });
    assert.equal(response.status, 200);
  }

  const response = await fetch(`${baseUrl}/api/recommendations`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ scenarioId: "hot-lecture" }),
  });
  const recommendation = await response.json();

  assert.ok(recommendation.warnings.includes("No clean shirt is available."));
  assert.ok(!recommendation.warnings.some((warning) => warning.includes("top")));
});

test("updates style and color preferences and rejects unsupported values", async () => {
  const originalResponse = await fetch(`${baseUrl}/api/profile`);
  const original = await originalResponse.json();
  const updateResponse = await fetch(`${baseUrl}/api/profile`, {
    method: "PATCH",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ preferredStyle: "sporty", preferredColors: ["black", "blue"] }),
  });
  const updated = await updateResponse.json();

  assert.equal(updateResponse.status, 200);
  assert.equal(updated.preferredStyle, "sporty");
  assert.deepEqual(updated.preferredColors, ["black", "blue"]);

  const clearColorsResponse = await fetch(`${baseUrl}/api/profile`, {
    method: "PATCH",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ preferredColors: [] }),
  });
  assert.deepEqual((await clearColorsResponse.json()).preferredColors, []);

  const invalidResponse = await fetch(`${baseUrl}/api/profile`, {
    method: "PATCH",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ preferredColors: ["ultraviolet"] }),
  });
  assert.equal(invalidResponse.status, 400);
  assert.equal((await invalidResponse.json()).error.code, "INVALID_REQUEST");

  const restoreResponse = await fetch(`${baseUrl}/api/profile`, {
    method: "PATCH",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({
      preferredStyle: original.preferredStyle,
      preferredColors: original.preferredColors,
    }),
  });
  assert.equal(restoreResponse.status, 200);
});
