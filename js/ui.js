const CATEGORY_LABELS = {
  top: "Shirts & sweaters",
  bottom: "Pants",
  outerLayer: "Coats & jackets",
  shoes: "Shoes",
};

const COLORS = {
  hotSoft: "#fdecea",
  mildSoft: "#fff7e8",
  coldSoft: "#e8f1fb",
};

const TEMP_COLORS = {
  hot: COLORS.hotSoft,
  mild: COLORS.mildSoft,
  cold: COLORS.coldSoft,
};

const ACTIVITY_LABELS = {
  interview: "Interview",
  lecture: "Lecture",
  sport: "Sport",
  party: "Party",
  everyday: "Everyday",
};

const PREFERRED_COLORS = ["beige", "black", "blue", "brown", "gray", "green", "navy", "white"];

const state = {
  scenarioId: null,
  scenarios: [],
  wardrobe: [],
  profile: null,
  recommendation: null,
  activeCategory: "top",
  selectedReplacementId: null,
  outfit: {},
  outfitMarkedWorn: false,
  userSelectedOutfit: false,
  userSelectionContextKey: null,
  recommendationVersion: 0,
};

async function requestJson(url, options) {
  const response = await fetch(url, options);
  const body = await response.json();
  if (!response.ok) {
    throw new Error(body.error?.message || "The server request failed.");
  }
  return body;
}

function showError(error) {
  document.querySelector("#status-badge").textContent = "⚠ Unavailable";
  document.querySelector("#status-badge").classList.add("warning");
  document.querySelector("#explanation").textContent = error.message;
  document.querySelector("#explanation").classList.add("warning");
}

function formatSituation(situation) {
  const event = situation.referenceEvent;
  // console.log(situation)
  const eventType = String(event?.type || "").toLowerCase();
  const eventLabel = event
    ? `${ACTIVITY_LABELS[eventType] || event.type} · ${event.startTime}`
    : "Free day";
  const missingContext = situation.missingContext || [];
  const weatherParts = [];
  const temperature = situation.weather?.temperature?.temperature;
  const precipitation = situation.precipitation;
  if (Number.isFinite(temperature)) weatherParts.push(`${temperature}°C`);
  if (precipitation === "rainy" || precipitation === "dry") {
    weatherParts.push(precipitation);
  }
  const weather = missingContext.length
    ? "Weather missing"
    : weatherParts.join(" · ");
  const weatherIcon = missingContext.length > 0
    ? null
    : situation.precipitation === "rainy"
      ? "assets/cloud-rain-solid-full.svg"
      : "assets/sun.png";
  return {
    weatherIcon,
    eventLabel,
    weather,
    backgroundColor:
      situation.precipitation === "rainy" || situation.temperature === "cold"
        ? COLORS.coldSoft
        : TEMP_COLORS[situation.temperature] || COLORS.mildSoft,
  };
}

function renderContext(situation) {
  const labels = formatSituation(situation);
  const contextCard = document.querySelector(".context-card");
  contextCard.style.background = labels.backgroundColor;
  contextCard.classList.toggle("context-unavailable", (situation.missingContext || []).length > 0);
  const img = document.querySelector(".context-weather-date .context-weather-icon");
  img.hidden = !labels.weatherIcon;
  if (labels.weatherIcon) img.src = labels.weatherIcon;
  img.alt = (situation.missingContext || []).length
    ? "Weather information incomplete"
    : "Weather conditions";
  document.querySelector("#context-date").textContent =
    `${situation.date || "Today"} · ${situation.currentTime || ""}`;
  document.querySelector("#context-summary").textContent = labels.eventLabel;
  document.querySelector("#context-tags").innerHTML = `
    <span class="context-tag">${labels.weather}</span>
  `;
}

function getContextKey(situation) {
  const event = situation.referenceEvent;
  return JSON.stringify({
    event: event
      ? [event.id, event.type, event.state, event.startTime, event.endTime]
      : null,
    activity: situation.activity,
    temperature: situation.weather?.temperature?.temperature ?? null,
    rainProbability: situation.weather?.precipitation?.rainProbability ?? null,
    missingContext: situation.missingContext || [],
  });
}

function renderOutfit(recommendation) {
  const previousIds = Object.values(state.outfit).map((item) => item.id).join(",");
  const nextIds = Object.values(recommendation.outfit).map((item) => item.id).join(",");
  if (previousIds && previousIds !== nextIds) state.outfitMarkedWorn = false;
  state.recommendation = recommendation;
  state.outfit = recommendation.outfit;
  const wearButton = document.querySelector("#confirm-button");
  wearButton.disabled = state.outfitMarkedWorn;
  wearButton.textContent = state.outfitMarkedWorn ? "✓ Marked as worn" : "Mark as worn";
  const entries = Object.entries(recommendation.outfit);
  // console.log(entries)
  const renderCard = ([category, item]) => `
    <article class="clothing-card clothing-${category}">
      <div class="clothing-image">${item.image ? `<img src="${item.image}" alt="${item.name}">` : "Add clothing image"}</div>
      <strong>${item.name}</strong>
      <small>${item.formality} · ${item.color}</small>
    </article>
  `;
  const leftCategories = new Set(["top", "bottom"]);
  document.querySelector("#outfit-side-left").innerHTML = entries
    .filter(([category]) => leftCategories.has(category))
    .map(renderCard)
    .join("");
  document.querySelector("#outfit-side-right").innerHTML = entries
    .filter(([category]) => !leftCategories.has(category))
    .map(renderCard)
    .join("");
  const order = ["top", "shoes", "bottom", "outerLayer"];
  const sorted = order.map((category) => entries.find(([key]) => key === category)).filter(Boolean);
  document.querySelector("#outfit-center").innerHTML = `
    <div class="outfit-art">
      ${sorted.map(([, item]) => item.image
        ? `<img src="${item.image}" alt="">`
        : `<span class="art-placeholder">${item.name}</span>`).join("")}
    </div>
  `;

  const badge = document.querySelector("#status-badge");
  const warning = recommendation.status !== "complete";
  badge.textContent = warning ? "⚠ Needs attention" : "✓ Complete";
  badge.classList.toggle("warning", warning);
  const explanation = document.querySelector("#explanation");
  explanation.classList.toggle("warning", warning);
  if (recommendation.warnings.length) {
    const warningList = document.createElement("ul");
    for (const message of recommendation.warnings) {
      const item = document.createElement("li");
      item.textContent = message;
      warningList.append(item);
    }
    explanation.replaceChildren(warningList);
  } else {
    explanation.textContent = recommendation.explanation;
  }
}

function renderScenarios() {
  const options = state.scenarios
    .map((scenario) => `<option value="${scenario.id}">${scenario.name}</option>`)
    .join("");
  document.querySelector("#scenario-select").innerHTML = options;
  document.querySelector("#scenario-select-bar").innerHTML = options;
  document.querySelector("#scenario-select").value = state.scenarioId;
  document.querySelector("#scenario-select-bar").value = state.scenarioId;
}

function renderWardrobe() {
  document.querySelector("#wardrobe-list").innerHTML = state.wardrobe.map((item) => `
    <article class="wardrobe-row">
      <div class="clothing-image">${item.image ? `<img src="${item.image}" alt="${item.name}">` : "Add clothing image"}</div>
      <div class="item-copy">
        <strong>${item.name}</strong>
        <small>${CATEGORY_LABELS[item.category]} · ${item.color}</small>
        <small>Last worn: ${item.lastWorn || "Never"}</small>
      </div>
      <div class="wardrobe-actions">
        <span class="status ${item.status !== "clean" ? "unavailable" : ""}">${item.status === "clean" ? "Clean" : item.status === "inLaundry" ? "In laundry" : "Dirty"}</span>
        ${item.status === "clean" ? `<button class="wardrobe-status-button" type="button" data-item-id="${item.id}" data-item-status="dirty">Mark dirty</button>` : ""}
        ${item.status === "dirty" ? `<button class="wardrobe-status-button" type="button" data-item-id="${item.id}" data-item-status="inLaundry">Send to laundry</button>` : ""}
        ${item.status === "inLaundry" ? `<button class="wardrobe-status-button" type="button" data-item-id="${item.id}" data-item-status="clean">Mark clean</button>` : ""}
      </div>
    </article>
  `).join("");
}

function renderPreferences() {
  document.querySelector("#preferred-style").value = state.profile.preferredStyle;
  const preferredColors = new Set(state.profile.preferredColors);
  document.querySelector("#preferred-colors").innerHTML = PREFERRED_COLORS
    .map((color) => `
      <label class="color-option">
        <input type="checkbox" name="preferredColors" value="${color}" ${preferredColors.has(color) ? "checked" : ""}>
        <span>${color}</span>
      </label>
    `).join("");
}

document.querySelector("#preferences-form").addEventListener("submit", async (event) => {
  event.preventDefault();
  state.userSelectedOutfit = false;
  state.userSelectionContextKey = null;
  state.recommendationVersion += 1;
  const button = document.querySelector("#save-preferences");
  const message = document.querySelector("#preferences-message");
  const preferredColors = [...document.querySelectorAll('input[name="preferredColors"]:checked')]
    .map((input) => input.value);
  button.disabled = true;
  message.textContent = "Saving…";
  message.classList.remove("warning");
  try {
    state.profile = await requestJson("/api/profile", {
      method: "PATCH",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({
        preferredStyle: document.querySelector("#preferred-style").value,
        preferredColors,
      }),
    });
    renderPreferences();
    message.textContent = "Preferences saved. Updating your outfit…";
    await loadRecommendation();
    message.textContent = "Preferences saved.";
  } catch (error) {
    message.textContent = `Could not save preferences: ${error.message}`;
    message.classList.add("warning");
  } finally {
    button.disabled = false;
  }
});

function renderReplacement() {
  const situation = state.recommendation?.situation;
  if (!situation) return;
  const current = state.outfit[state.activeCategory];
  const labels = formatSituation(situation);
  document.querySelector("#replace-context").innerHTML =
    `<div class="context-main"><span>${labels.eventLabel}</span><strong>${labels.weather}</strong></div>`;
  document.querySelector("#category-tabs").innerHTML = Object.entries(CATEGORY_LABELS).map(([category, label]) =>
    `<button class="category-tab ${category === state.activeCategory ? "is-active" : ""}" type="button" data-category="${category}">${label}</button>`,
  ).join("");
  document.querySelector("#replace-current").innerHTML = current
    ? `<div><span class="eyebrow">You are replacing</span><strong>${current.name}</strong>`
    : "<span class=\"muted\">No item in this category.</span>";

  const alternatives = state.wardrobe.filter(
    (item) => item.category === state.activeCategory
      && item.id !== current?.id
      && item.status !== "dirty"
      && item.status !== "inLaundry",
  );
  if (!alternatives.some((item) => item.id === state.selectedReplacementId)) {
    state.selectedReplacementId = null;
  }
  document.querySelector("#available-count").textContent =
    `${alternatives.length} item${alternatives.length === 1 ? "" : "s"} available · Select one`;
  document.querySelector("#alternative-list").innerHTML = alternatives.map((item) => `
    <label class="alternative-card ${item.id === state.selectedReplacementId ? "is-selected" : ""}">
      <input type="radio" name="replacement" value="${item.id}" ${item.id === state.selectedReplacementId ? "checked" : ""}>
      <div class="clothing-image">${item.image ? `<img src="${item.image}" alt="${item.name}">` : "Add clothing image"}</div>
      <div class="item-copy"><strong>${item.name}</strong><small>${item.formality} · ${item.warmth} · ${item.color}</small></div>
    </label>
  `).join("");
  document.querySelector("#apply-replace").disabled = !state.selectedReplacementId;
}

async function loadRecommendation() {
  const requestVersion = state.recommendationVersion;
  const requestScenarioId = state.scenarioId;
  try {
    const recommendation = await requestJson("/api/recommendations", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ scenarioId: requestScenarioId }),
    });
    if (
      requestVersion !== state.recommendationVersion
      || requestScenarioId !== state.scenarioId
    ) return;
    if (
      Array.isArray(recommendation.wardrobe)
      && JSON.stringify(state.wardrobe) !== JSON.stringify(recommendation.wardrobe)
    ) {
      state.wardrobe = recommendation.wardrobe;
      renderWardrobe();
    }
    renderContext(recommendation.situation);
    if (state.userSelectedOutfit) {
      if (getContextKey(recommendation.situation) === state.userSelectionContextKey) {
        if (state.recommendation) state.recommendation.situation = recommendation.situation;
        if (!document.querySelector("#replace-view").hidden) renderReplacement();
        return;
      }
      state.userSelectedOutfit = false;
      state.userSelectionContextKey = null;
    }
    renderOutfit(recommendation);
    if (!document.querySelector("#replace-view").hidden) renderReplacement();
  } catch (error) {
    showError(error);
  }
}

function showView(viewName) {
  document.querySelectorAll(".view").forEach((view) => {
    const active = view.id === `${viewName}-view`;
    view.hidden = !active;
    view.classList.toggle("is-active", active);
  });
  document.querySelectorAll(".screen-nav-item").forEach((item) => {
    item.classList.toggle("is-active", item.dataset.view === viewName);
  });
  if (viewName === "replace") renderReplacement();
}

async function changeScenario(event) {
  state.scenarioId = event.target.value;
  state.outfitMarkedWorn = false;
  state.userSelectedOutfit = false;
  state.userSelectionContextKey = null;
  state.recommendationVersion += 1;
  document.querySelector("#scenario-select").value = state.scenarioId;
  document.querySelector("#scenario-select-bar").value = state.scenarioId;
  await loadRecommendation();
}

document.addEventListener("click", (event) => {
  const navItem = event.target.closest("[data-view]");
  if (navItem) showView(navItem.dataset.view);
  const category = event.target.closest("[data-category]");
  if (category) {
    state.activeCategory = category.dataset.category;
    state.selectedReplacementId = null;
    renderReplacement();
  }
});

document.querySelector("#scenario-select").addEventListener("change", changeScenario);
document.querySelector("#scenario-select-bar").addEventListener("change", changeScenario);
document.querySelector("#reset-scenario").addEventListener("click", async (event) => {
  const button = event.currentTarget;
  const requestScenarioId = state.scenarioId;
  const requestVersion = ++state.recommendationVersion;
  button.disabled = true;
  state.outfitMarkedWorn = false;
  state.userSelectedOutfit = false;
  state.userSelectionContextKey = null;
  try {
    const recommendation = await requestJson("/api/scenarios/reset", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ scenarioId: requestScenarioId }),
    });
    if (
      requestVersion !== state.recommendationVersion
      || requestScenarioId !== state.scenarioId
    ) return;
    state.wardrobe = recommendation.wardrobe;
    renderWardrobe();
    renderContext(recommendation.situation);
    renderOutfit(recommendation);
    if (!document.querySelector("#replace-view").hidden) renderReplacement();
  } catch (error) {
    showError(error);
  } finally {
    button.disabled = false;
  }
});
document.querySelector("#another-button").addEventListener("click", async () => {
  state.recommendationVersion += 1;
  const requestVersion = state.recommendationVersion;
  const requestScenarioId = state.scenarioId;
  const excludedIds = Object.values(state.outfit).map((item) => item.id).filter(Boolean);
  try {
    const recommendation = await requestJson("/api/recommendations/alternatives", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ scenarioId: requestScenarioId, excludedIds }),
    });
    if (
      requestVersion !== state.recommendationVersion
      || requestScenarioId !== state.scenarioId
    ) return;
    state.userSelectedOutfit = true;
    state.userSelectionContextKey = getContextKey(recommendation.situation);
    renderContext(recommendation.situation);
    renderOutfit(recommendation);
  } catch (error) {
    showError(error);
  }
});

document.querySelector("#confirm-button").addEventListener("click", (event) => {
  markOutfitWorn(event.currentTarget);
});

async function refreshWardrobe() {
  state.wardrobe = await requestJson("/api/wardrobe");
  renderWardrobe();
}

async function markOutfitWorn(button) {
  if (!state.recommendation || state.outfitMarkedWorn) return;
  state.userSelectedOutfit = false;
  state.userSelectionContextKey = null;
  state.recommendationVersion += 1;
  const itemIds = Object.values(state.outfit).map((item) => item.id);
  button.disabled = true;
  try {
    await requestJson("/api/wardrobe/worn", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ scenarioId: state.scenarioId, itemIds }),
    });
    await refreshWardrobe();
    state.outfitMarkedWorn = true;
    await loadRecommendation();
  } catch (error) {
    showError(error);
    button.disabled = false;
  }
}
document.querySelector("#cancel-replace").addEventListener("click", () => showView("today"));
document.querySelector("#alternative-list").addEventListener("change", (event) => {
  state.selectedReplacementId = event.target.value;
  renderReplacement();
});
document.querySelector("#apply-replace").addEventListener("click", async () => {
  if (!state.selectedReplacementId) return;
  state.recommendationVersion += 1;
  const requestVersion = state.recommendationVersion;
  const requestScenarioId = state.scenarioId;
  try {
    const recommendation = await requestJson("/api/recommendations/replacements", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({
        scenarioId: requestScenarioId,
        category: state.activeCategory,
        itemId: state.selectedReplacementId,
      }),
    });

    if (
      requestVersion !== state.recommendationVersion
      || requestScenarioId !== state.scenarioId
    ) return;
    state.selectedReplacementId = null;
    state.outfitMarkedWorn = false;
    state.userSelectedOutfit = true;
    state.userSelectionContextKey = getContextKey(recommendation.situation);
    renderContext(recommendation.situation);
    renderOutfit(recommendation);
    showView("today");
  } catch (error) {
    showError(error);
  }
});

document.querySelector("#wardrobe-list").addEventListener("click", async (event) => {
  const button = event.target.closest("[data-item-status]");
  if (!button) return;
  state.userSelectedOutfit = false;
  state.userSelectionContextKey = null;
  state.recommendationVersion += 1;
  button.disabled = true;
  try {
    await requestJson(`/api/wardrobe/${encodeURIComponent(button.dataset.itemId)}/status`, {
      method: "PATCH",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ status: button.dataset.itemStatus }),
    });
    await refreshWardrobe();
    await loadRecommendation();
  } catch (error) {
    showError(error);
    button.disabled = false;
  }
});

async function pollRecommendation() {
  if (state.scenarioId) await loadRecommendation();
  window.setTimeout(pollRecommendation, 3000);
}

async function initialize() {
  try {
    [state.scenarios, state.wardrobe, state.profile] = await Promise.all([
      requestJson("/api/scenarios"),
      requestJson("/api/wardrobe"),
      requestJson("/api/profile"),
    ]);
    state.scenarioId = state.scenarios[0]?.id;
    renderScenarios();
    renderWardrobe();
    renderPreferences();
    await loadRecommendation();
    window.setTimeout(pollRecommendation, 3000);
  } catch (error) {
    showError(error);
  }
}

initialize();
