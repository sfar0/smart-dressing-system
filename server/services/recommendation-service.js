const { interpretContext } = require("../domain/context");
const {
  filterAvailableItems,
  calculateItemScore,
  isRankWorseThanTopHalf,
  calculateOutfitScore,
} = require("../domain/scoring");

const VALID_CATEGORIES = new Set(["top", "bottom", "outerLayer", "shoes"]);
const CATEGORY_LABELS = {
  top: "shirt",
  bottom: "pair of pants",
  outerLayer: "coat or jacket",
  shoes: "pair of shoes",
};
const FALLBACK_WARNING_MESSAGE =
  "We chose the best clean clothes available. Please check your wardrobe for dirty clothes.";

function getScenarioInputs(scenario, simulationTime) {
  const timeMinutes = simulationTime.currentTime.split(":").reduce(
    (total, part) => total * 60 + Number(part),
    0,
  );
  const weatherTimeline = scenario.weatherTimeline || [];
  const timelineEntry = weatherTimeline
    .filter((entry) => {
      const [hours, minutes] = entry.time.split(":").map(Number);
      return hours * 60 + minutes <= timeMinutes;
    })
    .sort((first, second) => first.time.localeCompare(second.time))
    .at(-1);
  const weather = timelineEntry
    ? timelineEntry.weather
    : scenario.weather || scenario.weatherStates?.[0] || null;

  return {
    ...scenario,
    currentTime: simulationTime.currentTime,
    weather,
    agenda:
      scenario.agenda?.length
        ? scenario.agenda
        : scenario.activityStates?.[0]
          ? [
              {
                id: scenario.activityStates[0],
                type: scenario.activityStates[0],
                startTime: "09:00",
                endTime: "10:00",
              },
            ]
          : [],
  };
}

function createRecommendation({
  scenario,
  wardrobe,
  profile,
  replacement,
  excludedIds = [],
  logger,
  simulationTime,
}) {
  const context = interpretContext({
    ...getScenarioInputs(scenario, simulationTime),
    userProfile: profile,
  });
  context.currentTime = simulationTime.currentTime;
  context.simulationDate = simulationTime.date;
  const scoredItems = {};
  const rankedItemsByCategory = {};
  const outfit = {};
  const warnings = [];
  let dirtyFallbackCategoryCount = 0;

  for (const category of context.requirements.requiredCategories) {
    const availableItems = new Set(filterAvailableItems(wardrobe, category));
    const rankedItems = wardrobe
      .filter((item) => item.category === category)
      .map((item) => calculateItemScore(
        item,
        context.requirements,
        context.preferences,
        new Date(`${simulationTime.date}T00:00:00Z`),
      ))
      .sort((first, second) => second.score - first.score);
    rankedItemsByCategory[category] = rankedItems;
    const candidates = rankedItems.filter(({ item }) => availableItems.has(item));
    if (!candidates[0]) {
      warnings.push(`No clean ${CATEGORY_LABELS[category]} is available.`);
      continue;
    }

    const selected = replacement?.category === category
      ? candidates.find(({ item }) => item.id === replacement.itemId)
      : excludedIds.length
        ? candidates.find(({ item }) => !excludedIds.includes(item.id))
        : null;

    const chosen = selected || candidates[0];
    if (replacement?.category === category && !selected) {
      const error = new Error(
        `Item "${replacement.itemId}" is not available in the ${CATEGORY_LABELS[category]} category.`,
      );
      error.code = "INVALID_REQUEST";
      throw error;
    }
    outfit[category] = chosen.item;
    scoredItems[category] = chosen;

    const chosenRank = rankedItems.findIndex(({ item }) => item.id === chosen.item.id) + 1;
    if (isRankWorseThanTopHalf(chosenRank, rankedItems.length)) {
      const betterUnavailable = rankedItems
        .slice(0, chosenRank - 1)
        .some(({ item }) => !availableItems.has(item));
      if (betterUnavailable && category !== "outerLayer") {
        dirtyFallbackCategoryCount += 1;
      }
    }
  }

  if (dirtyFallbackCategoryCount >= 2) {
    warnings.push(FALLBACK_WARNING_MESSAGE);
  }

  if (
    context.precipitation === "rainy" &&
    (!outfit.outerLayer || outfit.outerLayer.waterResistance !== "waterproof")
  ) {
    warnings.push("No clean waterproof coat was available.");
  }

  const score = calculateOutfitScore(scoredItems, outfit);
  const missingContext = [];
  if (!Number.isFinite(context.weather.temperature.temperature)) {
    missingContext.push("temperature");
  }
  if (!Number.isFinite(context.weather.precipitation.rainProbability)) {
    missingContext.push("rain probability");
  }
  if (missingContext.length > 0) {
    warnings.push(`Weather missing: ${missingContext.join(" and ")}.`);
  }

  const status =
    context.requirements.requiredCategories.some((category) => !outfit[category])
      ? "blocked"
      : warnings.length
        ? "acceptable_with_warning"
        : "complete";

  const recommendation = {
    status,
    scenario: { id: scenario.id, name: scenario.name },
    situation: {
      eventType: context.eventType,
      currentTime: simulationTime.currentTime,
      date: simulationTime.date,
      activity: context.activity,
      temperature: context.temperature,
      precipitation: context.precipitation,
      missingContext,
      referenceEvent: context.referenceEvent,
      weather: context.weather,
    },
    outfit,
    score: {
      final: Math.round(score.finalScore),
      itemAverage: Math.round(score.itemAverage),
      compatibility: score.compatibility,
    },
    warnings,
    explanation: warnings.length
      ? "The best available items were selected."
      : "An outfit was selected.",
  };
  logger?.logRecommendation({
    scenario,
    context,
    candidatesByCategory: rankedItemsByCategory,
    outfit,
    score,
    warnings,
    status,
    simulationTime,
    replacement,
  });
  return recommendation;
}

function validateReplacement(replacement) {
  if (!replacement || !VALID_CATEGORIES.has(replacement.category) || typeof replacement.itemId !== "string") {
    const error = new Error("A valid category and itemId are required.");
    error.code = "INVALID_REQUEST";
    throw error;
  }
}

function createRecommendationService(repositories, logger, simulationClock) {
  function recommend(scenarioId, replacement, excludedIds = []) {
    const scenario = repositories.scenarios.findById(scenarioId);
    if (!scenario) {
      const error = new Error(`Unknown scenarioId "${scenarioId}".`);
      error.code = "SCENARIO_NOT_FOUND";
      throw error;
    }
    if (replacement) validateReplacement(replacement);
    const simulationTime = simulationClock.getTime(scenario);
    repositories.wardrobe.expireWornItems(simulationTime.date);
    const recommendation = createRecommendation({
      scenario,
      wardrobe: repositories.wardrobe.list(),
      profile: repositories.profile.get(),
      replacement,
      excludedIds,
      logger,
      simulationTime,
    });
    return { ...recommendation, wardrobe: repositories.wardrobe.list() };
  }

  function resetScenario(scenarioId) {
    if (!repositories.scenarios.findById(scenarioId)) {
      const error = new Error(`Unknown scenarioId "${scenarioId}".`);
      error.code = "SCENARIO_NOT_FOUND";
      throw error;
    }
    simulationClock.reset(scenarioId);
    repositories.wardrobe.reset();
    return {
      ...recommend(scenarioId),
      wardrobe: repositories.wardrobe.list(),
    };
  }

  function markOutfitWorn(itemIds, scenarioId) {
    if (
      !Array.isArray(itemIds) ||
      itemIds.length === 0 ||
      itemIds.some((itemId) => typeof itemId !== "string") ||
      new Set(itemIds).size !== itemIds.length
    ) {
      const error = new Error("A non-empty array of item IDs is required.");
      error.code = "INVALID_REQUEST";
      throw error;
    }
    const scenario = repositories.scenarios.findById(scenarioId);
    if (!scenario) {
      const error = new Error(`Unknown scenarioId "${scenarioId}".`);
      error.code = "SCENARIO_NOT_FOUND";
      throw error;
    }
    const simulationTime = simulationClock.getTime(scenario);
    const items = repositories.wardrobe.markWorn(itemIds, simulationTime.date);
    const context = interpretContext({
      ...getScenarioInputs(scenario, simulationTime),
      userProfile: repositories.profile.get(),
    });
    const eventBoundary = context.referenceEvent?.state === "upcoming"
      ? context.referenceEvent.startTime
      : simulationTime.currentTime;
    const nextEvent = (scenario.agenda || [])
      .filter((event) => event.startTime > eventBoundary)
      .sort((first, second) => first.startTime.localeCompare(second.startTime))[0] || null;
    if (nextEvent) {
      simulationClock.advanceTo(
        scenario,
        nextEvent.startTime,
        simulationTime.date,
        simulationTime.currentTime,
      );
    }
    return { items, date: simulationTime.date, nextEvent };
  }

  function updateClothingStatus(itemId, status) {
    if (!["clean", "dirty", "inLaundry"].includes(status)) {
      const error = new Error("Status must be clean, dirty, or inLaundry.");
      error.code = "INVALID_REQUEST";
      throw error;
    }
    return repositories.wardrobe.updateStatus(itemId, status);
  }

  return { recommend, resetScenario, markOutfitWorn, updateClothingStatus };
}

module.exports = { createRecommendationService };
