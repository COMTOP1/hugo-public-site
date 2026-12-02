---
title: "MV Controller"
description: "Centrally controlled multiviewer screens, with a web viewer and a Linux kiosk player"
date: 2026-11-28
tags: ["Go", "React", "Python", "WebSocket", "PostgreSQL"]
---

MV Controller drives a set of multiviewer screens from one place. Each display connects to the server, registers
itself, and is assigned a multiview: a grid of cells, each showing a web page, a YouTube stream or a direct video feed.
An admin dashboard lets you change what every screen shows, live.

It is a collaboration with Ava Glass, who started the project in May 2026. The repository is private, so this page gives a high-level overview.

## Who built what

Ava built the foundations: the original Go service and React client, the first database tables and client APIs, the
first version of the viewer, and the admin dashboard.

I took on the real-time backend and the native viewer:

- **WebSocket layer.** I reworked it into a client package with a hub, publishing, and command handling for
  registration and requests.
- **Live updates.** Changes in the database go out to connected screens immediately using PostgreSQL `LISTEN/NOTIFY`, with no
  polling.
- **Admin features.** Renaming and deleting, CORS, and health checks.
- **Audio waveforms.** Each cell in the web viewer shows a live waveform, so you can see at a glance whether a feed has
  sound.
- **Hardening.** Security and CSP headers with tests, plus TLS and mTLS support.
- **Delivery.** The Jenkins pipeline, Docker deployment, and release packaging.

## pyviewer

I also wrote **pyviewer**: a Linux kiosk app in Python and Tk that speaks the same WebSocket protocol as the
browser viewer.

- Each grid cell runs its own embedded `mpv` player, with `yt-dlp` for YouTube sources.
- Each cell's audio goes to its own private PulseAudio/PipeWire sink. Nothing plays out loud, but the app can read the
  audio and draw a live FFT waveform per cell.
- Each screen's client ID comes from its MAC address, so a display can boot straight from a live USB and pick up
  its assignment.
- Releases are built automatically from tags as `.deb`, Arch and Python wheel packages.

## Tech stack

- **Backend:** Go with chi, gorilla/websocket, pgx and golang-migrate, documented with Swagger
- **Database:** PostgreSQL
- **Frontend:** React, TypeScript, Vite and video.js
- **Native viewer:** Python, Tk and mpv
- **CI/CD:** GitHub Actions, golangci-lint, Docker and Jenkins
