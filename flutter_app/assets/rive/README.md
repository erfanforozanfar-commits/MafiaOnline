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


## Section animations

The Flutter section headers are wired to these individual Rive assets:

- `profile.riv` — profile identity / avatar motion
- `friends.riv` — connected people / invite motion
- `messenger.riv` — message bubble / notification motion
- `store.riv` — shop item / reward motion
- `settings.riv` — settings / control motion

Place each exported file in this directory. Each file should contain an artboard at index 0 and a default state machine. Until an asset exists, the app automatically displays the matching Flutter icon; the actual Rive artwork is not included by this code change.
