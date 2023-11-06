SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

--EXEC [spq].[GetSMSRolling] 10000000010712
----------------------------------------------------------------------------------------
CREATE PROCEDURE [spq].[GetRollingGiftRatingByPeriod]
(
	@pDateTime DATETIME2(7)
)
AS
--DECLARE
--	@pRollTranID AS BIGINT = 23000000050270, 
-- @pSection AS INT = NULL
BEGIN
    SET NOCOUNT ON;


	DECLARE @tmpPromotionPeroid TABLE(
		PeroidNo INT,
		StartDate DATE,
		EndDate DATE
	)

	INSERT INTO @tmpPromotionPeroid(PeroidNo, StartDate, EndDate)VALUES(1, '2020-10-01', '2020-10-11') --UAT
	INSERT INTO @tmpPromotionPeroid(PeroidNo, StartDate, EndDate)VALUES(2, '2020-10-12', '2020-10-18')
	INSERT INTO @tmpPromotionPeroid(PeroidNo, StartDate, EndDate)VALUES(3, '2020-10-19', '2020-10-25')
	INSERT INTO @tmpPromotionPeroid(PeroidNo, StartDate, EndDate)VALUES(4, '2020-10-26', '2020-11-01')
	--INSERT INTO @tmpPromotionPeroid(StartDate,EndDate)VALUES('2020-06-29', '2020-07-05')
	--INSERT INTO @tmpPromotionPeroid(StartDate,EndDate)VALUES('2020-07-06', '2020-07-12')
	--INSERT INTO @tmpPromotionPeroid(StartDate,EndDate)VALUES('2020-07-13', '2020-07-19')
	--INSERT INTO @tmpPromotionPeroid(StartDate,EndDate)VALUES('2020-07-20', '2020-07-26')
	--INSERT INTO @tmpPromotionPeroid(StartDate,EndDate)VALUES('2020-07-27', '2020-08-03')

	DECLARE @tmpRollingGiftMap TABLE(
		GiftRank INT,
		PlayerRolling NUMERIC(18,4),
		AgentRolling NUMERIC(18,4),
		GiftAmount NUMERIC(18,4)
	)

	INSERT INTO @tmpRollingGiftMap(GiftRank,PlayerRolling,AgentRolling,GiftAmount)VALUES(1,8880000,18880000,5000)
	INSERT INTO @tmpRollingGiftMap(GiftRank,PlayerRolling,AgentRolling,GiftAmount)VALUES(2,16880000,38880000,10000)
	INSERT INTO @tmpRollingGiftMap(GiftRank,PlayerRolling,AgentRolling,GiftAmount)VALUES(3,38880000,68880000,15000)
	INSERT INTO @tmpRollingGiftMap(GiftRank,PlayerRolling,AgentRolling,GiftAmount)VALUES(4,68880000,128880000,20000)
	INSERT INTO @tmpRollingGiftMap(GiftRank,PlayerRolling,AgentRolling,GiftAmount)VALUES(5,108880000,228880000,50000)

	DECLARE @sStartDateWeek1 NVARCHAR(20)= '2020-10-01',
				@sNow DATETIME2(7) = @pDateTime;

	--CREATE TABLE #tmpVirtualAgentRolling  (
	--	wPeroidNo INT,
	--	wAgentCode_Old  NVARCHAR(20),
	--	wAgentCode NVARCHAR(20),
	--	wAgentCodeIn VARCHAR(14),
	--	wAgentCode_Display NVARCHAR(30),
	--	wDate DATE,
	--	wRollingAPlayHKD NUMERIC(22,4),
	--	wAgentGrp   VARCHAR(1)
	--)
 
	--CREATE TABLE #tmpVirtualAgentRollingdtl  (
	--	wAgentCode_Old  NVARCHAR(20),
	--	wAgentCode NVARCHAR(20),
	--	wAgentCodeIn VARCHAR(14),
	--	wAgentCode_Display NVARCHAR(30),
	--	wStartDatetime DATETIME2(7),
	--	wEndDatetime DATETIME2(7),
	--	wRollingAPlayHKD  NUMERIC(22,4),
	--	wAgentGrp   VARCHAR(1)
	--)
 
 --	---尊皇卡+尊盈卡 虛擬戶口 Rolling
 --		INSERT INTO #tmpVirtualAgentRollingdtl
	--		(
	--			wAgentCode_Old,
	--			wAgentCode,
	--			wAgentCodeIn,
	--			wAgentCode_Display,
	--			wStartDatetime,
	--			wEndDatetime,
	--			wRollingAPlayHKD,
	--			wAgentGrp
	--		)
	--		VALUES
	--(  N'AA10002',  N'001組 10002', '',  N'(AA) 001組 10002',  CAST(DATEADD(DAY,0,@sStartDateWeek1 )+' 10:45' AS DATETIME2(7)),	CAST(DATEADD(DAY, 0,@sStartDateWeek1) +' 14:02' AS DATETIME2(7)),	861,'A'),
	--(  N'AA10002',  N'001組 10002', '',  N'(AA) 001組 10002',  CAST(DATEADD(DAY,0,@sStartDateWeek1 )+' 20:41' AS DATETIME2(7)),	CAST(DATEADD(DAY, 1,@sStartDateWeek1) +' 2:01' AS DATETIME2(7)),	659,'A'),
	--(  N'AA10002',  N'001組 10002', '',  N'(AA) 001組 10002',  CAST(DATEADD(DAY,1,@sStartDateWeek1 )+' 8:04' AS DATETIME2(7)),	CAST(DATEADD(DAY, 2,@sStartDateWeek1) +' 0:14' AS DATETIME2(7)),	2466,'A'),
	--(  N'AA10002',  N'001組 10002', '',  N'(AA) 001組 10002',  CAST(DATEADD(DAY,2,@sStartDateWeek1 )+' 12:27' AS DATETIME2(7)),	CAST(DATEADD(DAY, 2,@sStartDateWeek1) +' 15:56' AS DATETIME2(7)),	2262,'A'),
	--(  N'AA10002',  N'001組 10002', '',  N'(AA) 001組 10002',  CAST(DATEADD(DAY,2,@sStartDateWeek1 )+' 23:40' AS DATETIME2(7)),	CAST(DATEADD(DAY, 3,@sStartDateWeek1) +' 4:28' AS DATETIME2(7)),	678,'A'),
	--(  N'AA10002',  N'001組 10002', '',  N'(AA) 001組 10002',  CAST(DATEADD(DAY,3,@sStartDateWeek1 )+' 10:50' AS DATETIME2(7)),	CAST(DATEADD(DAY, 3,@sStartDateWeek1) +' 19:11' AS DATETIME2(7)),	374,'A'),
	--(  N'AA10002',  N'001組 10002', '',  N'(AA) 001組 10002',  CAST(DATEADD(DAY,4,@sStartDateWeek1 )+' 0:37' AS DATETIME2(7)),	CAST(DATEADD(DAY, 4,@sStartDateWeek1) +' 2:38' AS DATETIME2(7)),	3412,'A'),
	--(  N'AA10002',  N'001組 10002', '',  N'(AA) 001組 10002',  CAST(DATEADD(DAY,4,@sStartDateWeek1 )+' 12:47' AS DATETIME2(7)),	CAST(DATEADD(DAY, 4,@sStartDateWeek1) +' 19:52' AS DATETIME2(7)),	2269,'A'),
	--(  N'AA10002',  N'001組 10002', '',  N'(AA) 001組 10002',  CAST(DATEADD(DAY,4,@sStartDateWeek1 )+' 20:01' AS DATETIME2(7)),	CAST(DATEADD(DAY, 5,@sStartDateWeek1) +' 2:36' AS DATETIME2(7)),	2193,'A'),
	--(  N'AA10002',  N'001組 10002', '',  N'(AA) 001組 10002',  CAST(DATEADD(DAY,5,@sStartDateWeek1 )+' 10:40' AS DATETIME2(7)),	CAST(DATEADD(DAY, 5,@sStartDateWeek1) +' 15:32' AS DATETIME2(7)),	1128,'A'),
	--(  N'AA10002',  N'001組 10002', '',  N'(AA) 001組 10002',  CAST(DATEADD(DAY,5,@sStartDateWeek1 )+' 19:28' AS DATETIME2(7)),	CAST(DATEADD(DAY, 5,@sStartDateWeek1) +' 21:34' AS DATETIME2(7)),	2262,'A'),
	--(  N'AA10002',  N'001組 10002', '',  N'(AA) 001組 10002',  CAST(DATEADD(DAY,6,@sStartDateWeek1 )+' 1:59' AS DATETIME2(7)),	CAST(DATEADD(DAY, 6,@sStartDateWeek1) +' 6:01' AS DATETIME2(7)),	1767,'A'),
	--(  N'AA10002',  N'001組 10002', '',  N'(AA) 001組 10002',  CAST(DATEADD(DAY,6,@sStartDateWeek1 )+' 8:55' AS DATETIME2(7)),	CAST(DATEADD(DAY, 6,@sStartDateWeek1) +' 15:03' AS DATETIME2(7)),	2302,'A'),
	--(  N'AA10002',  N'001組 10002', '',  N'(AA) 001組 10002',  CAST(DATEADD(DAY,6,@sStartDateWeek1 )+' 17:36' AS DATETIME2(7)),	CAST(DATEADD(DAY, 6,@sStartDateWeek1) +' 21:41' AS DATETIME2(7)),	1167,'A'),
	--(  N'AA10002',  N'001組 10002', '',  N'(AA) 001組 10002',  CAST(DATEADD(DAY,7,@sStartDateWeek1 )+' 1:42' AS DATETIME2(7)),	CAST(DATEADD(DAY, 7,@sStartDateWeek1) +' 6:34' AS DATETIME2(7)),	1018,'A'),
	--(  N'AA10002',  N'001組 10002', '',  N'(AA) 001組 10002',  CAST(DATEADD(DAY,8,@sStartDateWeek1 )+' 9:53' AS DATETIME2(7)),	CAST(DATEADD(DAY, 8,@sStartDateWeek1) +' 18:01' AS DATETIME2(7)),	1356,'A'),
	--(  N'AA10002',  N'001組 10002', '',  N'(AA) 001組 10002',  CAST(DATEADD(DAY,9,@sStartDateWeek1 )+' 1:10' AS DATETIME2(7)),	CAST(DATEADD(DAY, 9,@sStartDateWeek1) +' 2:53' AS DATETIME2(7)),	672,'A'),
	--(  N'AA10002',  N'001組 10002', '',  N'(AA) 001組 10002',  CAST(DATEADD(DAY,9,@sStartDateWeek1 )+' 8:08' AS DATETIME2(7)),	CAST(DATEADD(DAY, 9,@sStartDateWeek1) +' 14:08' AS DATETIME2(7)),	1155,'A'),
	--(  N'AA10002',  N'001組 10002', '',  N'(AA) 001組 10002',  CAST(DATEADD(DAY,9,@sStartDateWeek1 )+' 23:09' AS DATETIME2(7)),	CAST(DATEADD(DAY, 10,@sStartDateWeek1) +' 4:00' AS DATETIME2(7)),	1368,'A'),
	--(  N'AA10002',  N'001組 10002', '',  N'(AA) 001組 10002',  CAST(DATEADD(DAY,10,@sStartDateWeek1 )+' 12:46' AS DATETIME2(7)),	CAST(DATEADD(DAY, 11,@sStartDateWeek1) +' 2:38' AS DATETIME2(7)),	1128,'A'),

	--(  N'XX16041',  N'345組 16041', '',  N'(XX) 345組 16041',  CAST(DATEADD(DAY,0,@sStartDateWeek1 )+' 16:39' AS DATETIME2(7)),	CAST(DATEADD(DAY, 0,@sStartDateWeek1) +' 23:50' AS DATETIME2(7)),	3991,'A'),
	--(  N'XX16041',  N'345組 16041', '',  N'(XX) 345組 16041',  CAST(DATEADD(DAY,1,@sStartDateWeek1 )+' 8:13' AS DATETIME2(7)),	CAST(DATEADD(DAY, 1,@sStartDateWeek1) +' 14:30' AS DATETIME2(7)),	1986,'A'),
	--(  N'XX16041',  N'345組 16041', '',  N'(XX) 345組 16041',  CAST(DATEADD(DAY,1,@sStartDateWeek1 )+' 17:41' AS DATETIME2(7)),	CAST(DATEADD(DAY, 1,@sStartDateWeek1) +' 23:12' AS DATETIME2(7)),	1931,'A'),
	--(  N'XX16041',  N'345組 16041', '',  N'(XX) 345組 16041',  CAST(DATEADD(DAY,2,@sStartDateWeek1 )+' 0:15' AS DATETIME2(7)),	CAST(DATEADD(DAY, 2,@sStartDateWeek1) +' 4:00' AS DATETIME2(7)),	1007,'A'),
	--(  N'XX16041',  N'345組 16041', '',  N'(XX) 345組 16041',  CAST(DATEADD(DAY,3,@sStartDateWeek1 )+' 19:41' AS DATETIME2(7)),	CAST(DATEADD(DAY, 4,@sStartDateWeek1) +' 3:04' AS DATETIME2(7)),	209,'A'),
	--(  N'XX16041',  N'345組 16041', '',  N'(XX) 345組 16041',  CAST(DATEADD(DAY,4,@sStartDateWeek1 )+' 8:26' AS DATETIME2(7)),	CAST(DATEADD(DAY, 4,@sStartDateWeek1) +' 11:27' AS DATETIME2(7)),	842,'A'),
	--(  N'XX16041',  N'345組 16041', '',  N'(XX) 345組 16041',  CAST(DATEADD(DAY,4,@sStartDateWeek1 )+' 15:26' AS DATETIME2(7)),	CAST(DATEADD(DAY, 4,@sStartDateWeek1) +' 17:53' AS DATETIME2(7)),	1249,'A'),
	--(  N'XX16041',  N'345組 16041', '',  N'(XX) 345組 16041',  CAST(DATEADD(DAY,4,@sStartDateWeek1 )+' 22:45' AS DATETIME2(7)),	CAST(DATEADD(DAY, 5,@sStartDateWeek1) +' 0:33' AS DATETIME2(7)),	816,'A'),
	--(  N'XX16041',  N'345組 16041', '',  N'(XX) 345組 16041',  CAST(DATEADD(DAY,5,@sStartDateWeek1 )+' 2:29' AS DATETIME2(7)),	CAST(DATEADD(DAY, 5,@sStartDateWeek1) +' 7:19' AS DATETIME2(7)),	1372,'A'),
	--(  N'XX16041',  N'345組 16041', '',  N'(XX) 345組 16041',  CAST(DATEADD(DAY,5,@sStartDateWeek1 )+' 11:35' AS DATETIME2(7)),	CAST(DATEADD(DAY, 5,@sStartDateWeek1) +' 12:42' AS DATETIME2(7)),	553,'A'),
	--(  N'XX16041',  N'345組 16041', '',  N'(XX) 345組 16041',  CAST(DATEADD(DAY,5,@sStartDateWeek1 )+' 17:10' AS DATETIME2(7)),	CAST(DATEADD(DAY, 5,@sStartDateWeek1) +' 21:11' AS DATETIME2(7)),	1196,'A'),
	--(  N'XX16041',  N'345組 16041', '',  N'(XX) 345組 16041',  CAST(DATEADD(DAY,6,@sStartDateWeek1 )+' 0:15' AS DATETIME2(7)),	CAST(DATEADD(DAY, 6,@sStartDateWeek1) +' 6:13' AS DATETIME2(7)),	999,'A'),
	--(  N'XX16041',  N'345組 16041', '',  N'(XX) 345組 16041',  CAST(DATEADD(DAY,6,@sStartDateWeek1 )+' 11:46' AS DATETIME2(7)),	CAST(DATEADD(DAY, 6,@sStartDateWeek1) +' 12:12' AS DATETIME2(7)),	614,'A'),
	--(  N'XX16041',  N'345組 16041', '',  N'(XX) 345組 16041',  CAST(DATEADD(DAY,6,@sStartDateWeek1 )+' 16:47' AS DATETIME2(7)),	CAST(DATEADD(DAY, 6,@sStartDateWeek1) +' 20:02' AS DATETIME2(7)),	936,'A'),
	--(  N'XX16041',  N'345組 16041', '',  N'(XX) 345組 16041',  CAST(DATEADD(DAY,7,@sStartDateWeek1 )+' 2:19' AS DATETIME2(7)),	CAST(DATEADD(DAY, 7,@sStartDateWeek1) +' 4:23' AS DATETIME2(7)),	913,'A'),
	--(  N'XX16041',  N'345組 16041', '',  N'(XX) 345組 16041',  CAST(DATEADD(DAY,7,@sStartDateWeek1 )+' 9:56' AS DATETIME2(7)),	CAST(DATEADD(DAY, 7,@sStartDateWeek1) +' 12:40' AS DATETIME2(7)),	14772,'A'),
	--(  N'XX16041',  N'345組 16041', '',  N'(XX) 345組 16041',  CAST(DATEADD(DAY,7,@sStartDateWeek1 )+' 19:21' AS DATETIME2(7)),	CAST(DATEADD(DAY, 7,@sStartDateWeek1) +' 22:34' AS DATETIME2(7)),	1120,'A'),
	--(  N'XX16041',  N'345組 16041', '',  N'(XX) 345組 16041',  CAST(DATEADD(DAY,8,@sStartDateWeek1 )+' 2:14' AS DATETIME2(7)),	CAST(DATEADD(DAY, 8,@sStartDateWeek1) +' 4:58' AS DATETIME2(7)),	1047,'A'),
	--(  N'XX16041',  N'345組 16041', '',  N'(XX) 345組 16041',  CAST(DATEADD(DAY,8,@sStartDateWeek1 )+' 11:40' AS DATETIME2(7)),	CAST(DATEADD(DAY, 8,@sStartDateWeek1) +' 19:20' AS DATETIME2(7)),	616,'A'),
	--(  N'XX16041',  N'345組 16041', '',  N'(XX) 345組 16041',  CAST(DATEADD(DAY,9,@sStartDateWeek1 )+' 0:10' AS DATETIME2(7)),	CAST(DATEADD(DAY, 9,@sStartDateWeek1) +' 7:49' AS DATETIME2(7)),	1015,'A'),
	--(  N'XX16041',  N'345組 16041', '',  N'(XX) 345組 16041',  CAST(DATEADD(DAY,9,@sStartDateWeek1 )+' 13:36' AS DATETIME2(7)),	CAST(DATEADD(DAY, 10,@sStartDateWeek1) +' 4:22' AS DATETIME2(7)),	577,'A'),
	--(  N'XX16041',  N'345組 16041', '',  N'(XX) 345組 16041',  CAST(DATEADD(DAY,10,@sStartDateWeek1 )+' 8:05' AS DATETIME2(7)),	CAST(DATEADD(DAY, 11,@sStartDateWeek1) +' 7:15' AS DATETIME2(7)),	0,'A'),

	--(  N'ZZ21523',  N'678組 21523', '',  N'(ZZ) 678組 21523', CAST(DATEADD(DAY,1,@sStartDateWeek1 )+' 9:35' AS DATETIME2(7)),	CAST(DATEADD(DAY, 1,@sStartDateWeek1) +' 13:25' AS DATETIME2(7)),	536,'A'),
	--(  N'ZZ21523',  N'678組 21523', '',  N'(ZZ) 678組 21523', CAST(DATEADD(DAY,1,@sStartDateWeek1 )+' 18:29' AS DATETIME2(7)),	CAST(DATEADD(DAY, 1,@sStartDateWeek1) +' 20:27' AS DATETIME2(7)),	1377,'A'),
	--(  N'ZZ21523',  N'678組 21523', '',  N'(ZZ) 678組 21523', CAST(DATEADD(DAY,2,@sStartDateWeek1 )+' 2:00' AS DATETIME2(7)),	CAST(DATEADD(DAY, 2,@sStartDateWeek1) +' 4:25' AS DATETIME2(7)),	1868,'A'),
	--(  N'ZZ21523',  N'678組 21523', '',  N'(ZZ) 678組 21523', CAST(DATEADD(DAY,1,@sStartDateWeek1 )+' 11:19' AS DATETIME2(7)),	CAST(DATEADD(DAY, 1,@sStartDateWeek1) +' 12:57' AS DATETIME2(7)),	1149,'A'),
	--(  N'ZZ21523',  N'678組 21523', '',  N'(ZZ) 678組 21523', CAST(DATEADD(DAY,1,@sStartDateWeek1 )+' 17:49' AS DATETIME2(7)),	CAST(DATEADD(DAY, 1,@sStartDateWeek1) +' 23:58' AS DATETIME2(7)),	1377,'A'),
	--(  N'ZZ21523',  N'678組 21523', '',  N'(ZZ) 678組 21523', CAST(DATEADD(DAY,2,@sStartDateWeek1 )+' 0:16' AS DATETIME2(7)),	CAST(DATEADD(DAY, 2,@sStartDateWeek1) +' 4:13' AS DATETIME2(7)),	1555,'A'),
	--(  N'ZZ21523',  N'678組 21523', '',  N'(ZZ) 678組 21523', CAST(DATEADD(DAY,1,@sStartDateWeek1 )+' 10:54' AS DATETIME2(7)),	CAST(DATEADD(DAY, 1,@sStartDateWeek1) +' 12:05' AS DATETIME2(7)),	1325,'A'),
	--(  N'ZZ21523',  N'678組 21523', '',  N'(ZZ) 678組 21523', CAST(DATEADD(DAY,1,@sStartDateWeek1 )+' 15:27' AS DATETIME2(7)),	CAST(DATEADD(DAY, 1,@sStartDateWeek1) +' 18:29' AS DATETIME2(7)),	1145,'A'),
	--(  N'ZZ21523',  N'678組 21523', '',  N'(ZZ) 678組 21523', CAST(DATEADD(DAY,1,@sStartDateWeek1 )+' 22:56' AS DATETIME2(7)),	CAST(DATEADD(DAY, 1,@sStartDateWeek1) +' 23:58' AS DATETIME2(7)),	317,'A'),
	--(  N'ZZ21523',  N'678組 21523', '',  N'(ZZ) 678組 21523', CAST(DATEADD(DAY,2,@sStartDateWeek1 )+' 2:35' AS DATETIME2(7)),	CAST(DATEADD(DAY, 2,@sStartDateWeek1) +' 6:03' AS DATETIME2(7)),	2024,'A'),
	--(  N'ZZ21523',  N'678組 21523', '',  N'(ZZ) 678組 21523', CAST(DATEADD(DAY,1,@sStartDateWeek1 )+' 10:03' AS DATETIME2(7)),	CAST(DATEADD(DAY, 1,@sStartDateWeek1) +' 19:01' AS DATETIME2(7)),	724,'A'),
	--(  N'ZZ21523',  N'678組 21523', '',  N'(ZZ) 678組 21523', CAST(DATEADD(DAY,2,@sStartDateWeek1 )+' 1:09' AS DATETIME2(7)),	CAST(DATEADD(DAY, 2,@sStartDateWeek1) +' 5:24' AS DATETIME2(7)),	1196,'A'),
	--(  N'ZZ21523',  N'678組 21523', '',  N'(ZZ) 678組 21523', CAST(DATEADD(DAY,1,@sStartDateWeek1 )+' 14:54' AS DATETIME2(7)),	CAST(DATEADD(DAY, 2,@sStartDateWeek1) +' 6:12' AS DATETIME2(7)),	1835,'A'),
	--(  N'ZZ21523',  N'678組 21523', '',  N'(ZZ) 678組 21523', CAST(DATEADD(DAY,1,@sStartDateWeek1 )+' 10:38' AS DATETIME2(7)),	CAST(DATEADD(DAY, 1,@sStartDateWeek1) +' 15:40' AS DATETIME2(7)),	608,'A'),
	--(  N'ZZ21523',  N'678組 21523', '',  N'(ZZ) 678組 21523', CAST(DATEADD(DAY,1,@sStartDateWeek1 )+' 23:15' AS DATETIME2(7)),	CAST(DATEADD(DAY, 2,@sStartDateWeek1) +' 2:21' AS DATETIME2(7)),	1356,'A'),
	--(  N'ZZ21523',  N'678組 21523', '',  N'(ZZ) 678組 21523', CAST(DATEADD(DAY,1,@sStartDateWeek1 )+' 10:42' AS DATETIME2(7)),	CAST(DATEADD(DAY, 1,@sStartDateWeek1) +' 13:48' AS DATETIME2(7)),	574,'A'),
	--(  N'ZZ21523',  N'678組 21523', '',  N'(ZZ) 678組 21523', CAST(DATEADD(DAY,1,@sStartDateWeek1 )+' 19:00' AS DATETIME2(7)),	CAST(DATEADD(DAY, 1,@sStartDateWeek1) +' 21:44' AS DATETIME2(7)),	754,'A'),
	--(  N'ZZ21523',  N'678組 21523', '',  N'(ZZ) 678組 21523', CAST(DATEADD(DAY,1,@sStartDateWeek1 )+' 8:51' AS DATETIME2(7)),	CAST(DATEADD(DAY, 1,@sStartDateWeek1) +' 13:51' AS DATETIME2(7)),	185,'A'),
	--(  N'ZZ21523',  N'678組 21523', '',  N'(ZZ) 678組 21523', CAST(DATEADD(DAY,1,@sStartDateWeek1 )+' 12:01' AS DATETIME2(7)),	CAST(DATEADD(DAY, 1,@sStartDateWeek1) +' 19:36' AS DATETIME2(7)),	684,'A'),
	--(  N'ZZ21523',  N'678組 21523', '',  N'(ZZ) 678組 21523', CAST(DATEADD(DAY,1,@sStartDateWeek1 )+' 22:29' AS DATETIME2(7)),	CAST(DATEADD(DAY, 2,@sStartDateWeek1) +' 4:55' AS DATETIME2(7)),	693,'A')




	-----尊悅卡 虛擬戶口 Rolling
	--INSERT INTO #tmpVirtualAgentRollingdtl
	--(
	--    wAgentCode_Old,
	--    wAgentCode,
	--    wAgentCodeIn,
	--    wAgentCode_Display,
	--    wStartDatetime,
	--    wEndDatetime,
	--    wRollingAPlayHKD,
	--    wAgentGrp
	--)
	--VALUES
	--(  N'XX10514',  N'345組 10514', '',  N'(XX) 345組 10514', CAST(DATEADD(DAY, 0,@sStartDateWeek1 ) +' 8:05' AS DATETIME2(7)),	CAST(DATEADD(DAY, 0,@sStartDateWeek1 ) +' 17:04' AS DATETIME2(7)), 402,'B'),
	--(  N'XX10514',  N'345組 10514', '',  N'(XX) 345組 10514', CAST(DATEADD(DAY, 0,@sStartDateWeek1 ) +' 23:00' AS DATETIME2(7)),	CAST(DATEADD(DAY, 1,@sStartDateWeek1 ) +' 4:46' AS DATETIME2(7)), 308,'B'),
	--(  N'XX10514',  N'345組 10514', '',  N'(XX) 345組 10514', CAST(DATEADD(DAY, 1,@sStartDateWeek1 ) +' 12:21' AS DATETIME2(7)),	CAST(DATEADD(DAY, 2,@sStartDateWeek1 ) +' 2:32' AS DATETIME2(7)), 1153,'B'),
	--(  N'XX10514',  N'345組 10514', '',  N'(XX) 345組 10514', CAST(DATEADD(DAY, 2,@sStartDateWeek1 ) +' 9:52' AS DATETIME2(7)),	CAST(DATEADD(DAY, 2,@sStartDateWeek1 ) +' 15:46' AS DATETIME2(7)), 1058,'B'),
	--(  N'XX10514',  N'345組 10514', '',  N'(XX) 345組 10514', CAST(DATEADD(DAY, 3,@sStartDateWeek1 ) +' 0:38' AS DATETIME2(7)),	CAST(DATEADD(DAY, 3,@sStartDateWeek1 ) +' 4:44' AS DATETIME2(7)), 317,'B'),
	--(  N'XX10514',  N'345組 10514', '',  N'(XX) 345組 10514', CAST(DATEADD(DAY, 3,@sStartDateWeek1 ) +' 8:11' AS DATETIME2(7)),	CAST(DATEADD(DAY, 3,@sStartDateWeek1 ) +' 16:56' AS DATETIME2(7)), 175,'B'),
	--(  N'XX10514',  N'345組 10514', '',  N'(XX) 345組 10514', CAST(DATEADD(DAY, 4,@sStartDateWeek1 ) +' 0:30' AS DATETIME2(7)),	CAST(DATEADD(DAY, 4,@sStartDateWeek1 ) +' 2:17' AS DATETIME2(7)), 1596,'B'),
	--(  N'XX10514',  N'345組 10514', '',  N'(XX) 345組 10514', CAST(DATEADD(DAY, 4,@sStartDateWeek1 ) +' 10:19' AS DATETIME2(7)),	CAST(DATEADD(DAY, 4,@sStartDateWeek1 ) +' 17:24' AS DATETIME2(7)), 1061,'B'),
	--(  N'XX10514',  N'345組 10514', '',  N'(XX) 345組 10514', CAST(DATEADD(DAY, 4,@sStartDateWeek1 ) +' 23:41' AS DATETIME2(7)),	CAST(DATEADD(DAY, 5,@sStartDateWeek1 ) +' 2:42' AS DATETIME2(7)), 1025,'B'),
	--(  N'XX10514',  N'345組 10514', '',  N'(XX) 345組 10514', CAST(DATEADD(DAY, 5,@sStartDateWeek1 ) +' 8:32' AS DATETIME2(7)),	CAST(DATEADD(DAY, 5,@sStartDateWeek1 ) +' 14:24' AS DATETIME2(7)), 527,'B'),
	--(  N'XX10514',  N'345組 10514', '',  N'(XX) 345組 10514', CAST(DATEADD(DAY, 5,@sStartDateWeek1 ) +' 18:22' AS DATETIME2(7)),	CAST(DATEADD(DAY, 5,@sStartDateWeek1 ) +' 20:03' AS DATETIME2(7)), 1058,'B'),
	--(  N'XX10514',  N'345組 10514', '',  N'(XX) 345組 10514', CAST(DATEADD(DAY, 6,@sStartDateWeek1 ) +' 3:57' AS DATETIME2(7)),	CAST(DATEADD(DAY, 6,@sStartDateWeek1 ) +' 7:03' AS DATETIME2(7)), 826,'B'),
	--(  N'XX10514',  N'345組 10514', '',  N'(XX) 345組 10514', CAST(DATEADD(DAY, 6,@sStartDateWeek1 ) +' 11:32' AS DATETIME2(7)),	CAST(DATEADD(DAY, 6,@sStartDateWeek1 ) +' 14:44' AS DATETIME2(7)), 1076,'B'),
	--(  N'XX10514',  N'345組 10514', '',  N'(XX) 345組 10514', CAST(DATEADD(DAY, 6,@sStartDateWeek1 ) +' 17:48' AS DATETIME2(7)),	CAST(DATEADD(DAY, 6,@sStartDateWeek1 ) +' 22:18' AS DATETIME2(7)), 546,'B'),
	--(  N'XX10514',  N'345組 10514', '',  N'(XX) 345組 10514', CAST(DATEADD(DAY, 7,@sStartDateWeek1 ) +' 2:57' AS DATETIME2(7)),	CAST(DATEADD(DAY, 7,@sStartDateWeek1 ) +' 5:22' AS DATETIME2(7)), 476,'B'),
	--(  N'XX10514',  N'345組 10514', '',  N'(XX) 345組 10514', CAST(DATEADD(DAY, 8,@sStartDateWeek1 ) +' 11:44' AS DATETIME2(7)),	CAST(DATEADD(DAY, 8,@sStartDateWeek1 ) +' 19:16' AS DATETIME2(7)), 634,'B'),
	--(  N'XX10514',  N'345組 10514', '',  N'(XX) 345組 10514', CAST(DATEADD(DAY, 8,@sStartDateWeek1 ) +' 20:39' AS DATETIME2(7)),	CAST(DATEADD(DAY, 9,@sStartDateWeek1 ) +' 4:11' AS DATETIME2(7)), 314,'B'),
	--(  N'XX10514',  N'345組 10514', '',  N'(XX) 345組 10514', CAST(DATEADD(DAY, 9,@sStartDateWeek1 ) +' 12:46' AS DATETIME2(7)),	CAST(DATEADD(DAY, 9,@sStartDateWeek1 ) +' 16:16' AS DATETIME2(7)), 540,'B'),
	--(  N'XX10514',  N'345組 10514', '',  N'(XX) 345組 10514', CAST(DATEADD(DAY, 9,@sStartDateWeek1 ) +' 21:24' AS DATETIME2(7)),	CAST(DATEADD(DAY, 10,@sStartDateWeek1 ) +' 6:28' AS DATETIME2(7)), 640,'B'),
	--(  N'XX10514',  N'345組 10514', '',  N'(XX) 345組 10514', CAST(DATEADD(DAY, 10,@sStartDateWeek1 ) +' 13:18' AS DATETIME2(7)),CAST(DATEADD(DAY, 11,@sStartDateWeek1 ) +' 1:08' AS DATETIME2(7)), 527,'B'),

	--(  N'AA18899',  N'001組 18899', '',  N'(AA) 001組 18899', CAST(DATEADD(DAY, 0,@sStartDateWeek1 )+' 12:32' AS DATETIME2(7)),	CAST(DATEADD(DAY, 1,@sStartDateWeek1) +' 5:58' AS DATETIME2(7)), 1765,'B'),
	--(  N'AA18899',  N'001組 18899', '',  N'(AA) 001組 18899', CAST(DATEADD(DAY, 1,@sStartDateWeek1 )+' 11:57' AS DATETIME2(7)),	CAST(DATEADD(DAY, 1,@sStartDateWeek1) +' 14:44' AS DATETIME2(7)), 878,'B'),
	--(  N'AA18899',  N'001組 18899', '',  N'(AA) 001組 18899', CAST(DATEADD(DAY, 1,@sStartDateWeek1 )+' 16:14' AS DATETIME2(7)),	CAST(DATEADD(DAY, 1,@sStartDateWeek1) +' 20:54' AS DATETIME2(7)), 854,'B'),
	--(  N'AA18899',  N'001組 18899', '',  N'(AA) 001組 18899', CAST(DATEADD(DAY, 2,@sStartDateWeek1 )+' 1:08' AS DATETIME2(7)),	CAST(DATEADD(DAY, 2,@sStartDateWeek1) +' 6:36' AS DATETIME2(7)), 445,'B'),
	--(  N'AA18899',  N'001組 18899', '',  N'(AA) 001組 18899', CAST(DATEADD(DAY, 3,@sStartDateWeek1 )+' 19:58' AS DATETIME2(7)),	CAST(DATEADD(DAY, 3,@sStartDateWeek1) +' 20:57' AS DATETIME2(7)), 92,'B'),
	--(  N'AA18899',  N'001組 18899', '',  N'(AA) 001組 18899', CAST(DATEADD(DAY, 4,@sStartDateWeek1 )+' 8:10' AS DATETIME2(7)),	CAST(DATEADD(DAY, 4,@sStartDateWeek1) +' 12:15' AS DATETIME2(7)), 372,'B'),
	--(  N'AA18899',  N'001組 18899', '',  N'(AA) 001組 18899', CAST(DATEADD(DAY, 4,@sStartDateWeek1 )+' 16:13' AS DATETIME2(7)),	CAST(DATEADD(DAY, 4,@sStartDateWeek1) +' 19:32' AS DATETIME2(7)), 552,'B'),
	--(  N'AA18899',  N'001組 18899', '',  N'(AA) 001組 18899', CAST(DATEADD(DAY, 4,@sStartDateWeek1 )+' 22:36' AS DATETIME2(7)),	CAST(DATEADD(DAY, 4,@sStartDateWeek1) +' 23:42' AS DATETIME2(7)), 360,'B'),
	--(  N'AA18899',  N'001組 18899', '',  N'(AA) 001組 18899', CAST(DATEADD(DAY, 5,@sStartDateWeek1 )+' 4:53' AS DATETIME2(7)),	CAST(DATEADD(DAY, 5,@sStartDateWeek1) +' 6:04' AS DATETIME2(7)), 607,'B'),
	--(  N'AA18899',  N'001組 18899', '',  N'(AA) 001組 18899', CAST(DATEADD(DAY, 5,@sStartDateWeek1 )+' 8:44' AS DATETIME2(7)),	CAST(DATEADD(DAY, 5,@sStartDateWeek1) +' 13:46' AS DATETIME2(7)), 244,'B'),
	--(  N'AA18899',  N'001組 18899', '',  N'(AA) 001組 18899', CAST(DATEADD(DAY, 5,@sStartDateWeek1 )+' 19:45' AS DATETIME2(7)),	CAST(DATEADD(DAY, 5,@sStartDateWeek1) +' 23:51' AS DATETIME2(7)), 529,'B'),
	--(  N'AA18899',  N'001組 18899', '',  N'(AA) 001組 18899', CAST(DATEADD(DAY, 6,@sStartDateWeek1 )+' 0:37' AS DATETIME2(7)),	CAST(DATEADD(DAY, 6,@sStartDateWeek1) +' 4:15' AS DATETIME2(7)), 442,'B'),
	--(  N'AA18899',  N'001組 18899', '',  N'(AA) 001組 18899', CAST(DATEADD(DAY, 6,@sStartDateWeek1 )+' 11:32' AS DATETIME2(7)),	CAST(DATEADD(DAY, 6,@sStartDateWeek1) +' 13:01' AS DATETIME2(7)), 271,'B'),
	--(  N'AA18899',  N'001組 18899', '',  N'(AA) 001組 18899', CAST(DATEADD(DAY, 6,@sStartDateWeek1 )+' 16:51' AS DATETIME2(7)),	CAST(DATEADD(DAY, 6,@sStartDateWeek1) +' 22:38' AS DATETIME2(7)), 414,'B'),
	--(  N'AA18899',  N'001組 18899', '',  N'(AA) 001組 18899', CAST(DATEADD(DAY, 7,@sStartDateWeek1 )+' 2:28' AS DATETIME2(7)),	CAST(DATEADD(DAY, 7,@sStartDateWeek1) +' 6:26' AS DATETIME2(7)), 403,'B'),
	--(  N'AA18899',  N'001組 18899', '',  N'(AA) 001組 18899', CAST(DATEADD(DAY, 7,@sStartDateWeek1 )+' 9:17' AS DATETIME2(7)),	CAST(DATEADD(DAY, 7,@sStartDateWeek1) +' 14:05' AS DATETIME2(7)), 651,'B'),
	--(  N'AA18899',  N'001組 18899', '',  N'(AA) 001組 18899', CAST(DATEADD(DAY, 7,@sStartDateWeek1 )+' 16:14' AS DATETIME2(7)),	CAST(DATEADD(DAY, 7,@sStartDateWeek1) +' 21:27' AS DATETIME2(7)), 495,'B'),
	--(  N'AA18899',  N'001組 18899', '',  N'(AA) 001組 18899', CAST(DATEADD(DAY, 8,@sStartDateWeek1 )+' 2:00' AS DATETIME2(7)),	CAST(DATEADD(DAY, 8,@sStartDateWeek1) +' 5:22' AS DATETIME2(7)), 463,'B'),
	--(  N'AA18899',  N'001組 18899', '',  N'(AA) 001組 18899', CAST(DATEADD(DAY, 8,@sStartDateWeek1 )+' 9:57' AS DATETIME2(7)),	CAST(DATEADD(DAY, 8,@sStartDateWeek1) +' 14:47' AS DATETIME2(7)), 272,'B'),
	--(  N'AA18899',  N'001組 18899', '',  N'(AA) 001組 18899', CAST(DATEADD(DAY, 8,@sStartDateWeek1 )+' 22:55' AS DATETIME2(7)),	CAST(DATEADD(DAY, 9,@sStartDateWeek1) +' 6:37' AS DATETIME2(7)), 449,'B'),
	--(  N'AA18899',  N'001組 18899', '',  N'(AA) 001組 18899', CAST(DATEADD(DAY, 9,@sStartDateWeek1 )+' 13:19' AS DATETIME2(7)),	CAST(DATEADD(DAY, 10,@sStartDateWeek1) +' 6:39' AS DATETIME2(7)), 255,'B'),
	--(  N'AA18899',  N'001組 18899', '',  N'(AA) 001組 18899', CAST(DATEADD(DAY, 10,@sStartDateWeek1 )+' 10:00' AS DATETIME2(7)),	CAST(DATEADD(DAY, 11,@sStartDateWeek1) +' 2:21' AS DATETIME2(7)), 0,'B'),

	--(  N'JJ90115',  N'456組 90115', '',  N'(JJ) 456組 90115', CAST(DATEADD(DAY, 1,@sStartDateWeek1 )+' 8:50' AS DATETIME2(7)),CAST(DATEADD(DAY, 1,@sStartDateWeek1) +' 14:55' AS DATETIME2(7)), 250,'B'),
	--(  N'JJ90115',  N'456組 90115', '',  N'(JJ) 456組 90115', CAST(DATEADD(DAY, 1,@sStartDateWeek1 )+' 18:12' AS DATETIME2(7)),CAST(DATEADD(DAY, 1,@sStartDateWeek1) +' 21:30' AS DATETIME2(7)), 642,'B'),
	--(  N'JJ90115',  N'456組 90115', '',  N'(JJ) 456組 90115', CAST(DATEADD(DAY, 2,@sStartDateWeek1 )+' 2:01' AS DATETIME2(7)),CAST(DATEADD(DAY, 2,@sStartDateWeek1) +' 6:10' AS DATETIME2(7)), 871,'B'),
	--(  N'JJ90115',  N'456組 90115', '',  N'(JJ) 456組 90115', CAST(DATEADD(DAY, 1,@sStartDateWeek1 )+' 10:39' AS DATETIME2(7)),CAST(DATEADD(DAY, 1,@sStartDateWeek1) +' 13:57' AS DATETIME2(7)), 536,'B'),
	--(  N'JJ90115',  N'456組 90115', '',  N'(JJ) 456組 90115', CAST(DATEADD(DAY, 1,@sStartDateWeek1 )+' 16:24' AS DATETIME2(7)),CAST(DATEADD(DAY, 1,@sStartDateWeek1) +' 23:01' AS DATETIME2(7)), 642,'B'),
	--(  N'JJ90115',  N'456組 90115', '',  N'(JJ) 456組 90115', CAST(DATEADD(DAY, 2,@sStartDateWeek1 )+' 3:05' AS DATETIME2(7)),CAST(DATEADD(DAY, 2,@sStartDateWeek1) +' 5:30' AS DATETIME2(7)), 725,'B'),
	--(  N'JJ90115',  N'456組 90115', '',  N'(JJ) 456組 90115', CAST(DATEADD(DAY, 1,@sStartDateWeek1 )+' 10:09' AS DATETIME2(7)),CAST(DATEADD(DAY, 1,@sStartDateWeek1) +' 13:47' AS DATETIME2(7)), 617,'B'),
	--(  N'JJ90115',  N'456組 90115', '',  N'(JJ) 456組 90115', CAST(DATEADD(DAY, 1,@sStartDateWeek1 )+' 14:12' AS DATETIME2(7)),CAST(DATEADD(DAY, 1,@sStartDateWeek1) +' 17:53' AS DATETIME2(7)), 534,'B'),
	--(  N'JJ90115',  N'456組 90115', '',  N'(JJ) 456組 90115', CAST(DATEADD(DAY, 1,@sStartDateWeek1 )+' 22:38' AS DATETIME2(7)),CAST(DATEADD(DAY, 2,@sStartDateWeek1) +' 1:11' AS DATETIME2(7)), 147,'B'),
	--(  N'JJ90115',  N'456組 90115', '',  N'(JJ) 456組 90115', CAST(DATEADD(DAY, 2,@sStartDateWeek1 )+' 3:14' AS DATETIME2(7)),CAST(DATEADD(DAY, 2,@sStartDateWeek1) +' 5:51' AS DATETIME2(7)), 944,'B'),
	--(  N'JJ90115',  N'456組 90115', '',  N'(JJ) 456組 90115', CAST(DATEADD(DAY, 1,@sStartDateWeek1 )+' 12:05' AS DATETIME2(7)),CAST(DATEADD(DAY, 1,@sStartDateWeek1) +' 19:55' AS DATETIME2(7)), 338,'B'),
	--(  N'JJ90115',  N'456組 90115', '',  N'(JJ) 456組 90115', CAST(DATEADD(DAY, 1,@sStartDateWeek1 )+' 23:21' AS DATETIME2(7)),CAST(DATEADD(DAY, 2,@sStartDateWeek1) +' 4:27' AS DATETIME2(7)), 557,'B'),
	--(  N'JJ90115',  N'456組 90115', '',  N'(JJ) 456組 90115', CAST(DATEADD(DAY, 1,@sStartDateWeek1 )+' 13:42' AS DATETIME2(7)),CAST(DATEADD(DAY, 1,@sStartDateWeek1) +' 21:24' AS DATETIME2(7)), 854,'B'),
	--(  N'JJ90115',  N'456組 90115', '',  N'(JJ) 456組 90115', CAST(DATEADD(DAY, 1,@sStartDateWeek1 )+' 13:48' AS DATETIME2(7)),CAST(DATEADD(DAY, 1,@sStartDateWeek1) +' 19:57' AS DATETIME2(7)), 283,'B'),
	--(  N'JJ90115',  N'456組 90115', '',  N'(JJ) 456組 90115', CAST(DATEADD(DAY, 1,@sStartDateWeek1 )+' 21:22' AS DATETIME2(7)),CAST(DATEADD(DAY, 2,@sStartDateWeek1) +' 2:21' AS DATETIME2(7)), 632,'B'),
	--(  N'JJ90115',  N'456組 90115', '',  N'(JJ) 456組 90115', CAST(DATEADD(DAY, 1,@sStartDateWeek1 )+' 8:22' AS DATETIME2(7)),CAST(DATEADD(DAY, 1,@sStartDateWeek1) +' 13:01' AS DATETIME2(7)), 268,'B'),
	--(  N'JJ90115',  N'456組 90115', '',  N'(JJ) 456組 90115', CAST(DATEADD(DAY, 1,@sStartDateWeek1 )+' 17:33' AS DATETIME2(7)),CAST(DATEADD(DAY, 1,@sStartDateWeek1) +' 21:42' AS DATETIME2(7)), 351,'B'),
	--(  N'JJ90115',  N'456組 90115', '',  N'(JJ) 456組 90115', CAST(DATEADD(DAY, 1,@sStartDateWeek1 )+' 10:38' AS DATETIME2(7)),CAST(DATEADD(DAY, 1,@sStartDateWeek1) +' 14:22' AS DATETIME2(7)), 86,'B'),
	--(  N'JJ90115',  N'456組 90115', '',  N'(JJ) 456組 90115', CAST(DATEADD(DAY, 1,@sStartDateWeek1 )+' 10:45' AS DATETIME2(7)),CAST(DATEADD(DAY, 1,@sStartDateWeek1) +' 15:44' AS DATETIME2(7)), 319,'B'),
	--(  N'JJ90115',  N'456組 90115', '',  N'(JJ) 456組 90115', CAST(DATEADD(DAY, 1,@sStartDateWeek1 )+' 23:58' AS DATETIME2(7)),CAST(DATEADD(DAY, 2,@sStartDateWeek1) +' 7:47' AS DATETIME2(7)), 323,'B')

	--;WITH cteVirtualAgentRollingdtl AS (
	--	SELECT wAgentCode_Old,
	--		   wAgentCode,
	--		   wAgentCodeIn,
	--		   wAgentCode_Display,
	--		   wStartDatetime,
	--		   wEndDatetime,
	--		   wRollingAPlayHKD,
	--		   wAgentGrp,
	--		   CASE WHEN  DATEPART(HOUR, wEndDatetime) < 8 THEN DATEADD(DAY,-1, cast(wEndDatetime AS date)) ELSE cast(wEndDatetime AS date) END ShiftDate
	--	FROM #tmpVirtualAgentRollingdtl
	--		  WHERE wEndDatetime < @sNow
	--)
	--INSERT INTO #tmpVirtualAgentRolling
	--(
	--	wPeroidNo,
	--    wAgentCode_Old,
	--    wAgentCode,
	--    wAgentCodeIn,
	--    wAgentCode_Display,
	--    wDate,
	--    wRollingAPlayHKD,
	--    wAgentGrp
	--)
	--SELECT tpp.PeroidNo,
	--	   cte.wAgentCode_Old,
 --          cte.wAgentCode,
 --          cte.wAgentCodeIn,
 --          cte.wAgentCode_Display,     
 --          cte.ShiftDate,
 --          SUM(wRollingAPlayHKD) AS wRollingAPlayHKD,
	--	   cte.wAgentGrp
 --   FROM cteVirtualAgentRollingdtl  cte
	--INNER JOIN @tmpPromotionPeroid AS tpp ON cte.ShiftDate BETWEEN tpp.StartDate AND tpp.EndDate
	--GROUP BY cte.wAgentCode_Old,
	--		 cte.wAgentCode,
	--		 cte.wAgentCodeIn,
	--		 cte.wAgentCode_Display,     
	--		 cte.ShiftDate,
	--		 cte.wAgentGrp
	
	;WITH cteRollingHKD AS (
		SELECT tpp.PeroidNo, ert.wAgentCodeIn, ma.wAgentCode_Display, ma.wCName, ma.wAccountType, SUM(ertd.wRollingHKD) AS wRollingHKD, 
			IIF(LEFT(ma.wAccountType, 1) IN ('S','A'), 'A',  IIF(LEFT(ma.wAccountType, 1) IN ('G'), 'B', 'C')) wAgentGroup
		FROM dbo.eRollTran AS ert
		INNER JOIN dbo.mAgent AS ma ON ma.wAgentCodeIn = ert.wAgentCodeIn AND LEFT(ma.wAccountType, 1) IN ('S','A','G')
		INNER JOIN dbo.mCompany AS mc ON ert.wCompNo = mc.wCompNo AND mc.wLocation = 'macau'
		INNER JOIN RollsMary.dbo.eRollTranDtl AS ertd ON ISNULL(ertd.wSettleInstantTranNo,'') = '' AND ertd.wAgentCodeIn = ert.wAgentCodeIn AND ert.wTranNo = ertd.wTranNo
		INNER JOIN @tmpPromotionPeroid AS tpp ON ertd.wDate BETWEEN tpp.StartDate AND tpp.EndDate
		WHERE ert.wStatus = 'C' AND ert.wShowType IN ('','BX')
		GROUP BY ert.wAgentCodeIn, tpp.PeroidNo, ma.wAgentCode_Display, ma.wCName, ma.wAccountType, ma.wAccountType
		--UNION ALL
		--SELECT tvar.wPeroidNo, tvar.wAgentCodeIn, tvar.wAgentCode_Display, '' AS wCName, IIF(wAgentGrp = 'A', 'A', 'G'), SUM(wRollingAPlayHKD*10000) AS wRollingHKD, tvar.wAgentGrp
		--FROM #tmpVirtualAgentRolling tvar
		--GROUP BY tvar.wAgentCodeIn, tvar.wPeroidNo, tvar.wAgentCode_Display, tvar.wAgentGrp
	)
	SELECT cr.wAgentCodeIn, cr.PeroidNo AS wPeroidNo, cr.wAgentCode_Display, cr.wCName, cr.wAccountType, cr.wRollingHKD, MAX(ISNULL(trgm.GiftRank,0)) AS wGiftRank, MAX(ISNULL(trgm.GiftAmount,0)) AS wGiftAmount
	FROM cteRollingHKD cr 
	LEFT JOIN @tmpRollingGiftMap AS trgm ON wRollingHKD > IIF(LEFT(cr.wAccountType, 1) = 'G', trgm.PlayerRolling, trgm.AgentRolling)
	GROUP BY cr.wAgentCodeIn, cr.PeroidNo, cr.wAgentCode_Display, cr.wCName, cr.wAccountType, cr.wRollingHKD

END;

GO
