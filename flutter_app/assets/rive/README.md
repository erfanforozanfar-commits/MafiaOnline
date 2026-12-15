# Rive assets for Mafia Online

Export the first home-screen animation from the Rive Editor as:

- `mafia_home_hero.riv`

Place that file in this directory. The Flutter integration looks for
`assets/rive/mafia_home_hero.riv` and uses the built-in Flutter fallback until
the exported Rive file is available.

Suggested artboard: `MafiaHomeHero`
Suggested state machine: `HomeHero`

Keep the artboard responsive and avoid embedding user-specific data in the
animation. Dynamic account, coin, and notification values remain owned by
Flutter and the app's data layer.
