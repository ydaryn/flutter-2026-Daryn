# Practice 11 — A Real Server

## Level 1 — Postman observations

Base URL: `https://jsonplaceholder.typicode.com`

Run these requests in Postman and record the actual response details here:
- `GET /users`
- `GET /users/1`
- `GET /users/999`
- `POST /users` with `Content-Type: application/json`
- `GET /users?id=3`

### Top-level User fields

| Field | JSON type | Dart type | Nullable? |
|---|---|---|---|
| id | number (integer) | int | No |
| name | string | String | No |
| username | string | String | No |
| email | string | String | No |
| address | object | Address | No |
| phone | string | String | No |
| website | string | String? | Yes / optional in this model |
| company | object | ({String name, String catchPhrase}) | No |

### Address fields

| Field | JSON type | Dart type | Nullable? |
|---|---|---|---|
| street | string | String | No |
| suite | string | String | No |
| city | string | String | No |
| zipcode | string | String | No |
| geo | object | Geo | No |

### Geo fields

| Field | JSON type | Dart type | Nullable? |
|---|---|---|---|
| lat | string | double | No |
| lng | string | double | No |

### Company fields

| Field | JSON type | Dart type | Nullable? |
|---|---|---|---|
| name | string | String | No |
| catchPhrase | string | String | No |
| bs | string | Not included in required model | No |

### Observed statuses

Fill these from your own Postman run:
- `GET /users/999`: status ______ ; body ______
- `POST /users`: status ______ ; server-added fields ______
- `GET /users?id=3`: status ______ ; response shape (list/object) ______

## Level 5 — Network tests

Run on a real device or emulator and record actual timings:
- Airplane mode: ______ seconds
- Wi-Fi connected but internet unavailable: ______ seconds (expected about 10 seconds)

Attach screenshots from Flutter DevTools Network:
- `screenshot_timeout.png`
- `screenshot_200.png`

> These timings and screenshots must come from your own device/session. They are intentionally not fabricated in this starter submission.
