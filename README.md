<div align="center">

# YaRs

**Your money in jars.**

An offline-first personal finance app, written entirely in Rust, that splits one real savings account into virtual "jars" so you always know what every coin is for.

![Rust](https://img.shields.io/badge/Rust-1.100-orange?logo=rust)
![Edition](https://img.shields.io/badge/edition-2024-blue)
![Dioxus](https://img.shields.io/badge/UI-Dioxus%200.7-purple)
![SQLite](https://img.shields.io/badge/DB-SQLite-003B57?logo=sqlite)
![Platform](https://img.shields.io/badge/platform-Android-3DDC84?logo=android)
![Status](https://img.shields.io/badge/status-early%20development-yellow)

</div>

---

## Table of contents

- [The problem](#the-problem)
- [The idea](#the-idea)
- [Core concepts](#core-concepts)
- [How it works](#how-it-works)
- [Features](#features)
- [Tech stack](#tech-stack)
- [Architecture](#architecture)
- [Project structure](#project-structure)
- [Modules](#modules)
- [Getting started](#getting-started)
- [Development](#development)
- [Roadmap](#roadmap)
- [Design principles](#design-principles)
- [Contributing](#contributing)
- [License](#license)
- [About the name](#about-the-name)

---

## The problem

Many people save by moving money into a single secondary account, usually one that pays interest. Over time that account holds money meant for very different things: an emergency fund, a trip, car maintenance, a new laptop, yearly insurance.

The bank only shows **one balance**. It does not tell you:

- how much of that balance belongs to each goal,
- how much you can actually spend on one goal without eating into another,
- whether what you _think_ you have adds up to what the bank _says_ you have.

Opening one bank account per goal is impractical, and spreadsheets are slow to update from a phone. The result is that people either stop tracking, or they spend money that was already promised to something else.

## The idea

YaRs keeps **one real bank account** and divides its balance into **logical buckets** (the "jars"). The money never moves between accounts: the app only keeps track of how much of the real balance is assigned to each purpose.

- Every pay period you make a **contribution** to the account and **split it** across your buckets.
- When you spend from that account, the expense is **deducted from one bucket**.
- At any moment you can **compare** the real bank balance with the sum of all buckets and spot differences.

The app is designed for **quick capture**: registering a contribution or an expense should take seconds, from the phone, with no internet connection.

## Core concepts

| Concept             | Code name      | Description                                                                                                          |
| ------------------- | -------------- | -------------------------------------------------------------------------------------------------------------------- |
| Bank account        | `BankAccount`  | The real account at a financial institution where the money actually lives.                                          |
| Bucket (jar)        | `Bucket`       | A logical balance inside a bank account, tied to one purpose (e.g. "Emergency fund"). Buckets are not real accounts. |
| Contribution        | `Contribution` | Money deposited into a bank account, usually once per pay period. It can be an initial or a regular contribution.    |
| Allocation          | `Allocation`   | The part of a contribution assigned to a specific bucket. A contribution is split into one or more allocations.      |
| Unallocated balance | —              | Money that has been contributed but not yet assigned to any bucket.                                                  |
| Reconciliation      | —              | Comparing the real account balance with the sum of the buckets plus the unallocated balance.                         |

> Credit card expenses can be recorded for reference, but they **do not touch the buckets**, because that money does not come out of the savings account.

## How it works

```text
            Pay day
               │
               ▼
     ┌───────────────────┐
     │   Contribution    │   e.g. 1,000 deposited into the savings account
     └─────────┬─────────┘
               │ split
   ┌───────────┼────────────┬──────────────┐
   ▼           ▼            ▼              ▼
┌───────┐  ┌────────┐  ┌──────────┐  ┌─────────────┐
│ Trip  │  │  Car   │  │Emergency │  │ Unallocated │
│  300  │  │  200   │  │   400    │  │     100     │
└───────┘  └────────┘  └──────────┘  └─────────────┘
               │
               ▼  expense paid from the savings account
           Car: 200 → 50

   Real bank balance  ==  Σ buckets + unallocated  ?
```

A contribution moves through simple states while it is being split: **unallocated**, **partially allocated** and **allocated**.

_(Amounts are illustrative.)_

## Features

### First release (offline, single user)

- Local sign-in to protect the app on the device.
- Register bank accounts and their financial institution.
- Create, rename and deactivate buckets.
- Register contributions (initial and regular).
- Split a contribution across buckets.
- See every bucket's balance at a glance.
- Everything stored locally in SQLite; no network required.

### Planned

- Expenses deducted from a bucket.
- Credit card expenses tracked separately.
- Balance reconciliation against the real account.
- Roles and permissions.
- Web version and HTTP API.
- Synchronization between the phone and the server.

## Tech stack

| Area                         | Choice                                                                        | Why                                                                                                                 |
| ---------------------------- | ----------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------- |
| Language                     | **Rust** (edition 2024, toolchain pinned to 1.100)                            | One language for mobile, web and server; safety and performance.                                                    |
| UI framework                 | **[Dioxus](https://dioxuslabs.com/) 0.7**                                     | Write the UI in Rust and ship a single Android APK; the same components can later target the web.                   |
| Database access              | **[sqlx](https://github.com/launchbadge/sqlx)**                               | Async, compile-time checked SQL, and support for both SQLite and PostgreSQL.                                        |
| Local database               | **SQLite**                                                                    | Embedded, offline, zero setup on the phone.                                                                         |
| Server (phase 2)             | **[Axum](https://github.com/tokio-rs/axum)** + **[Tokio](https://tokio.rs/)** | Ergonomic, modular HTTP framework from the Tokio ecosystem.                                                         |
| Server database (phase 2)    | **PostgreSQL**                                                                | Multi-user, robust, runs locally with Docker.                                                                       |
| Auth on the server (phase 2) | **JWT** and cookies                                                           | Stateless auth for the web and API. Never stored on the phone.                                                      |
| Sync (phase 3)               | **Custom batch framework**                                                    | A minimal, simplified Rust take on the ideas of Spring Batch, to sync changes in batches when connectivity returns. |
| Identifiers                  | **UUID v7**                                                                   | Time-ordered, globally unique IDs that can be generated offline without collisions.                                 |
| Tooling                      | `dioxus-cli`, `rustfmt`, `clippy`                                             | Build, format and lint.                                                                                             |

## Architecture

YaRs uses its **own layered architecture**, inspired by (but not strictly following) ports and adapters. The main goal is to keep the code **decoupled**:

- The **core crates** contain the domain and business logic and know nothing about Dioxus, Axum or HTTP.
- The **mobile app** and the future **server** are thin delivery layers that consume the same core crates.
- The persistence layer is isolated so the database engine can change (SQLite today, PostgreSQL later) without touching business rules.

```text
          ┌────────────────────┐        ┌────────────────────┐
          │    apps/mobile     │        │       server       │
          │  (Dioxus, APK)     │        │ (Axum, JWT) phase 2│
          └─────────┬──────────┘        └─────────┬──────────┘
                    │                             │
                    └──────────────┬──────────────┘
                                   ▼
     ┌──────────────────────────────────────────────────────────┐
     │                    Shared core (yars/)                   │
     │                                                          │
     │   ┌────────┐     ┌────────┐     ┌────────┐               │
     │   │  dcl   │◄────│  fmt   │     │  moca  │──► database   │
     │   └────────┘     └────────┘     └────────┘               │
     │        ▲              │                                  │
     │        │              ▼                                  │
     │        │        ┌──────────┐                             │
     │        └────────│ backend  │──► SQLite / PostgreSQL      │
     │                 └──────────┘                             │
     └──────────────────────────────────────────────────────────┘
```

## Project structure

The repository is a **virtual Cargo workspace** (no root package).

```text
yars/
├── Cargo.toml               # workspace definition and shared dependencies
├── Cargo.lock
├── rust-toolchain.toml      # pinned Rust toolchain
├── .rustfmt.toml            # formatting rules
├── clippy.toml              # lint configuration
├── .env.example             # environment variables template (copy to .env)
├── .gitignore
│
├── apps/
│   └── mobile/              # yars-mobile: Dioxus Android app (binary)
│       ├── Dioxus.toml
│       ├── assets/
│       └── src/
│
├── yars/                    # shared core, no UI and no HTTP
│   ├── dcl/                 # yars-dcl: Data Core Library
│   ├── moca/                # yars-moca: users and access control
│   ├── fmt/                 # yars-fmt: Finance Management Toolkit
│   └── backend/             # yars-backend: persistence layer (sqlx + migrations)
│
├── server/                  # yars-server: HTTP API and web (phase 2)
├── tests/                   # end-to-end tests (later)
├── docker/                  # local PostgreSQL and services (phase 2)
└── doc/                     # project documentation
```

Crates are named `yars-*` and imported as `yars_*` (for example `use yars_fmt::...`). The prefix avoids clashes with standard library modules such as `std::fmt`.

## Modules

### `yars-dcl` — Data Core Library

The foundation shared by every other crate.

- Domain entities and value objects.
- Shared domain catalogs that do not belong to a specific module (such as geographic data).
- Common auditing logic: every record tracks when and by whom it was created or updated, and supports soft deletion.

### `yars-moca` — Management-Oriented Access Control

Everything related to people using the app.

- User registration and profile data, including addresses.
- Local sign-in and credential security (password hashing).
- Input validation for user data.
- Future: sessions, roles and permissions.

`moca` is intentionally independent from `backend` and manages its own database access, so access control can evolve on its own.

### `yars-fmt` — Finance Management Toolkit

The heart of YaRs: the business rules that are the same on Android and on the web.

- Bank accounts and financial institutions.
- Buckets and their balances.
- Contributions and how they are split into allocations.
- Contribution states and the rules that move between them.
- Future: expenses, credit card tracking and reconciliation.

### `yars-backend` — Persistence layer

- Database access with `sqlx`.
- Migrations, organized per engine (`migrations/sqlite`, later `migrations/postgres`).
- Infrastructure code that does not fit in the other core crates.

### `yars-mobile` — Android app

- Dioxus components, screens and navigation.
- Builds the Android APK.
- Consumes `dcl`, `fmt`, `moca` and `backend`.

### `yars-server` — HTTP server _(phase 2)_

- Axum-based web and HTTP API.
- JWT and cookie-based authentication.
- Consumes the same core crates as the mobile app.

## Getting started

> ⚠️ YaRs is in early development. Expect breaking changes.

### Prerequisites

- [rustup](https://rustup.rs/) (the pinned toolchain in `rust-toolchain.toml` installs automatically)
- Dioxus CLI:
  ```bash
  cargo install dioxus-cli --version 0.7.10 --locked
  ```
- For Android builds:
  - Android SDK and NDK (easiest through Android Studio)
  - Java JDK 17+
  - The Android Rust targets:
    ```bash
    rustup target add aarch64-linux-android armv7-linux-androideabi x86_64-linux-android i686-linux-android
    ```
  - `ANDROID_HOME` and `ANDROID_NDK_HOME` environment variables set
- Optional: `sqlx-cli` for running migrations manually:
  ```bash
  cargo install sqlx-cli --no-default-features --features sqlite,rustls
  ```

### Clone and check

```bash
git clone https://github.com/<your-user>/yars.git
cd yars
cp .env.example .env
cargo check --workspace
```

### Run the Android app

With an emulator running or a device connected over USB (with USB debugging enabled):

```bash
cd apps/mobile
dx serve --platform android
```

### Build an APK

```bash
cd apps/mobile
dx bundle --platform android --release
```

## Development

```bash
# Format
cargo fmt --all

# Lint
cargo clippy --workspace --all-targets -- -D warnings

# Test
cargo test --workspace
```

### Conventions

- All code, identifiers and commit messages are in **English**.
- Types in `PascalCase`, functions and fields in `snake_case`.
- Business logic lives in the core crates, never in UI components or HTTP handlers.
- No PostgreSQL-specific code until phase 2.
- Small, finished increments are preferred over large unfinished ones.

## Roadmap

- [ ] **Phase 1 — Offline Android app.** Dioxus UI and core logic, local SQLite, single user. Ships as one APK.
- [ ] **Phase 2 — Web server.** Axum HTTP API and web version with its own PostgreSQL database and JWT authentication.
- [ ] **Phase 3 — Batch synchronization.** A custom, minimal batch-processing framework (inspired by Spring Batch) that uploads the phone's changes to the server when the connection comes back.

## Design principles

- **Offline first.** The phone is the source of truth for the user; the network is optional.
- **Quick capture.** Recording money should take seconds.
- **One language.** Rust from the database to the UI.
- **Decoupled core.** Domain and business rules do not depend on any framework.
- **Auditable data.** Records are never physically deleted and always know who changed them and when.

## Contributing

YaRs is currently a personal learning project, but issues and suggestions are welcome.

1. Fork the repository.
2. Create a branch: `git checkout -b feature/short-description`.
3. Make sure `cargo fmt`, `cargo clippy` and `cargo test` pass.
4. Open a pull request explaining **what** changes and **why**.

## License

License to be defined. Until a `LICENSE` file is added, all rights are reserved.

## About the name

**YaRs** sounds almost the same in English and Spanish and evokes _jars_, the classic image of saving money in labeled jars. The **"Rs"** stands for **Rust**.
