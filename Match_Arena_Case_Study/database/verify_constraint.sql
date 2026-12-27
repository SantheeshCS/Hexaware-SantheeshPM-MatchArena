-- Test 1 – Valid record

BEGIN TRANSACTION;

INSERT INTO Player (UserName, Region, SkillRating, Status)
VALUES ('TestPlayer', 'Asia', 1500, 'Online');

SELECT * FROM Player
WHERE UserName = 'TestPlayer';

ROLLBACK;
GO

-- Test 2 – Duplicate primary key

BEGIN TRANSACTION;

SET IDENTITY_INSERT Player ON;

INSERT INTO Player
    (PlayerId, UserName, Region, SkillRating, Status)
VALUES
    (1, 'TestPlayer', 'Asia', 1500, 'Online');

SET IDENTITY_INSERT Player OFF;

ROLLBACK;
GO

--Test 3 – Valid username

BEGIN TRANSACTION;

INSERT INTO Player (UserName, Region)
VALUES ('CyberWarrior', 'Asia');

SELECT * FROM Player
WHERE Username = 'CyberWarrior';

ROLLBACK;
GO

-- Test 4 – Duplicate username

BEGIN TRANSACTION;

INSERT INTO Player (UserName, Region)
VALUES ('ShadowHunter', 'Europe');

ROLLBACK;
GO

--Test 6 – Invalid NULL value

BEGIN TRANSACTION;

INSERT INTO Player (Username, Region)
VALUES ('FireKing', NULL);

ROLLBACK;
GO

-- Test 7 – Player default values

BEGIN TRANSACTION;

INSERT INTO Player (Username, Region)
VALUES ('NewGamer', 'Asia');

SELECT Username, Region, SkillRating, Status
FROM Player
WHERE Username = 'NewGamer';

ROLLBACK;
GO

-- Test 8 – MatchmakingQueue default value

BEGIN TRANSACTION;

INSERT INTO MatchmakingQueue
    (PlayerID, Region, SkillRating, JoinedAt)
VALUES
    (1, 'Asia', 1200, SYSDATETIME());

SELECT *
FROM MatchmakingQueue
WHERE QueueEntryID = SCOPE_IDENTITY();

ROLLBACK;
GO

BEGIN TRANSACTION;

INSERT INTO [Match] (Region, FormedAt)
VALUES ('Asia', SYSDATETIME());

SELECT *
FROM [Match]
WHERE MatchId = SCOPE_IDENTITY();

ROLLBACK;
GO

-- Test 10 – Explicit NULL instead of default

BEGIN TRANSACTION;

INSERT INTO Player (Username, Region, SkillRating)
VALUES ('TestGamer', 'Asia', NULL);

ROLLBACK;
GO

-- Test 11 – MatchmakingQueue → Player

BEGIN TRANSACTION;

INSERT INTO MatchmakingQueue
    (PlayerID, Region, SkillRating, JoinedAt)
VALUES
    (9999, 'Asia', 1200, SYSDATETIME());

ROLLBACK;
GO

-- Test 12 – MatchParticipant → Matches

BEGIN TRANSACTION;

INSERT INTO MatchParticipant (MatchID, PlayerID, Team)
VALUES (9999, 1, 1);

ROLLBACK;
GO

-- Test 13 – MatchParticipant → Player

BEGIN TRANSACTION;

INSERT INTO MatchParticipant (MatchID, PlayerID, Team)
VALUES (1, 9999, 2);

ROLLBACK;
GO

-- Test 14 – MatchResult → Matches

BEGIN TRANSACTION;

INSERT INTO MatchResult (MatchID, WinningTeam, RecordedAt)
VALUES (9999, 1, SYSDATETIME());

ROLLBACK;
GO

--Test 15 – LeaderboardEntry → Player

BEGIN TRANSACTION;

INSERT INTO LeaderboardEntry
    (PlayerID, SkillRating, UpdatedAt)
VALUES
    (9999, 1250, SYSDATETIME());

ROLLBACK;
GO

ALTER TABLE Player
ADD CONSTRAINT CK_Player_SkillRating
CHECK (SkillRating >= 0);

ALTER TABLE MatchmakingQueue
ADD CONSTRAINT CK_MatchmakingQueue_SkillRating
CHECK (SkillRating >= 0);

ALTER TABLE MatchParticipant
ADD CONSTRAINT CK_MatchParticipant_Team
CHECK (Team > 0);

ALTER TABLE MatchResult
ADD CONSTRAINT CK_MatchResult_WinningTeam
CHECK (WinningTeam > 0);

ALTER TABLE LeaderboardEntry
ADD CONSTRAINT CK_LeaderboardEntry_SkillRating
CHECK (SkillRating >= 0);
GO


-- Test 16 – Valid skill rating

BEGIN TRANSACTION;

INSERT INTO Player (Username, Region, SkillRating)
VALUES ('ProGamer', 'Asia', 1500);

ROLLBACK;
GO

BEGIN TRANSACTION;

INSERT INTO Player (Username, Region, SkillRating)
VALUES ('ProGamer', 'Asia', -500);

ROLLBACK;
GO

--Test 18 – Invalid team number

BEGIN TRANSACTION;

INSERT INTO MatchParticipant (MatchID, PlayerID, Team)
VALUES (1, 1, 0);

ROLLBACK;
GO

-- Test 19 – Invalid winning team

BEGIN TRANSACTION;

INSERT INTO MatchResult (MatchID, WinningTeam, RecordedAt)
VALUES (1, -1, SYSDATETIME());

ROLLBACK;
GO


-- Test 20 – Invalid queue rating

BEGIN TRANSACTION;

INSERT INTO MatchmakingQueue
    (PlayerID, Region, SkillRating, JoinedAt)
VALUES
    (1, 'Asia', -100, SYSDATETIME());

ROLLBACK;
GO


-- Display All Database Constraints

SELECT
    TABLE_NAME AS TableName,
    CONSTRAINT_NAME AS ConstraintName,
    CONSTRAINT_TYPE AS ConstraintType
FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS
ORDER BY TABLE_NAME, CONSTRAINT_TYPE;

-- Display default constraints

SELECT
    OBJECT_NAME(DC.parent_object_id) AS TableName,
    C.name AS ColumnName,
    DC.definition AS DefaultValue
FROM sys.default_constraints DC
INNER JOIN sys.columns C
    ON DC.parent_object_id = C.object_id
    AND DC.parent_column_id = C.column_id;

-- Verify the index

EXEC sp_helpindex 'MatchmakingQueue';