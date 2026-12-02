---
title: "STV Web: Online Elections"
description: "A Single Transferable Vote election system for York Student Television"
date: 2026-10-20
tags: ["Go", "Elections", "LDAP", "Nomad", "YSTV"]
---

stv-web is the system York Student Television uses to run its elections with
[Single Transferable Vote](https://en.wikipedia.org/wiki/Single_transferable_vote). The README describes it, fairly, as
*"An email sending, AD authed, very much overengineered STV system that Liam made because he could!"*

I created it in March 2023 and have written almost all of it (202 of 205 commits on `main`). It has also been forked
and rebranded for [Nouse](/projects/nouse-website/), the University of York student newspaper.

## How an election runs

1. **Set up.** An admin signs in with their Active Directory account and creates an election. That means a name, the
   number of seats, the candidates, and optionally R.O.N. (Re-Open Nominations) as a real candidate.
2. **Voters.** Admins manage the voter list directly, or turn on self-registration with a QR code. Individual voters
   can be excluded from a particular election.
3. **Open.** Every eligible voter gets a **one-time voting link** by email, sent from a background goroutine.
4. **Vote.** Voters drag candidates into their order of preference and confirm. The link then stops working.
5. **Close and count.** The count runs as soon as the election closes, and admins can step through the results round
   by round.

## The counting engine

- Uses the **Droop quota**, with fractional surplus transfers and a small rounding tolerance.
- Breaks ties by most second preferences.
- Supports **multi-seat** elections, and checks that the number of winners equals the number of seats.
- Stores every round, so the count can be audited.
- Is tested against real ballot data from the 2022 Scottish local elections, in `.blt` format.

## Design decisions

- **Anonymous ballots.** In April 2024 I took the voter reference off stored ballots. A ballot now holds only the
  election and the ranked choices. Whether someone has voted is recorded separately on their one-time link, so
  ballots can't be traced back to voters.
- **No conventional database.** All state is a single Protocol Buffers file, cached in memory behind a read-write mutex.
  Each save writes a temporary file and renames it into place, so writes are atomic. For small, occasional society
  elections this is much easier to run than a database server.
- **A single binary.** Templates and static files are built in with `go:embed`, and the build version and commit
  appear in the admin page and logs.
- **Ballot encryption (experimental).** I have prototyped encrypting ballot choices and hashing vote links, so that
  even someone with access to the data file can't read or forge votes.

## Timeline

- **2023:** core app and STV engine, round-by-round results, voter registration, AD authentication, emails, Docker,
  Jenkins, and Nomad deployment with health checks (v0.5.0)
- **2024:** strict linting, moving IDs to UUIDs, a force-reset option, anonymous ballots and a switch to AGPLv3 (v0.8.0),
  multi-seat elections (v0.8.1), and build info shown in the UI (v0.8.2)
- **2025–2026:** the encryption prototype, refactoring the mail and error packages, mail TLS hardening, the Nouse fork,
  and keeping up with Go releases

## Tech stack

- **Backend:** Go with Echo, LDAP/AD authentication, and protobuf for storage
- **Frontend:** Go templates, Bulma, and jQuery UI for the drag-to-rank ballot
- **Deployment:** Docker, Jenkins and HashiCorp Nomad
- **Quality:** golangci-lint, NilAway and template linting in GitHub Actions

## Source

[ystv/stv-web on GitHub](https://github.com/ystv/stv-web)
