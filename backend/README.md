# Mafia Online backend foundation

This folder defines the first server-side data layer for the profile editor, player rankings, and coin store.

## Hosting boundary

Production PostgreSQL, application API, OTP records, profile data, inventory, and transaction ledger must all be hosted by an operator in Iran, as required by the project. This migration file does not create or deploy a server. Do not point the mobile app at a foreign database or put database credentials in the APK.

## Database

Apply `database/001_initial_schema.sql` to a PostgreSQL database on the Iran-hosted server. It creates:
- verified-phone user accounts and player profiles;
- OTP challenge records (store only a one-way hash of the code);
- coin wallets and an immutable transaction ledger;
- completed game results and a leaderboard view;
- store products and player inventory.

## API contract to implement next

All endpoints require HTTPS and authenticated sessions except OTP request/verification.

- `POST /v1/auth/otp/request` — request an OTP through an Iranian SMS provider.
- `POST /v1/auth/otp/verify` — verify OTP and issue a short-lived access token plus refresh token.
- `GET /v1/me/profile` / `PATCH /v1/me/profile` — read/update the authenticated player's profile.
- `GET /v1/leaderboard?period=all` — return ranked profiles aggregated from completed results.
- `GET /v1/store/products` — return active products and server-side prices.
- `POST /v1/store/purchases` — atomically debit wallet, add inventory, and record a transaction. Require an idempotency key.

## Security requirements

- The mobile client never connects directly to PostgreSQL.
- OTPs expire quickly, have attempt limits, and are rate-limited per phone and IP.
- Hash OTPs and passwords/tokens appropriately; never log OTP values or secrets.
- The backend determines product price and wallet balance. Never trust values sent by the app.
- A game result is accepted only from trusted server-side game completion logic, not from a client request.
- Admin coin adjustments and product changes require a separate audited admin permission.

## Current status

This is a database foundation and implementation contract only. There is no deployed Iran-hosted server, SMS provider connection, API service, or live app integration yet. The app's current store and profile/ranking screens remain prototypes until those pieces are deployed and connected.
