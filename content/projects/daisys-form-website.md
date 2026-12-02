---
title: "Event Booking Platform"
description: "A booking site and admin back office for ticketed social events"
date: 2026-11-28
tags: ["TypeScript", "Next.js", "PostgreSQL", "Docker", "Nomad"]
---

A booking website with an admin back office, built for a small events organiser running two recurring ticketed
evenings. I am the sole developer, and I have been building and maintaining it since March 2026. The repository is private, so this page gives a high-level overview.

## What it does

Each event series has its own subdomain and a short `/book` link. Guests pick a date and book through a validated form.
Behind that is an admin site where the organiser can:

- open, close and reopen dates
- edit, move, cancel or delete bookings, with the guest emailed automatically (confirmation, rejection, date
  cancelled, date full)
- arrange bookings onto tables and export a printable PDF seating plan
- review an audit log of every change made in the back office

Because it stores personal data, I built UK GDPR handling in from the start. That covers privacy and cookie notices,
automatic clean-up of data past its retention period, and a process for people's data requests.

## Tech stack

- **App:** TypeScript, Next.js (App Router), React and Tailwind
- **Data:** PostgreSQL through Prisma
- **Email:** MJML and Handlebars templates sent with Nodemailer
- **Testing:** Vitest with unit tests, mocked integration tests and real-database integration tests, run in GitHub Actions
- **Deployment:** Docker images built by Jenkins and scheduled on HashiCorp Nomad, with a preview environment for each branch and a separate container for scheduled jobs

## Things I enjoyed

- **Running Next.js behind mTLS.** I swapped `next start` for a small custom Node server so the app only accepts
  connections from the reverse proxy's client certificate. Sending SIGHUP reloads the certificates without a restart.
- **A strict Content Security Policy.** It is nonce-based and still works with the inline styles Next.js produces.
- **Running several instances in production.** I made the app safe to run as more than one Nomad instance.
