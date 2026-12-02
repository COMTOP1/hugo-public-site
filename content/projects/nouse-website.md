---
title: "Nouse Website"
description: "Modernising the University of York student newspaper's website and CMS"
date: 2026-12-01
tags: ["TypeScript", "Next.js", "Astro", "PHP", "Docker", "Nouse"]
---

[Nouse](https://nouse.co.uk) is the University of York's student newspaper. Its website began in 2018 as **bCMS**, a
custom PHP content management system written to escape WordPress's performance problems. Between 2022 and 2024 the
public site was rewritten in Astro.

I started contributing in May 2025. Since then I have made over 770 commits, more than anyone else on the project,
and taken it from a PHP application towards a modern TypeScript stack, while the paper kept publishing throughout.

## What it looks like now

A single Docker Compose deployment runs:

- **Caddy**, terminating TLS and routing traffic
- **Astro** for the public reader site
- **Next.js** for the new admin and API (`edit-backend`)
- **PHP-FPM** for the parts of the old admin that haven't moved yet
- **MySQL** for data and **Valkey** for caching
- monitoring with Grafana and Netdata, plus automated backups

Jenkins builds the images in parallel and deploys to preview, development or production depending on the branch.
GitHub Actions run PHPStan, Prettier, Playwright, Prisma validation and config linting.

## What I've done

### 2025: performance and tooling

- Reworked the read-tracking schema and its cron job, added database indexes and capped article queries. One change
  made pages load **20× faster**.
- Added PHPStan and Prettier to CI, fixed email sending, moved the front end to Tailwind 4 and built a gallery.

### Late 2025: a new backend

- **Created `edit-backend` in Next.js.** About 22 API routes replaced the Astro site's direct database queries, so the
  reader site now gets all its data through one API.
- **Replaced Apache with Caddy** and PHP-FPM, and slimmed down the Docker images.
- **Built a new admin** with Google sign-in, role-based permissions, and pages for articles, featured content,
  editions, users and an audit log. It also has a rich-text and Markdown editor and signed preview links for drafts.
- Added **Valkey caching** for the homepage, articles, categories and editions, upgraded MySQL, and raised PHPStan from
  level 3 to **level 8**.
- Moved the Next.js app from the pages router to the app router, and added Grafana sign-in through the new auth.

### 2026: rebuilding the article editor

My largest change so far (115 files) **moved article creation and editing out of PHP and into Next.js**. It included:

- a save service with structured API errors and field-level validation
- converting publish times to UK time, and sanitising HTML
- the side effects of saving: social-posting flags, York SU syndication, and clearing the reader-site cache for the
  article's category, list and author pages
- moving the article cron jobs into the new backend
- around 30 unit test files

## Engineering challenges

- **Running two systems at once.** The PHP admin and the Next.js admin share one MySQL database while features move
  across one at a time. The new editor deliberately saves data exactly as the old one did, quirks included, so both
  can work side by side.
- **Security.** I fixed a stored XSS issue in embedded print-edition links, and replaced single-pass tag stripping with
  sanitising that repeats until the output stops changing.
- **Race conditions.** Saving an article no longer clears a "posted to social" flag set during the save, and no
  longer fails if a linked item was deleted in the meantime.
- **Operations.** Read-only volumes where possible, reproducible `npm ci` builds, Docker layer caching, and Redis
  Sentinel configuration.

## Tech stack

- **Now:** TypeScript, Next.js, React, Prisma, next-auth, zod, Vitest, Astro, Tailwind, Valkey, MySQL and Caddy
- **Legacy:** PHP 8.5, Twig and jQuery, being phased out
- **Infrastructure:** Docker Compose, Jenkins and GitHub Actions

## Source

[yorknouse/website on GitHub](https://github.com/yorknouse/website)
