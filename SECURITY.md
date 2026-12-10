# MongoDB credentials

The Atlas username and password are not stored in the repository. Both the Flutter app and the Node seed script read a `MONGODB_URI` value from local configuration.

## Rotate the previously exposed credentials

An Atlas connection string used to be hardcoded in `lib/services/db_service.dart` and `seed_mongo.js`, and it was also written in an earlier version of this file. Those values are still reachable in git history. This change does not rewrite history.

**The repository owner must rotate the exposed Atlas database user** before using the cluster again:

1. In MongoDB Atlas, delete that database user (or change its password) and create a new user with access only to the `expense_app` database.
2. Copy `.env.example` to `.env` and set `MONGODB_URI` to the new connection string.
3. Do not commit `.env`, and do not paste the new password into source, docs, or pull requests.
4. Restrict the Atlas network access list to the IPs that should connect.

## Flutter

`DbService.mongoUri` is `String.fromEnvironment('MONGODB_URI')`. Pass the gitignored env file at compile time, or pass the variable directly:

```bash
cp .env.example .env
# edit .env

flutter pub get
flutter run --dart-define-from-file=.env
```

```bash
flutter run --dart-define=MONGODB_URI='mongodb+srv://...'
```

`flutter test` does not need a database or a `.env` file. If `MONGODB_URI` is missing, `DbService.connect()` returns without opening a connection.

`--dart-define-from-file` accepts the same `.env` format the seed script uses (`KEY=value`, `#` comments). Quote values that contain `#` or spaces.

## Seed script

```bash
npm install
cp .env.example .env
# edit .env
node seed_mongo.js
```

`seed_mongo.js` loads `.env` with the `dotenv` package. A `MONGODB_URI` already set in the environment is left as-is. The script exits with an error if the variable is missing, and it does not print the URI.

## What is committed

| File | Committed? | Contents |
|---|---|---|
| `.env.example` | Yes | Placeholders only |
| `.env` | No (gitignored) | The real connection string |
| `node_modules/` | No (gitignored) | Installed with `npm install` |

## Production

Client builds embed `MONGODB_URI` because it is a compile-time define. Treat a shipped binary as containing that secret, limit the database user's privileges, and use Atlas network restrictions. For hosted CI, store the URI in the CI secret store and pass it with `--dart-define` or `--dart-define-from-file` from a file that is not checked in.
