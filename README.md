# Match Arena Case Study

## Sprint 1 – SQL Server database

Match Arena tracks players as they join a matchmaking queue, play team matches and earn a new skill rating after each result. The sample data covers 20 players across five regions, with two completed matches per region.

[Case study requirements](./Match_Arena_Case_Study/docs/case_study_requirements.md) · [ER diagram](./Match_Arena_Case_Study/docs/MatchArena_ERD.png)

## Run the scripts

Connect to Microsoft SQL Server in SQL Server Management Studio (SSMS). Start with a fresh database and run the scripts in order. After step 1, select `MatchArenaDB` in each new query window.

| Step | Script | Purpose |
| --- | --- | --- |
| 1 | [create_database.sql](./Match_Arena_Case_Study/database/create_database.sql) | Create and select `MatchArenaDB`. |
| 2 | [create_table.sql](./Match_Arena_Case_Study/database/create_table.sql) | Create six tables, their keys and defaults, five check constraints and an index on queue region and status. |
| 3 | [insert_data.sql](./Match_Arena_Case_Study/database/insert_data.sql) | Load the sample players, queue entries, matches, teams and results, then calculate rating history. |
| 4 | [verify_constraint.sql](./Match_Arena_Case_Study/database/verify_constraint.sql) | Test valid and invalid records and list the database constraints and queue indexes. |

Run the sample data script once, before testing constraints. It uses fixed player and match IDs that assume both sequences start at 1.

**Before running step 4**, skip the five `ALTER TABLE` statements between tests 15 and 16. Step 2 already creates these constraints. In SSMS, run the sections above and below that block separately.

**Expected errors in step 4** – SQL Server should reject examples such as a duplicate username, a missing player reference and a negative rating. The script rolls back test inserts.

## Check the sample data

After step 3, run this query in `MatchArenaDB`. The actual and expected counts should match in every row.

```sql
SELECT 'Player' AS TableName, COUNT(*) AS ActualRows, 20 AS ExpectedRows FROM Player
UNION ALL
SELECT 'MatchmakingQueue', COUNT(*), 200 FROM MatchmakingQueue
UNION ALL
SELECT 'Match', COUNT(*), 10 FROM [Match]
UNION ALL
SELECT 'MatchParticipant', COUNT(*), 40 FROM MatchParticipant
UNION ALL
SELECT 'MatchResult', COUNT(*), 10 FROM MatchResult
UNION ALL
SELECT 'LeaderboardEntry', COUNT(*), 40 FROM LeaderboardEntry;
```

## How ratings work

Each match has two teams of two players. The sample data script joins `MatchParticipant` with `MatchResult` to award 20 points for a win or subtract 20 for a loss. It stores each new rating in `LeaderboardEntry` and keeps the starting rating in `Player`.

For example, ShadowHunter starts at 1,200, wins match 1 to reach 1,220 and loses match 6 to return to 1,200.
