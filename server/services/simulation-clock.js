function parseTime(value) {
  const [hours, minutes] = value.split(":").map(Number);
  return hours * 60 + minutes;
}

function formatTime(totalMinutes) {
  const minutesInDay = ((totalMinutes % 1440) + 1440) % 1440;
  const hours = Math.floor(minutesInDay / 60);
  const minutes = minutesInDay % 60;
  return `${String(hours).padStart(2, "0")}:${String(minutes).padStart(2, "0")}`;
}

function formatDate(date) {
  return date.toISOString().slice(0, 10);
}

function createSimulationClock({ minutesPerSecond = 10, now = Date.now } = {}) {
  if (!Number.isFinite(minutesPerSecond) || minutesPerSecond <= 0) {
    throw new RangeError("Simulation speed must be a positive number of minutes per second.");
  }

  const sessions = new Map();

  function getTime(scenario) {
    let session = sessions.get(scenario.id);
    if (!session) {
      const startedAt = now();
      session = {
        startedAt,
        startDate: new Date(startedAt),
        startMinutes: parseTime(scenario.currentTime),
      };
      sessions.set(scenario.id, session);
    }

    const elapsedMinutes = Math.floor(((now() - session.startedAt) / 1000) * minutesPerSecond);
    const absoluteMinutes = session.startMinutes + elapsedMinutes;
    const date = new Date(session.startDate);
    date.setUTCDate(date.getUTCDate() + Math.floor(absoluteMinutes / 1440));

    return {
      currentTime: formatTime(absoluteMinutes),
      date: formatDate(date),
      elapsedMinutes,
      running: true,
    };
  }

  function reset(scenarioId) {
    sessions.delete(scenarioId);
  }

  function advanceTo(scenario, targetTime, currentDate, currentTime) {
    const startDate = new Date(`${currentDate}T00:00:00.000Z`);
    const targetMinutes = parseTime(targetTime);
    if (targetMinutes < parseTime(currentTime)) {
      startDate.setUTCDate(startDate.getUTCDate() + 1);
    }
    sessions.set(scenario.id, {
      startedAt: now(),
      startDate,
      startMinutes: targetMinutes,
    });
  }

  return { getTime, reset, advanceTo };
}

module.exports = { createSimulationClock };
