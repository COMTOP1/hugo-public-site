---
title: "YSTV Streamer"
description: "Taking one live stream and sending it to many places at once, for York Student Television"
date: 2026-10-13
tags: ["Go", "WebSocket", "ffmpeg", "Docker", "YSTV"]
---

Streamer is the tool [York Student Television](https://ystv.co.uk) uses to take a single incoming RTMP feed and
send it to several destinations at once: the YSTV website, YouTube, Facebook and any other RTMP endpoint. It can
also record the stream to disk at the same time. In the words of the README, it's *"A better streaming solution!"*

I created the project in March 2022 and have written almost all of it: 593 of its 596 commits.

## How it works

The project has three components, which share a common Go module:

- **Server.** A web UI and JSON API for starting, stopping, saving, recalling and resuming streams, with live status
  for each one. It also drives YSTV's on-air "transmission light" (on air, rehearsal and off).
- **Forwarder.** Runs one `ffmpeg` process per destination, copying the stream without re-encoding.
- **Recorder.** Writes the stream to an `.mkv` file, also without re-encoding.

The forwarder and recorder connect *out* to the server over a WebSocket and exchange typed JSON messages. Each
message has an action, a stream ID, a payload and a request ID so replies can be matched. Connections also do a
version handshake and ping/pong keepalives.

## How it evolved

- **2022: first version.** The server started separate forwarder and recorder programs over SSH. Over that year I
  added optional recording, transmission-light integration, ffmpeg statistics every five seconds, a move from static
  HTML to templates, and saving and recalling stream configurations in SQLite.
- **2023: the rewrite.** I moved from gorilla/mux to Echo, **replaced SSH with long-lived WebSocket agents**, and
  added Docker images, a Jenkins pipeline and health checks. In December I pulled the message protocol into a shared
  `common` module.
- **2024: reliability.** This was a long stretch of WebSocket hardening: request IDs, never marshalling a Go channel,
  structured decoding and panic recovery. I also added a **stream watchdog**, moved status to JSON, ran the recorder as
  a non-root user, and added NilAway to CI.
- **2025–2026: auth and upkeep.** Site-wide authentication backed by YSTV's web-api JWTs with permission checks, an
  API endpoint, the build commit shown in the UI, a lint clean-up, and keeping up with Go releases.

## Things I'm proud of

- **The watchdog.** Every 15 seconds it checks every active stream with both the forwarder and the recorder at once,
  and cleans up any that have failed.
- **Deploys that wait for live streams.** Before deploying, the Jenkins pipeline asks the running server whether
  anything is live, and skips the deploy if it is. Nobody's broadcast gets cut off by a release.
- **Learning concurrency the hard way.** Commit messages like *"Messages are getting lost somewhere"* and
  *"Closing a closed channel doesn't work very well"* record how I learned to write concurrent Go that holds up.
- **Low resource use.** Using `-c copy` throughout means forwarding and recording cost very little CPU.

## Tech stack

- **Language:** Go, about 5,000 lines across the server, forwarder, recorder and common modules
- **Web:** Echo, gorilla/websocket, server-rendered Go templates with jQuery
- **Storage:** started on SQLite, now a protobuf-serialised file store
- **Media:** ffmpeg
- **CI/CD:** GitHub Actions (golangci-lint, NilAway, template linting), Docker and Jenkins

## Source

[ystv/streamer on GitHub](https://github.com/ystv/streamer)
