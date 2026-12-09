function sendError(response, error) {
  const status = ["SCENARIO_NOT_FOUND", "ITEM_NOT_FOUND"].includes(error.code)
    ? 404
    : ["INVALID_REQUEST", "INVALID_ITEM_STATUS"].includes(error.code)
      ? 400
      : 500;
  response.status(status).json({
    error: {
      code: error.code || "INTERNAL_ERROR",
      message: error.message,
    },
  });
}

function createRecommendationController(service) {
  function recommend(request, response) {
    const { scenarioId } = request.body || {};
    if (typeof scenarioId !== "string" || !scenarioId.trim()) {
      const error = new Error("A valid scenarioId is required.");
      error.code = "INVALID_REQUEST";
      return sendError(response, error);
    }
    try {
      return response.json(service.recommend(scenarioId));
    } catch (error) {
      return sendError(response, error);
    }
  }

  function resetScenario(request, response) {
    const { scenarioId } = request.body || {};
    if (typeof scenarioId !== "string" || !scenarioId.trim()) {
      const error = new Error("A valid scenarioId is required.");
      error.code = "INVALID_REQUEST";
      return sendError(response, error);
    }
    try {
      return response.json(service.resetScenario(scenarioId));
    } catch (error) {
      return sendError(response, error);
    }
  }

  function replace(request, response) {
    const { scenarioId, category, itemId } = request.body || {};
    try {
      if (typeof scenarioId !== "string" || !scenarioId.trim()) {
        const error = new Error("A valid scenarioId is required.");
        error.code = "INVALID_REQUEST";
        throw error;
      }
      return response.json(service.recommend(scenarioId, { category, itemId }));
    } catch (error) {
      return sendError(response, error);
    }
  }

  function alternative(request, response) {
    const { scenarioId, excludedIds } = request.body || {};
    try {
      if (typeof scenarioId !== "string" || !scenarioId.trim()) {
        const error = new Error("A valid scenarioId is required.");
        error.code = "INVALID_REQUEST";
        throw error;
      }
      if (!Array.isArray(excludedIds) || excludedIds.some((itemId) => typeof itemId !== "string")) {
        const error = new Error("excludedIds must be an array of item IDs.");
        error.code = "INVALID_REQUEST";
        throw error;
      }
      return response.json(service.recommend(scenarioId, null, excludedIds));
    } catch (error) {
      return sendError(response, error);
    }
  }

  function markWorn(request, response) {
    const { scenarioId, itemIds } = request.body || {};
    try {
      if (typeof scenarioId !== "string" || !scenarioId.trim()) {
        const error = new Error("A valid scenarioId is required.");
        error.code = "INVALID_REQUEST";
        throw error;
      }
      return response.json(service.markOutfitWorn(itemIds, scenarioId));
    } catch (error) {
      return sendError(response, error);
    }
  }

  function updateClothingStatus(request, response) {
    const { status } = request.body || {};
    try {
      return response.json(service.updateClothingStatus(request.params.itemId, status));
    } catch (error) {
      return sendError(response, error);
    }
  }

  return { recommend, resetScenario, replace, alternative, markWorn, updateClothingStatus };
}

module.exports = { createRecommendationController };
