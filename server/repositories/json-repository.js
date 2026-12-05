const fs = require("node:fs");
const path = require("node:path");

const PREFERRED_STYLES = new Set(["classic", "casual", "sporty"]);
const PREFERRED_COLORS = new Set([
  "beige", "black", "blue", "brown", "gray", "green", "navy", "white",
]);
const DAYS_UNTIL_DIRTY = 3;

function addDays(date, days) {
  const result = new Date(`${date}T00:00:00.000Z`);
  result.setUTCDate(result.getUTCDate() + days);
  return result.toISOString().slice(0, 10);
}

function readJson(fileName) {
  const filePath = path.join(__dirname, "..", "data", fileName);
  return JSON.parse(fs.readFileSync(filePath, "utf8"));
}

function createJsonRepositories() {
  const wardrobe = readJson("wardrobe.json");
  const initialWardrobeState = new Map(wardrobe.map(({ id, status, lastWorn }) => [
    id,
    { status, lastWorn },
  ]));
  const dirtyOnDateByItemId = new Map();
  const profile = readJson("profile.json");
  const scenarios = readJson("scenarios.json");

  return {
    wardrobe: {
      list() {
        return wardrobe;
      },
      findById(itemId) {
        return wardrobe.find((item) => item.id === itemId) || null;
      },
      reset() {
        dirtyOnDateByItemId.clear();
        for (const item of wardrobe) {
          const initialState = initialWardrobeState.get(item.id);
          item.status = initialState.status;
          item.lastWorn = initialState.lastWorn;
        }
        return wardrobe;
      },
      markWorn(itemIds, date) {
        const items = itemIds.map((itemId) => wardrobe.find((item) => item.id === itemId));
        if (items.some((item) => !item)) {
          const error = new Error("One or more clothing items do not exist.");
          error.code = "ITEM_NOT_FOUND";
          throw error;
        }
        if (items.some((item) => item.status !== "clean")) {
          const error = new Error("Only clean clothing items can be marked as worn.");
          error.code = "INVALID_ITEM_STATUS";
          throw error;
        }
        for (const item of items) {
          item.lastWorn = date;
          dirtyOnDateByItemId.set(item.id, addDays(date, DAYS_UNTIL_DIRTY));
        }
        return items;
      },
      expireWornItems(date) {
        for (const item of wardrobe) {
          const dirtyOnDate = dirtyOnDateByItemId.get(item.id);
          if (dirtyOnDate && date >= dirtyOnDate) {
            if (item.status === "clean") item.status = "dirty";
            dirtyOnDateByItemId.delete(item.id);
          }
        }
        return wardrobe;
      },
      updateStatus(itemId, status) {
        const item = wardrobe.find((entry) => entry.id === itemId);
        if (!item) {
          const error = new Error(`Unknown clothing item "${itemId}".`);
          error.code = "ITEM_NOT_FOUND";
          throw error;
        }
        const validTransitions = {
          clean: new Set(["dirty"]),
          dirty: new Set(["inLaundry"]),
          inLaundry: new Set(["clean"]),
        };
        if (!validTransitions[item.status]?.has(status)) {
          const error = new Error(`Cannot change clothing status from "${item.status}" to "${status}".`);
          error.code = "INVALID_ITEM_STATUS";
          throw error;
        }
        dirtyOnDateByItemId.delete(item.id);
        item.status = status;
        return item;
      },
    },
    profile: {
      get() {
        return profile;
      },
      update(changes) {
        const invalidRequest = (message) => {
          const error = new Error(message);
          error.code = "INVALID_REQUEST";
          return error;
        };
        if (!changes || typeof changes !== "object" || Array.isArray(changes)) {
          throw invalidRequest("Profile updates must be a JSON object.");
        }
        const keys = Object.keys(changes);
        if (!keys.length || keys.some((key) => !["preferredStyle", "preferredColors"].includes(key))) {
          throw invalidRequest("Update preferredStyle, preferredColors, or both.");
        }
        if (
          Object.hasOwn(changes, "preferredStyle")
          && !PREFERRED_STYLES.has(changes.preferredStyle)
        ) {
          throw invalidRequest("preferredStyle must be classic, casual, or sporty.");
        }
        if (
          Object.hasOwn(changes, "preferredColors")
          && (!Array.isArray(changes.preferredColors)
            || changes.preferredColors.some((color) => !PREFERRED_COLORS.has(color))
            || new Set(changes.preferredColors).size !== changes.preferredColors.length)
        ) {
          throw invalidRequest("preferredColors must be a list of supported colors without duplicates.");
        }
        Object.assign(profile, changes);
        return profile;
      },
    },
    scenarios: {
      list() {
        return Object.values(scenarios);
      },
      findById(scenarioId) {
        return Object.values(scenarios).find((scenario) => scenario.id === scenarioId) || null;
      },
    },
  };
}

module.exports = { createJsonRepositories };
