# Demonstration Scenarios

Every scenario contains at least three agenda events. All scenarios with available weather have
multiple distinct weather readings in a `weatherTimeline`, including changing temperature and
rain probability. On each recommendation request, the backend selects the most recent timeline
entry at or before the current simulated time. The weather-unavailable scenario intentionally
keeps weather missing to demonstrate degraded context.

| Scenario | Start | Agenda | Weather behavior |
|---|---|---|---|
| Rainy interview | 11:00 | Interview 12:00–13:00; lecture 14:00–16:00; party 20:00–22:00 | Starts at 7 °C / 80%; changes at 14:00 and 20:00. |
| Hot lecture day | 08:00 | Lecture 09:00–11:00; sport 13:00–14:00; party 18:00–20:00 | Starts at 30 °C / 0%; changes at 13:00 and 18:00. |
| Busy agenda | 10:00 | Lecture 09:00–11:00; interview 14:00–15:00; sport 18:00–19:00 | Changes at 14:00 and 18:00. |
| Unavailable clothing | 07:30 | Lecture 09:00–11:00; interview 13:00–14:00; sport 18:00–19:00 | Starts at 9 °C / 90%; changes at 13:00 and 18:00. |
| Weather unavailable | 18:00 | Lecture 14:00–16:00; interview 17:00–17:30; party 20:00–23:00 | Both temperature and rain probability remain unavailable. |
| Changing weather | 08:00 | Lecture 09:00–11:00; interview 14:00–15:00; sport 18:00–19:00 | Changes at 08:00, 11:00, 14:00, and 18:00. |
| Changing activity and weather | 08:00 | Lecture 09:00–11:00; interview 14:00–15:00; sport 18:00–19:00 | Changes at 14:00 and 18:00. |

## What to demonstrate

- **Rainy interview:** cold, rainy, formal requirements; unavailable waterproof clothing produces a warning.
- **Hot lecture day:** hot, dry, casual requirements; light clothes are favored.
- **Busy agenda:** the reference event changes as simulated time passes and weather follows its timeline.
- **Unavailable clothing:** dirty items are excluded and the best clean alternatives are selected.
- **Weather unavailable:** recommendations continue with a warning and without invented weather values.
- **Changing weather:** observe the displayed temperature and rain probability, activity, and outfit change during the day.
- **Changing activity and weather:** observe both the reference event and weather adaptation over time.

The browser polls the recommendation endpoint every three seconds. At the default clock speed of
ten simulated minutes per real second, each poll usually advances the displayed time by about
thirty minutes. The weather display includes the numeric temperature and rain probability, so
changes are visible in the interface.
