-- Insert Sample Data

insert into Player(UserName, Region, SkillRating, Status)
values
('ShadowHunter', 'Asia', 1200, 'Online'),
('DarkKnight', 'Asia', 1180, 'Online'),
('FireStorm', 'Asia', 1210, 'Online'),
('ThunderBolt', 'Asia', 1190, 'Online'),

('GhostRider', 'Europe', 1500, 'Online'),
('NightWolf', 'Europe', 1480, 'Online'),
('IceBreaker', 'Europe', 1510, 'Online'),
('StormKing', 'Europe', 1490, 'Online'),

('AlphaWolf', 'North America', 1800, 'Online'),
('BlackHawk', 'North America', 1820, 'Online'),
('RedDragon', 'North America', 1790, 'Online'),
('DeadShot', 'North America', 1810, 'Online'),

('IronFist', 'South America', 1350, 'Online'),
('SilentKiller', 'South America', 1370, 'Online'),
('SpeedDemon', 'South America', 1340, 'Online'),
('WarMachine', 'South America', 1360, 'Online'),

('SilverArrow', 'Australia', 1600, 'Online'),
('BluePhoenix', 'Australia', 1620, 'Online'),
('KingCobra', 'Australia', 1590, 'Online'),
('NightFury', 'Australia', 1610, 'Online');
go

declare @round INT = 1;

while @round <= 10
begin 
	insert into MatchmakingQueue(PlayerId, Region , SkillRating , JoinedAt, Status)

	select 
		PlayerId,
		Region,
		SkillRating,
		Dateadd(second, PlayerId, 
			Dateadd(hour, @round,
				cast('2026-12-20T08:00:00' as datetime2(6)))),
		case
			when @round <= 7 then 'Cancelled'
			when @round <= 9 then 'Matched'
			else 'Waiting'
		end
	from Player;

	set @round = @round + 1;

end;
go

insert into [Match](Region, FormedAt, Status)
values
('Asia', '2026-12-20T16:01:00', 'Completed'),
('Europe', '2026-12-20T16:02:00', 'Completed'),
('North America', '2026-12-20T16:03:00', 'Completed'),
('South America', '2026-12-20T16:04:00', 'Completed'),
('Australia', '2026-12-20T16:05:00', 'Completed'),

('Asia', '2026-12-20T17:01:00', 'Completed'),
('Europe', '2026-12-20T17:02:00', 'Completed'),
('North America', '2026-12-20T17:03:00', 'Completed'),
('South America', '2026-12-20T17:04:00', 'Completed'),
('Australia', '2026-12-20T17:05:00', 'Completed');
go

insert into MatchParticipant(MatchID, PlayerID, Team)
values
-- Match 1 - Asia
(1, 1, 1),
(1, 2, 1),
(1, 3, 2),
(1, 4, 2),

-- Match 2 - Europe
(2, 5, 1),
(2, 6, 1),
(2, 7, 2),
(2, 8, 2),

-- Match 3 - North America
(3, 9, 1),
(3, 10, 1),
(3, 11, 2),
(3, 12, 2),

-- Match 4 - South America
(4, 13, 1),
(4, 14, 1),
(4, 15, 2),
(4, 16, 2),

-- Match 5 - Australia
(5, 17, 1),
(5, 18, 1),
(5, 19, 2),
(5, 20, 2),

-- Match 6 - Asia
(6, 1, 1),
(6, 2, 1),
(6, 3, 2),
(6, 4, 2),

-- Match 7 - Europe
(7, 5, 1),
(7, 6, 1),
(7, 7, 2),
(7, 8, 2),

-- Match 8 - North America
(8, 9, 1),
(8, 10, 1),
(8, 11, 2),
(8, 12, 2),

-- Match 9 - South America
(9, 13, 1),
(9, 14, 1),
(9, 15, 2),
(9, 16, 2),

-- Match 10 - Australia
(10, 17, 1),
(10, 18, 1),
(10, 19, 2),
(10, 20, 2);
go


insert into MatchResult(MatchID, WinningTeam, RecordedAt)
values
(1, 1, '2026-12-20T16:21:00'),
(2, 2, '2026-12-20T16:22:00'),
(3, 1, '2026-12-20T16:23:00'),
(4, 2, '2026-12-20T16:24:00'),
(5, 1, '2026-12-20T16:25:00'),
(6, 2, '2026-12-20T17:21:00'),
(7, 1, '2026-12-20T17:22:00'),
(8, 2, '2026-12-20T17:23:00'),
(9, 1, '2026-12-20T17:24:00'),
(10, 2, '2026-12-20T17:25:00');
go


insert into LeaderboardEntry(PlayerId, SkillRating, UpdatedAt)
select 
	P.PlayerId, 

	P.SkillRating + 
	sum(
		case 
			when MP.Team = MR.WinningTeam Then 20
			else -20
		end
	) over (
		Partition by P.PlayerId
		order by MR.RecordedAt
		rows unbounded preceding
	),

	MR.RecordedAt

from Player P
inner join MatchParticipant MP
	on P.PlayerId = MP.PlayerId
inner join MatchResult MR
	on MP.MatchId = MR.MatchId;
go

