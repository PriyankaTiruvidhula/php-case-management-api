# Review the PHP case-management API

## What this is

A small backend for a queue of cases, similar in domain to a citizen-service
request tracker. It uses only invented demo records. It is a new AI-generated
prototype prepared for Naga to study and review, not a claim of her past work.

## A concrete example

1. A demo admin logs in. The server verifies the password hash and returns a
   random bearer token.
2. A request with that token creates a case with a title, description, status
   and priority. The server validates inputs and writes the case to SQLite.
3. A client can list cases, filter by status, read one case and update it.
4. A viewer can do the same read/create/update operations, but cannot delete.
   Deletion requires the admin role.
5. Missing/invalid credentials return 401, prohibited deletion 403, missing
   records 404, malformed JSON 400 and invalid case fields 422.

## How the files work together

- public/index.php: receives requests, decodes JSON, checks authentication and
  routes requests to the relevant action.
- src/Auth.php: verifies demo login credentials and looks up bearer tokens.
- src/Database.php: opens SQLite, enables foreign keys and initializes schema.
- src/CaseRepository.php: uses prepared SQL statements to create/read/update/
  delete cases and validates case fields.
- schema.sql: defines tables and two disposable demo users.
- tests/run.sh: starts a local server, runs 23 functional assertions and cleans up
  its temporary server and database.

## Run and inspect it

Follow README.md. Start with the tests, then run the local server and send the
example login request. No paid account, API key or real personal information is
needed. This package does not bundle PHP itself.

## What to understand before a CV claim

Try explaining these in your own words, then make and test a small change:

- Why does the client send a token instead of a password on every request?
- How does a prepared SQL statement differ from joining user text into SQL?
- Where is deletion restricted, and which operations are still open to viewers?
- What do 400/401/403/404/422 mean in this API?
- What would be needed before exposing it publicly?

A useful first extension is to restrict case updates to the creator or admin,
then add tests proving both allowed and denied requests. That is a proposed
exercise, not an implemented feature.

## CV and publication status

This prototype is prepared for GitHub publication and has not been added to
submitted CVs. Do not describe it as independently implemented by Naga.
After review, any future CV wording must reflect what she actually understood,
changed and tested, with AI assistance disclosed where needed. It must remain
distinct from professional employment and her existing projects.

GitHub publication permission and the separate instruction not to put GitHub
links in CVs are different things. This package changes neither.
