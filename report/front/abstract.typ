#heading(outlined: false, numbering: none)[Abstract]
#v(1em)

SmartDress is a context-aware outfit recommendation prototype. It combines simulated time,
agenda events, weather information, user preferences, and wardrobe availability to select and
score an outfit using a deterministic, rule-based expert system. Its backend interprets context,
filters unavailable clothes, and returns a recommendation with an explanation and warnings when
information is missing or a suitable item is unavailable. An accelerated server-side clock
allows the demonstration to show changes in events and weather over time. Users can replace an
item, request another outfit, and update clothing status after wearing or laundering it. The
prototype uses predefined JSON data and in-memory wardrobe updates; it does not connect to live
calendar or weather services. Tests verify scenario recommendations, time transitions,
missing-context behavior, and wardrobe lifecycle operations.

#v(0.5em)
*Keywords:* context-aware computing, outfit recommendation, context modeling, simulated time,
wardrobe, adaptive interface.

#pagebreak()
