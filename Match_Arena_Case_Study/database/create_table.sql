-- Table creation

create table Player(
	PlayerId int identity(1,1) primary key,
	UserName nvarchar(50) not null unique,
	Region nvarchar(20) not null,
	SkillRating int not null default 1000,
	Status nvarchar(20) default 'Offline'
);
go

create table MatchmakingQueue(
	QueueEntryId bigint identity(1,1) primary key,
	PlayerId int not null,
	Region nvarchar(20) not null,
	SkillRating int not null,
	JoinedAt Datetime2(6) not null,
	Status nvarchar(20) default 'Waiting',

	constraint fk_MatchmakingQueue_Player foreign key (PlayerId)
	references Player(PlayerId),

	index idx_MatchmakingQueue_Region_Status (Region , Status)
);
go

create table [Match] (
	MatchId int identity(1,1) primary key,
	Region nvarchar(20) not null,
	FormedAt datetime2(6) not null,
	Status nvarchar(20) default 'InProgress'
);
go

create table MatchParticipant(
	ParticipantId int identity(1,1) primary key,
	MatchId	int not null,
	PlayerId int not null,
	Team int not null,

	constraint fk_MatchParticipant_Match foreign key (MatchId)
	references [Match](MatchId),

	constraint fk_MatchParticipant_Player foreign key(PlayerId)
	references Player(PlayerId)
);
go

create table MatchResult(
	ResultId int identity(1,1) primary key,
	MatchId int not null,
	WinningTeam int not null,
	RecordedAt datetime2(6) not null,

	constraint fk_MatchResult_Match foreign key (MatchId)
	references [Match](MatchId)
);
go

create table LeaderboardEntry(
	EntryId int identity(1,1) primary key,
	PlayerId int not null,
	SkillRating int not null,
	UpdatedAt datetime2(6) not null,

	constraint fk_LeaderboardEntry_Player foreign key (PlayerId)
	references Player(PlayerId)
);
go


-- Verification

SELECT * FROM Player;

SELECT * FROM MatchmakingQueue;

SELECT * FROM [Match];

SELECT * FROM MatchParticipant;

SELECT * FROM MatchResult;

SELECT * FROM LeaderboardEntry;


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


