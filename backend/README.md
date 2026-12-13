# Mock Account Authentication API

This is a standalone Vercel deployment for the Flutter mock/sandbox app. It authenticates only app-specific account numbers and 6-digit app PINs created by the separate Admin Panel. It does not connect to bKash, banks, SMS gateways, or payment networks.

## Deploy
1. Create a Neon PostgreSQL database and copy its pooled connection string.
2. In Vercel, import this repository and set the project Root Directory to `backend`.
3. Add `DATABASE_URL`, `JWT_SECRET` (32+ random characters), `ADMIN_EMAIL`, `ADMIN_PASSWORD` (a long random secret; alternatively use a bcrypt `ADMIN_PASSWORD_HASH`), and `CORS_ORIGIN` environment variables.
4. Deploy. The database table is created automatically on first API request.
5. Deploy `admin-panel` as a second Vercel project and set its `API_BASE_URL` in `config.js` to this backend URL.

To use a bcrypt hash instead of `ADMIN_PASSWORD`, generate it locally with:

```bash
node -e "const b=require('bcryptjs'); b.hash(process.argv[1],12).then(console.log)" 'choose-a-strong-admin-password'
```

Use the resulting hash as `ADMIN_PASSWORD_HASH`. Never put the plain admin password, database URL, JWT secret, or PINs in Flutter source code.

## API
- `POST /api/v1/auth/login` — `{ "phoneNumber": "+8801...", "pin": "123456" }`
- `GET /api/v1/user` — authenticated user profile
- `POST /api/v1/admin/login` — `{ "email": "...", "password": "..." }`
- `GET|POST /api/v1/admin/users` — list/create accounts (admin bearer token)
- `PATCH|DELETE /api/v1/admin/users/:id` — update PIN/name/status or delete (admin bearer token)

All PINs are stored as bcrypt hashes. The Admin Panel is the only account-creation interface.
