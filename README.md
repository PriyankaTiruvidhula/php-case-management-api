# Case Management API (PHP)

A small REST API for tracking citizen-service style cases, built as a personal
portfolio project to demonstrate practical PHP backend development: token
authentication, role-based access control, CRUD with validation, and JSON
responses with correct HTTP status codes.

AI-generated portfolio prototype prepared for Naga Sai Priyanka Tiruvidhula;
candidate review pending. The features described below are limited to what the
automated functional test suite in `tests/run.sh` actually verifies
(23 functional checks passing on 5 November 2026, including the original 14).

## Stack

- PHP 8.3 (no framework, no external dependencies)
- PDO with SQLite for local runs. MySQL/PostgreSQL support is NOT implemented or tested; the schema uses SQLite-specific syntax.
- PHP built-in web server for development and tests

## Layout

- `public/index.php` - front controller and routing
- `src/Database.php` - PDO connection and migration
- `src/Auth.php` - login, bearer-token issuing and lookup
- `src/CaseRepository.php` - case CRUD and validation
- `schema.sql` - tables, constraints, seed users
- `tests/run.sh` - end-to-end tests against a real running server

## API

| Method | Route         | Auth        | Purpose                          |
|--------|---------------|-------------|----------------------------------|
| POST   | /auth/login   | none        | returns a bearer token           |
| GET    | /cases        | token       | list cases, `?status=` filter    |
| POST   | /cases        | token       | create case (validated)          |
| GET    | /cases/{id}   | token       | read one case                    |
| PUT    | /cases/{id}   | token       | update case (validated)          |
| DELETE | /cases/{id}   | token+admin | delete case (role-based control) |

## Run

```bash
php -S 127.0.0.1:8000 -t public
curl -X POST http://127.0.0.1:8000/auth/login \
  -H 'Content-Type: application/json' \
  -d '{"username":"admin","password":"AdminPass123"}'
```

Seed users: `admin` / `AdminPass123` (role admin), `viewer` / `ViewerPass123`
(role viewer). Passwords are stored as `password_hash` hashes in `schema.sql`.

## Tests

```bash
PHP_BIN=php bash tests/run.sh
```

Covers authentication (401 paths), login, create/read/update/delete,
validation (422), authorization (viewer cannot delete, 403), and 404s.

## Current status and limits (5 November 2026)

This is a local learning prototype, not a production-ready service. It was generated
for candidate review and has not been represented as the candidate's independent
implementation. No real employer code or data is included.

The 23 functional assertions check authentication, CRUD status codes, validation,
role-restricted deletion and missing routes. They do not prove security, load
capacity, complete data integrity or behavior on every input. Login tokens do not
expire; there is no rate limiting, password-reset flow, audit log or production
deployment. All authenticated users can read, create and update all demo cases;
only deletion is restricted to admin. This is the intended demo policy, not
per-user case isolation. Public deployment is not recommended as-is.

Demo account details in this repository are disposable local test fixtures, not
any person's real login. Never use these credentials for a real service.

## Prerequisites

PHP 8.3 with PDO SQLite and mbstring, bash and curl are needed. No Composer or
external PHP libraries are required. Run the commands from this folder.

See REVIEW.md for a plain-language walkthrough and TEST_RESULTS.txt for the
latest observed test output.
