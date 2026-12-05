const express = require("express");

function createRecommendationRouter(controller) {
  const router = express.Router();
  router.post("/recommendations", controller.recommend);
  router.post("/scenarios/reset", controller.resetScenario);
  router.post("/recommendations/replacements", controller.replace);
  router.post("/recommendations/alternatives", controller.alternative);
  router.post("/wardrobe/worn", controller.markWorn);
  router.patch("/wardrobe/:itemId/status", controller.updateClothingStatus);
  return router;
}

module.exports = { createRecommendationRouter };
