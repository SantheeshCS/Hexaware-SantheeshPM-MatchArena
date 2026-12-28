# Match Arena requirements

[ER diagram](./MatchArena_ERD.png) · [SQL scripts](../database/) · [Database setup](../../README.md)

## Goal

Nexus Games Studio currently groups players every two minutes. Match Arena should form a balanced match as soon as enough compatible players are waiting in the same region. Players who wait longer can match across a wider skill range.

The application runs in a Python 3.13 console and stores its data in SQL Server. The requirements below cover all four sprints. The [Sprint 1 scripts](../database/) provide the database and sample data.

## What a player should experience

1. A registered player joins a regional queue or cancels a waiting entry. A missing player ID raises `PlayerNotFoundError`. An active ban raises `PlayerBannedError`.
2. The matchmaker checks skill ratings and wait times. Ranked play uses a stricter rating range than casual play. Every 10 seconds, a scheduled task widens the range for players past the waiting threshold.
3. If too few players qualify, the queue stays unchanged. Once a balanced group is available, the service claims the group in one operation. Two workers must never assign a player to different matches at the same time.
4. All participants receive a match notification concurrently. After the result is recorded, the service recalculates each participant’s rating and refreshes the regional leaderboard.

**Performance target** — With 2,000 concurrent players across five regions, every player must enter a match in under 15 seconds. Measure each wait from queue entry to match formation. A regional average cannot establish that every player met the target.

## Sprint 1 · Database design · Days 1–2

Create `MatchArenaDB` with six tables and five foreign keys. Use identity keys and `DATETIME2(6)` for event times.

| Table | Data and rules | Sample rows in this project |
| --- | --- | ---: |
| `Player` | Unique username, region and skill rating. New players start at 1,000 and default to `Offline`. | 20 |
| `MatchmakingQueue` | Link to a player. Store region, rating, join time and status. Default to `Waiting` and index `(Region, Status)`. | 200 |
| `[Match]` | Store region, formation time and status. Default to `InProgress`. | 10 |
| `MatchParticipant` | Link a player to a match and record a positive team number. | 40 |
| `MatchResult` | Link to a match and record the winning team and result time. | 10 |
| `LeaderboardEntry` | Link to a player and record the rating and update time. | 40 |

For the sprint review, show the ER diagram and run the scripts on a fresh database. Verify at least 10 rows per table and at least 200 in the busiest table. Demonstrate valid and invalid inserts for unique keys, foreign keys and checks. Confirm the defaults when values are omitted. Ratings must stay nonnegative and team numbers must be positive.

## Sprint 2 · Python domain model · Days 3–5

- Create one class per table in `entity/`. Use default constructor arguments, private backing attributes and validated properties. Keep SQL in the data access layer.
- Define an abstract `MatchmakingStrategy` with `RankedStrategy` and `CasualStrategy` implementations.
- Demonstrate both strategies against the same queue. Show how validation handles invalid values without connecting to SQL Server.

## Sprint 3 · Services and simulation · Days 6–8

Define `IMatchArenaService` as a Python abstract base class in `dao/`. Exercise the service rules in memory before adding database access.

| Operation | Python methods |
| --- | --- |
| Join or cancel | `enqueue_player(player_id, region)`, `dequeue_player(queue_entry_id)` |
| Form a match and record its outcome | `form_match(region)`, `submit_match_result(match_id, winning_team)` |
| Update ratings and read rankings | `update_rating(player_id, match_id)`, `get_leaderboard_snapshot(region, top_n)` |
| Apply or lift a temporary ban | `ban_player(player_id, duration, reason)`, `unban_player(player_id)` |

Simulate random arrivals with a producer per player session, a bounded queue and a worker pool. Run the skill-range check every 10 seconds, calculate regional statistics concurrently and notify the matched players.

Implement `get_players_by_status`, `get_queue_depth_by_region`, `get_long_waiting_players` and `get_top_players` on collections. Cover empty inputs, tied ratings and wait-time boundaries. Define the two player errors in `exception/` and handle them in the console.

## Sprint 4 · Integration and tests · Days 9–12

- **Storage** — Put `PropertyUtil` and `DBConnection` in `util/`. Load connection settings from a local configuration file and keep credentials out of Git. Implement all eight operations in `MatchArenaServiceImpl` with `pyodbc`, parameterized SQL and transactions for related writes. Batch buffered events and close connections after use.
- **Console** — Start the simulation in `main/`. Refresh queue depth and average wait by region and skill tier, matches per minute and each region’s top 10 every few seconds. Support manual bans and unbans. Handle invalid input without stopping the application.
- **Tests** — Write at least 25 tests in `tests/` with `unittest` or `pytest`. Mock data access in service tests. Include a parameterized boundary test, verify exception types and messages, and exercise every menu action against a test database.
- **Acceptance** — Cover balanced and insufficient queues, wider skill ranges, both player errors, strategy differences, concurrent claims, analytics, a single saved rating update per result and the 2,000-player latency target.

Add `__init__.py` to each Python package. End each sprint with a demo and tag the reviewed commit on `casestudy` as `sprint-1` through `sprint-4`. For the final review, include setup steps, run and test commands, screenshots and a 10-minute walkthrough.
