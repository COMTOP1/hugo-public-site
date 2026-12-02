---
title: "YSTV Web Auth"
description: "Single sign-on, identity and permissions for York Student Television"
date: 2026-06-26
tags: ["Go", "PostgreSQL", "Auth", "JWT", "Nomad", "YSTV"]
---

web-auth is York Student Television's central sign-on and identity service. Members log in once and are signed in
across YSTV's internal tools, and other services, including my own [Streamer](/projects/ystv-streamer/), check their
JWTs to decide what a user may do.

Rhys Milling started the project in 2020. It had been quiet for over a year when I picked it up in May 2023. Since then I have
written about **89% of the commits and about 95% of the code in the repository today**, and taken it from v0.6 to
v1.1.

## What it does

- **Sign-in:** session cookies with "remember me", redirect callbacks limited to approved domains, signup, and
  password reset by emailed link
- **Tokens:** signed JWTs for YSTV services, plus long-lived API tokens that users can create and revoke themselves
- **Permissions:** users, roles and permissions in an RBAC model, enforced by middleware on every protected route
- **Admin panel:**
  - full management of users, roles and permissions, including enabling and disabling accounts and resetting
    passwords
  - avatars stored on S3
  - **impersonation**, so a SuperUser can see exactly what another user sees
- **Officerships:** records of YSTV's committee members, their teams, terms of office and email aliases
- **Compatibility API:** an XML endpoint that mimics Atlassian Crowd, with app credentials managed per app, so tools
  built for Crowd can sign in with YSTV accounts

## What I did

### 2023: the rewrite

- Replaced the deprecated `dgrijalva/jwt-go` with `golang-jwt`.
- Moved from gorilla/mux to **Echo** and split the code into proper packages.
- Restructured the templates and moved list rendering into Go, which made pages load **around 200× faster**.
- Added sorting, search and pagination, plus full management of users, roles and permissions.
- Added API token management, MJML email templates and user impersonation.
- Security fixes, including using `crypto/rand` for every generated secret.
- Shipped as a series of reviewed pull requests, released as v0.7.x.

### 2024: officerships and v1.0

- Added template linting and NilAway to CI.
- Built the **Officerships** feature: officers, teams, history and email aliases.
- Moved the remaining raw SQL to squirrel's query builder, and released **v1.0.0** in August 2024.

### 2025: structure and polish

- Gave the Crowd compatibility layer its own package and an admin UI for managing apps.
- Added avatar storage on S3.
- Moved data access behind **repository interfaces with generated mocks**, which made the code much easier to test.
- Standardised error handling and moved to structured logging with zerolog.
- Added a pronouns field and tidied the UI, across releases v1.1.0 to v1.1.6.

### 2026: upkeep

- Dependency and deprecation updates, plus Docker and Jenkins fixes.
- Now working on **passkey (WebAuthn) support**, for both passwordless login and two-factor.

## Engineering notes

- **Keeping old systems working.** The service had to modernise without breaking the systems and tools that already
  depend on it, which is why the Crowd-compatible API exists.
- **Release process.** Each merge to main deploys to a development environment, and each semver tag deploys to
  production on HashiCorp Nomad. The version and commit are built into a minimal `scratch` image.
- **Code review.** Most of the 2023 rewrite was reviewed by Marks Polakovs, which taught me a lot about idiomatic Go.

## Tech stack

- **Backend:** Go, Echo, golang-jwt and gorilla/sessions
- **Database:** PostgreSQL with sqlx and squirrel, and Goose migrations built into the binary
- **Frontend:** Go templates with Bulma, and MJML for emails
- **Infrastructure:** Docker, Jenkins and Nomad, with S3 for avatars
- **Quality:** golangci-lint, NilAway, template linting, and gomock with testify

## Source

[ystv/web-auth on GitHub](https://github.com/ystv/web-auth)
