-- Table creation

create table Player(
	PlayerId int identity(1,1) primary key,
	UserName nvarchar(50) not null unique,
	Region nvarchar(20) not null,
	SkillRating int not null default 1000,
	Status nvarchar(20) not null default 'Offline',

	constraint CK_Player_SkillRating
	check (SkillRating >= 0)
);
go

create table MatchmakingQueue(
	QueueEntryId bigint identity(1,1) primary key,
	PlayerId int not null,
	Region nvarchar(20) not null,
	SkillRating int not null,
	JoinedAt Datetime2(6) not null,
	Status nvarchar(20) not null default 'Waiting',

	constraint fk_MatchmakingQueue_Player foreign key (PlayerId)
	references Player(PlayerId),

	constraint CK_MatchmakingQueue_SkillRating
	check (SkillRating >= 0),

	index idx_MatchmakingQueue_Region_Status (Region , Status)
);
go

create table [Match] (
	MatchId int identity(1,1) primary key,
	Region nvarchar(20) not null,
	FormedAt datetime2(6) not null,
	Status nvarchar(20) not null default 'InProgress'
);
go

create table MatchParticipant(
	ParticipantId int identity(1,1) primary key,
	MatchId	int not null,
	PlayerId int not null,
	Team int not null,

	constraint fk_MatchParticipant_Match foreign key (MatchId)
	references [Match](MatchId),

	constraint CK_MatchParticipant_Team
	check (Team > 0),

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
	references [Match](MatchId),

	constraint CK_MatchResult_WinningTeam
	check (WinningTeam > 0)
);
go

create table LeaderboardEntry(
	EntryId int identity(1,1) primary key,
	PlayerId int not null,
	SkillRating int not null,
	UpdatedAt datetime2(6) not null,

	constraint fk_LeaderboardEntry_Player foreign key (PlayerId)
	references Player(PlayerId),

	constraint CK_LeaderboardEntry_SkillRating
	check (SkillRating >= 0)
);
go


-- Verification

SELECT * FROM Player;

SELECT * FROM MatchmakingQueue;

SELECT * FROM [Match];

SELECT * FROM MatchParticipant;

SELECT * FROM MatchResult;

SELECT * FROM LeaderboardEntry;