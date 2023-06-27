SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/****** Script for SelectTopNRows command from SSMS  ******/
CREATE PROCEDURE  [apiGet].[SUN_GetRollingRatingByPeriod]
(	
	 @pAgentCodeIn		VARCHAR(14)='1000010254',
	@pStartGamingDate  DATE='2020/07/01',
	@pEndGamingDate   DATE='2020/07/07'
)
AS
BEGIN
	SET NOCOUNT ON

	/* OP#38813, API for SunFinance : 每週至尊大獎
	
	A. 尊皇+尊盈 group :

		S02 尊皇-非凡股東

		S01 尊皇-股東

		A04 尊盈-至尊

		A03 尊盈-卓越

		A02 尊盈-金太陽

		A01 尊盈-太陽

	B. 尊悅 group :

		G06 尊悅-王者

		G05 尊悅-星級+

		G04 尊悅-星級

		G03 尊悅-明星+

		G02 尊悅-明星

		G01 尊悅-新星
	
	*/


		DECLARE @sStartDateWeek1 NVARCHAR(20)= '0000-01-02',
				@sNow DATETIME2(7) =dbo.fnUTC8Now();

	
		CREATE TABLE #tmpVirtualAgentRolling  (
			wAgentCode_Old  NVARCHAR(20),
			wAgentCode NVARCHAR(20),
			wAgentCodeIn VARCHAR(14),
			wAgentCode_Display NVARCHAR(30),
			wDate DATE,
			wRollingAPlayHKD NUMERIC(22,4),
			wAgentGrp   VARCHAR(1)
		)
 
 
		CREATE TABLE #tmpVirtualAgentRollingdtl  (
			wAgentCode_Old  NVARCHAR(20),
			wAgentCode NVARCHAR(20),
			wAgentCodeIn VARCHAR(14),
			wAgentCode_Display NVARCHAR(30),
			wStartDatetime DATETIME2(7),
			wEndDatetime DATETIME2(7),
			wRollingAPlayHKD  NUMERIC(22,4),
			wAgentGrp   VARCHAR(1)
		)
 
 		---尊皇卡+尊盈卡 虛擬戶口 Rolling
 			INSERT INTO #tmpVirtualAgentRollingdtl
				(
					wAgentCode_Old,
					wAgentCode,
					wAgentCodeIn,
					wAgentCode_Display,
					wStartDatetime,
					wEndDatetime,
					wRollingAPlayHKD,
					wAgentGrp
				)
				VALUES
		(  N'AA10002',  N'001組 10002', '',  N'(AA) 001組 10002',  CAST(DATEADD(DAY,0,@sStartDateWeek1 )+' 8:09' AS DATETIME2(7)),CAST(DATEADD(DAY,0,@sStartDateWeek1) +' 12:54' AS DATETIME2(7)), 1582,'A'),
		(  N'AA10002',  N'001組 10002', '',  N'(AA) 001組 10002',  CAST(DATEADD(DAY,0,@sStartDateWeek1 )+' 15:02' AS DATETIME2(7)),CAST(DATEADD(DAY,0,@sStartDateWeek1) +' 19:05' AS DATETIME2(7)), 1479,'A'),
		(  N'AA10002',  N'001組 10002', '',  N'(AA) 001組 10002',  CAST(DATEADD(DAY,0,@sStartDateWeek1 )+' 22:52' AS DATETIME2(7)),CAST(DATEADD(DAY,0,@sStartDateWeek1) +' 23:44' AS DATETIME2(7)), 2463,'A'),
		(  N'AA10002',  N'001組 10002', '',  N'(AA) 001組 10002',  CAST(DATEADD(DAY,1,@sStartDateWeek1 )+' 3:43' AS DATETIME2(7)),CAST(DATEADD(DAY,1,@sStartDateWeek1) +' 6:52' AS DATETIME2(7)), 1351,'A'),
		(  N'AA10002',  N'001組 10002', '',  N'(AA) 001組 10002',  CAST(DATEADD(DAY,1,@sStartDateWeek1 )+' 13:01' AS DATETIME2(7)),CAST(DATEADD(DAY,1,@sStartDateWeek1) +' 16:12' AS DATETIME2(7)), 373,'A'),
		(  N'AA10002',  N'001組 10002', '',  N'(AA) 001組 10002',  CAST(DATEADD(DAY,1,@sStartDateWeek1 )+' 23:30' AS DATETIME2(7)),CAST(DATEADD(DAY,2,@sStartDateWeek1) +' 3:53' AS DATETIME2(7)), 3408,'A'),
		(  N'AA10002',  N'001組 10002', '',  N'(AA) 001組 10002',  CAST(DATEADD(DAY,2,@sStartDateWeek1 )+' 9:03' AS DATETIME2(7)),CAST(DATEADD(DAY,2,@sStartDateWeek1) +' 11:34' AS DATETIME2(7)), 2299,'A'),
		(  N'AA10002',  N'001組 10002', '',  N'(AA) 001組 10002',  CAST(DATEADD(DAY,2,@sStartDateWeek1 )+' 15:36' AS DATETIME2(7)),CAST(DATEADD(DAY,2,@sStartDateWeek1) +' 19:26' AS DATETIME2(7)), 2190,'A'),
		(  N'AA10002',  N'001組 10002', '',  N'(AA) 001組 10002',  CAST(DATEADD(DAY,2,@sStartDateWeek1 )+' 22:25' AS DATETIME2(7)),CAST(DATEADD(DAY,3,@sStartDateWeek1) +' 1:10' AS DATETIME2(7)), 1166,'A'),
		(  N'AA10002',  N'001組 10002', '',  N'(AA) 001組 10002',  CAST(DATEADD(DAY,3,@sStartDateWeek1 )+' 2:09' AS DATETIME2(7)),CAST(DATEADD(DAY,3,@sStartDateWeek1) +' 7:23' AS DATETIME2(7)), 1017,'A'),
		(  N'AA10002',  N'001組 10002', '',  N'(AA) 001組 10002',  CAST(DATEADD(DAY,3,@sStartDateWeek1 )+' 18:53' AS DATETIME2(7)),CAST(DATEADD(DAY,4,@sStartDateWeek1) +' 7:21' AS DATETIME2(7)), 3484,'A'),
		(  N'AA10002',  N'001組 10002', '',  N'(AA) 001組 10002',  CAST(DATEADD(DAY,4,@sStartDateWeek1 )+' 8:41' AS DATETIME2(7)),CAST(DATEADD(DAY,4,@sStartDateWeek1) +' 19:46' AS DATETIME2(7)), 2266,'A'),
		(  N'AA10002',  N'001組 10002', '',  N'(AA) 001組 10002',  CAST(DATEADD(DAY,4,@sStartDateWeek1 )+' 22:08' AS DATETIME2(7)),CAST(DATEADD(DAY,5,@sStartDateWeek1) +' 5:09' AS DATETIME2(7)), 2190,'A'),
		(  N'AA10002',  N'001組 10002', '',  N'(AA) 001組 10002',  CAST(DATEADD(DAY,6,@sStartDateWeek1 )+' 8:09' AS DATETIME2(7)),CAST(DATEADD(DAY,6,@sStartDateWeek1) +' 14:09' AS DATETIME2(7)), 1126,'A'),
		(  N'AA10002',  N'001組 10002', '',  N'(AA) 001組 10002',  CAST(DATEADD(DAY,6,@sStartDateWeek1 )+' 18:29' AS DATETIME2(7)),CAST(DATEADD(DAY,6,@sStartDateWeek1) +' 23:59' AS DATETIME2(7)), 2259,'A'),
		(  N'AA10002',  N'001組 10002', '',  N'(AA) 001組 10002',  CAST(DATEADD(DAY,7,@sStartDateWeek1 )+' 3:48' AS DATETIME2(7)),CAST(DATEADD(DAY,7,@sStartDateWeek1) +' 7:39' AS DATETIME2(7)), 1764,'A'),

		(  N'XX16041',  N'345組 16041', '',  N'(XX) 345組 16041',  CAST(DATEADD(DAY,0,@sStartDateWeek1 )+' 18:29' AS DATETIME2(7)),CAST(DATEADD(DAY,0,@sStartDateWeek1) +' 23:41' AS DATETIME2(7)), 4105,'A'),
		(  N'XX16041',  N'345組 16041', '',  N'(XX) 345組 16041',  CAST(DATEADD(DAY,1,@sStartDateWeek1 )+' 9:43' AS DATETIME2(7)),CAST(DATEADD(DAY,1,@sStartDateWeek1) +' 12:58' AS DATETIME2(7)), 2043,'A'),
		(  N'XX16041',  N'345組 16041', '',  N'(XX) 345組 16041',  CAST(DATEADD(DAY,1,@sStartDateWeek1 )+' 16:11' AS DATETIME2(7)),CAST(DATEADD(DAY,1,@sStartDateWeek1) +' 21:41' AS DATETIME2(7)), 1986,'A'),
		(  N'XX16041',  N'345組 16041', '',  N'(XX) 345組 16041',  CAST(DATEADD(DAY,2,@sStartDateWeek1 )+' 1:35' AS DATETIME2(7)),CAST(DATEADD(DAY,2,@sStartDateWeek1) +' 6:27' AS DATETIME2(7)), 1036,'A'),
		(  N'XX16041',  N'345組 16041', '',  N'(XX) 345組 16041',  CAST(DATEADD(DAY,3,@sStartDateWeek1 )+' 18:07' AS DATETIME2(7)),CAST(DATEADD(DAY,4,@sStartDateWeek1) +' 2:46' AS DATETIME2(7)), 215,'A'),
		(  N'XX16041',  N'345組 16041', '',  N'(XX) 345組 16041',  CAST(DATEADD(DAY,4,@sStartDateWeek1 )+' 9:13' AS DATETIME2(7)),CAST(DATEADD(DAY,4,@sStartDateWeek1) +' 12:33' AS DATETIME2(7)), 866,'A'),
		(  N'XX16041',  N'345組 16041', '',  N'(XX) 345組 16041',  CAST(DATEADD(DAY,4,@sStartDateWeek1 )+' 14:44' AS DATETIME2(7)),CAST(DATEADD(DAY,4,@sStartDateWeek1) +' 19:45' AS DATETIME2(7)), 1284,'A'),
		(  N'XX16041',  N'345組 16041', '',  N'(XX) 345組 16041',  CAST(DATEADD(DAY,4,@sStartDateWeek1 )+' 22:07' AS DATETIME2(7)),CAST(DATEADD(DAY,5,@sStartDateWeek1) +' 0:44' AS DATETIME2(7)), 839,'A'),
		(  N'XX16041',  N'345組 16041', '',  N'(XX) 345組 16041',  CAST(DATEADD(DAY,5,@sStartDateWeek1 )+' 2:40' AS DATETIME2(7)),CAST(DATEADD(DAY,5,@sStartDateWeek1) +' 6:20' AS DATETIME2(7)), 1411,'A'),
		(  N'XX16041',  N'345組 16041', '',  N'(XX) 345組 16041',  CAST(DATEADD(DAY,5,@sStartDateWeek1 )+' 8:54' AS DATETIME2(7)),CAST(DATEADD(DAY,5,@sStartDateWeek1) +' 14:09' AS DATETIME2(7)), 3539,'A'),
		(  N'XX16041',  N'345組 16041', '',  N'(XX) 345組 16041',  CAST(DATEADD(DAY,5,@sStartDateWeek1 )+' 19:03' AS DATETIME2(7)),CAST(DATEADD(DAY,5,@sStartDateWeek1) +' 21:43' AS DATETIME2(7)), 1230,'A'),
		(  N'XX16041',  N'345組 16041', '',  N'(XX) 345組 16041',  CAST(DATEADD(DAY,6,@sStartDateWeek1 )+' 3:05' AS DATETIME2(7)),CAST(DATEADD(DAY,6,@sStartDateWeek1) +' 5:43' AS DATETIME2(7)), 1028,'A'),
		(  N'XX16041',  N'345組 16041', '',  N'(XX) 345組 16041',  CAST(DATEADD(DAY,6,@sStartDateWeek1 )+' 10:27' AS DATETIME2(7)),CAST(DATEADD(DAY,7,@sStartDateWeek1) +' 3:02' AS DATETIME2(7)), 7164,'A'),

		(  N'ZZ21523',  N'678組 21523', '',  N'(ZZ) 678組 21523', CAST(DATEADD(DAY,0,@sStartDateWeek1 )+' 16:25' AS DATETIME2(7)),CAST(DATEADD(DAY,1,@sStartDateWeek1) +' 3:43' AS DATETIME2(7)), 1691,'A'),
		(  N'ZZ21523',  N'678組 21523', '',  N'(ZZ) 678組 21523', CAST(DATEADD(DAY,2,@sStartDateWeek1 )+' 8:11' AS DATETIME2(7)),CAST(DATEADD(DAY,2,@sStartDateWeek1) +' 15:48' AS DATETIME2(7)), 1362,'A'),
		(  N'ZZ21523',  N'678組 21523', '',  N'(ZZ) 678組 21523', CAST(DATEADD(DAY,2,@sStartDateWeek1 )+' 16:53' AS DATETIME2(7)),CAST(DATEADD(DAY,2,@sStartDateWeek1) +' 21:26' AS DATETIME2(7)), 1351,'A'),
		(  N'ZZ21523',  N'678組 21523', '',  N'(ZZ) 678組 21523', CAST(DATEADD(DAY,3,@sStartDateWeek1 )+' 1:30' AS DATETIME2(7)),CAST(DATEADD(DAY,3,@sStartDateWeek1) +' 7:00' AS DATETIME2(7)), 1413,'A'),
		(  N'ZZ21523',  N'678組 21523', '',  N'(ZZ) 678組 21523', CAST(DATEADD(DAY,3,@sStartDateWeek1 )+' 9:02' AS DATETIME2(7)),CAST(DATEADD(DAY,3,@sStartDateWeek1) +' 15:29' AS DATETIME2(7)), 5704,'A'),
		(  N'ZZ21523',  N'678組 21523', '',  N'(ZZ) 678組 21523', CAST(DATEADD(DAY,3,@sStartDateWeek1 )+' 21:39' AS DATETIME2(7)),CAST(DATEADD(DAY,4,@sStartDateWeek1) +' 6:11' AS DATETIME2(7)), 3938,'A'),
		(  N'ZZ21523',  N'678組 21523', '',  N'(ZZ) 678組 21523', CAST(DATEADD(DAY,4,@sStartDateWeek1 )+' 11:03' AS DATETIME2(7)),CAST(DATEADD(DAY,5,@sStartDateWeek1) +' 3:04' AS DATETIME2(7)), 6549,'A')



		---尊悅卡 虛擬戶口 Rolling
		INSERT INTO #tmpVirtualAgentRollingdtl
		(
		    wAgentCode_Old,
		    wAgentCode,
		    wAgentCodeIn,
		    wAgentCode_Display,
		    wStartDatetime,
		    wEndDatetime,
		    wRollingAPlayHKD,
		    wAgentGrp
		)
		VALUES
		(  N'XX10514',  N'345組 10514', '',  N'(XX) 345組 10514', CAST(DATEADD(DAY,0,@sStartDateWeek1 ) +' 9:05' AS DATETIME2(7)),CAST(DATEADD(DAY,0,@sStartDateWeek1 ) +' 13:52' AS DATETIME2(7)), 733,'B'),
		(  N'XX10514',  N'345組 10514', '',  N'(XX) 345組 10514', CAST(DATEADD(DAY,0,@sStartDateWeek1 ) +' 14:12' AS DATETIME2(7)),CAST(DATEADD(DAY,0,@sStartDateWeek1 ) +' 17:31' AS DATETIME2(7)), 685,'B'),
		(  N'XX10514',  N'345組 10514', '',  N'(XX) 345組 10514', CAST(DATEADD(DAY,0,@sStartDateWeek1 )+' 20:30' AS DATETIME2(7)),CAST(DATEADD(DAY,1,@sStartDateWeek1) +' 0:02' AS DATETIME2(7)), 1141,'B'),
		(  N'XX10514',  N'345組 10514', '',  N'(XX) 345組 10514', CAST(DATEADD(DAY,1,@sStartDateWeek1 )+' 3:08' AS DATETIME2(7)),CAST(DATEADD(DAY,1,@sStartDateWeek1) +' 5:46' AS DATETIME2(7)), 626,'B'),
		(  N'XX10514',  N'345組 10514', '',  N'(XX) 345組 10514', CAST(DATEADD(DAY,1,@sStartDateWeek1 )+' 9:00' AS DATETIME2(7)),CAST(DATEADD(DAY,1,@sStartDateWeek1) +' 18:38' AS DATETIME2(7)), 173,'B'),
		(  N'XX10514',  N'345組 10514', '',  N'(XX) 345組 10514', CAST(DATEADD(DAY,1,@sStartDateWeek1 )+' 20:15' AS DATETIME2(7)),CAST(DATEADD(DAY,2,@sStartDateWeek1) +' 4:33' AS DATETIME2(7)), 1579,'B'),
		(  N'XX10514',  N'345組 10514', '',  N'(XX) 345組 10514', CAST(DATEADD(DAY,2,@sStartDateWeek1 )+' 8:13' AS DATETIME2(7)),CAST(DATEADD(DAY,2,@sStartDateWeek1) +' 13:06' AS DATETIME2(7)), 1065,'B'),
		(  N'XX10514',  N'345組 10514', '',  N'(XX) 345組 10514', CAST(DATEADD(DAY,2,@sStartDateWeek1 )+' 14:58' AS DATETIME2(7)),CAST(DATEADD(DAY,2,@sStartDateWeek1) +' 19:07' AS DATETIME2(7)), 1014,'B'),
		(  N'XX10514',  N'345組 10514', '',  N'(XX) 345組 10514', CAST(DATEADD(DAY,2,@sStartDateWeek1 )+' 22:35' AS DATETIME2(7)),CAST(DATEADD(DAY,3,@sStartDateWeek1) +' 0:20' AS DATETIME2(7)), 540,'B'),
		(  N'XX10514',  N'345組 10514', '',  N'(XX) 345組 10514', CAST(DATEADD(DAY,3,@sStartDateWeek1 )+' 2:40' AS DATETIME2(7)),CAST(DATEADD(DAY,3,@sStartDateWeek1) +' 6:35' AS DATETIME2(7)), 471,'B'),
		(  N'XX10514',  N'345組 10514', '',  N'(XX) 345組 10514', CAST(DATEADD(DAY,3,@sStartDateWeek1 )+' 16:08' AS DATETIME2(7)),CAST(DATEADD(DAY,4,@sStartDateWeek1) +' 1:03' AS DATETIME2(7)), 1614,'B'),
		(  N'XX10514',  N'345組 10514', '',  N'(XX) 345組 10514', CAST(DATEADD(DAY,4,@sStartDateWeek1 )+' 12:18' AS DATETIME2(7)),CAST(DATEADD(DAY,4,@sStartDateWeek1) +' 16:18' AS DATETIME2(7)), 1050,'B'),
		(  N'XX10514',  N'345組 10514', '',  N'(XX) 345組 10514', CAST(DATEADD(DAY,5,@sStartDateWeek1 )+' 1:57' AS DATETIME2(7)),CAST(DATEADD(DAY,5,@sStartDateWeek1) +' 3:46' AS DATETIME2(7)), 1014,'B'),
		(  N'XX10514',  N'345組 10514', '',  N'(XX) 345組 10514', CAST(DATEADD(DAY,6,@sStartDateWeek1 )+' 8:22' AS DATETIME2(7)),CAST(DATEADD(DAY,6,@sStartDateWeek1) +' 14:27' AS DATETIME2(7)), 522,'B'),
		(  N'XX10514',  N'345組 10514', '',  N'(XX) 345組 10514', CAST(DATEADD(DAY,6,@sStartDateWeek1 )+' 16:59' AS DATETIME2(7)),CAST(DATEADD(DAY,6,@sStartDateWeek1) +' 21:21' AS DATETIME2(7)), 1047,'B'),
		(  N'XX10514',  N'345組 10514', '',  N'(XX) 345組 10514', CAST(DATEADD(DAY,7,@sStartDateWeek1 )+' 2:40' AS DATETIME2(7)),CAST(DATEADD(DAY,7,@sStartDateWeek1) +' 5:03' AS DATETIME2(7)), 817,'B'),

		(  N'AA18899',  N'001組 18899', '',  N'(AA) 001組 18899', CAST(DATEADD(DAY,0,@sStartDateWeek1 )+' 17:47' AS DATETIME2(7)),CAST(DATEADD(DAY,1,@sStartDateWeek1) +' 2:03' AS DATETIME2(7)), 1821,'B'),
		(  N'AA18899',  N'001組 18899', '',  N'(AA) 001組 18899', CAST(DATEADD(DAY,1,@sStartDateWeek1 )+' 11:21' AS DATETIME2(7)),CAST(DATEADD(DAY,1,@sStartDateWeek1) +' 14:09' AS DATETIME2(7)), 906,'B'),
		(  N'AA18899',  N'001組 18899', '',  N'(AA) 001組 18899', CAST(DATEADD(DAY,1,@sStartDateWeek1 )+' 18:18' AS DATETIME2(7)),CAST(DATEADD(DAY,1,@sStartDateWeek1) +' 21:23' AS DATETIME2(7)), 881,'B'),
		(  N'AA18899',  N'001組 18899', '',  N'(AA) 001組 18899', CAST(DATEADD(DAY,2,@sStartDateWeek1 )+' 2:31' AS DATETIME2(7)),CAST(DATEADD(DAY,2,@sStartDateWeek1) +' 5:40' AS DATETIME2(7)), 459,'B'),
		(  N'AA18899',  N'001組 18899', '',  N'(AA) 001組 18899', CAST(DATEADD(DAY,3,@sStartDateWeek1 )+' 17:40' AS DATETIME2(7)),CAST(DATEADD(DAY,4,@sStartDateWeek1) +' 5:41' AS DATETIME2(7)), 95,'B'),
		(  N'AA18899',  N'001組 18899', '',  N'(AA) 001組 18899', CAST(DATEADD(DAY,4,@sStartDateWeek1 )+' 10:21' AS DATETIME2(7)),CAST(DATEADD(DAY,4,@sStartDateWeek1) +' 13:56' AS DATETIME2(7)), 384,'B'),
		(  N'AA18899',  N'001組 18899', '',  N'(AA) 001組 18899', CAST(DATEADD(DAY,4,@sStartDateWeek1 )+' 14:17' AS DATETIME2(7)),CAST(DATEADD(DAY,4,@sStartDateWeek1) +' 17:29' AS DATETIME2(7)), 570,'B'),
		(  N'AA18899',  N'001組 18899', '',  N'(AA) 001組 18899', CAST(DATEADD(DAY,4,@sStartDateWeek1 )+' 22:01' AS DATETIME2(7)),CAST(DATEADD(DAY,5,@sStartDateWeek1) +' 1:21' AS DATETIME2(7)), 372,'B'),
		(  N'AA18899',  N'001組 18899', '',  N'(AA) 001組 18899', CAST(DATEADD(DAY,5,@sStartDateWeek1 )+' 2:03' AS DATETIME2(7)),CAST(DATEADD(DAY,5,@sStartDateWeek1) +' 5:23' AS DATETIME2(7)), 626,'B'),
		(  N'AA18899',  N'001組 18899', '',  N'(AA) 001組 18899', CAST(DATEADD(DAY,5,@sStartDateWeek1 )+' 10:54' AS DATETIME2(7)),CAST(DATEADD(DAY,5,@sStartDateWeek1) +' 15:53' AS DATETIME2(7)), 1570,'B'),
		(  N'AA18899',  N'001組 18899', '',  N'(AA) 001組 18899', CAST(DATEADD(DAY,5,@sStartDateWeek1 )+' 19:51' AS DATETIME2(7)),CAST(DATEADD(DAY,5,@sStartDateWeek1) +' 20:19' AS DATETIME2(7)), 546,'B'),
		(  N'AA18899',  N'001組 18899', '',  N'(AA) 001組 18899', CAST(DATEADD(DAY,6,@sStartDateWeek1 )+' 0:57' AS DATETIME2(7)),CAST(DATEADD(DAY,6,@sStartDateWeek1) +' 4:05' AS DATETIME2(7)), 456,'B'),
		(  N'AA18899',  N'001組 18899', '',  N'(AA) 001組 18899', CAST(DATEADD(DAY,6,@sStartDateWeek1 )+' 19:23' AS DATETIME2(7)),CAST(DATEADD(DAY,6,@sStartDateWeek1) +' 20:16' AS DATETIME2(7)), 3178,'B'),

		(  N'JJ90115',  N'456組 90115', '',  N'(JJ) 456組 90115', CAST(DATEADD(DAY,0,@sStartDateWeek1 )+' 16:37' AS DATETIME2(7)),CAST(DATEADD(DAY,1,@sStartDateWeek1) +' 7:33' AS DATETIME2(7)), 760,'B'),
		(  N'JJ90115',  N'456組 90115', '',  N'(JJ) 456組 90115', CAST(DATEADD(DAY,2,@sStartDateWeek1 )+' 9:35' AS DATETIME2(7)),CAST(DATEADD(DAY,2,@sStartDateWeek1) +' 15:02' AS DATETIME2(7)), 612,'B'),
		(  N'JJ90115',  N'456組 90115', '',  N'(JJ) 456組 90115', CAST(DATEADD(DAY,2,@sStartDateWeek1 )+' 16:13' AS DATETIME2(7)),CAST(DATEADD(DAY,2,@sStartDateWeek1) +' 21:13' AS DATETIME2(7)), 607,'B'),
		(  N'JJ90115',  N'456組 90115', '',  N'(JJ) 456組 90115', CAST(DATEADD(DAY,3,@sStartDateWeek1 )+' 3:39' AS DATETIME2(7)),CAST(DATEADD(DAY,3,@sStartDateWeek1) +' 6:43' AS DATETIME2(7)), 634,'B'),
		(  N'JJ90115',  N'456組 90115', '',  N'(JJ) 456組 90115', CAST(DATEADD(DAY,3,@sStartDateWeek1 )+' 8:34' AS DATETIME2(7)),CAST(DATEADD(DAY,3,@sStartDateWeek1) +' 18:08' AS DATETIME2(7)), 2563,'B'),
		(  N'JJ90115',  N'456組 90115', '',  N'(JJ) 456組 90115', CAST(DATEADD(DAY,3,@sStartDateWeek1 )+' 20:40' AS DATETIME2(7)),CAST(DATEADD(DAY,4,@sStartDateWeek1) +' 2:27' AS DATETIME2(7)), 1769,'B'),
		(  N'JJ90115',  N'456組 90115', '',  N'(JJ) 456組 90115', CAST(DATEADD(DAY,4,@sStartDateWeek1 )+' 17:20' AS DATETIME2(7)),CAST(DATEADD(DAY,5,@sStartDateWeek1) +' 3:18' AS DATETIME2(7)), 2943,'B')

	

		;WITH cteVirtualAgentRollingdtl AS (
			SELECT wAgentCode_Old,
				   wAgentCode,
				   wAgentCodeIn,
				   wAgentCode_Display,
				   wStartDatetime,
				   wEndDatetime,
				   wRollingAPlayHKD,
				   wAgentGrp,
				   CASE WHEN  DATEPART(HOUR, wEndDatetime)<8 THEN DATEADD(DAY,-1, cast(wEndDatetime AS date)) ELSE 	 cast(wEndDatetime AS date) END ShiftDate
			 FROM #tmpVirtualAgentRollingdtl
				  WHERE wEndDatetime<@sNow
		)
		INSERT INTO #tmpVirtualAgentRolling
		(
		    wAgentCode_Old,
		    wAgentCode,
		    wAgentCodeIn,
		    wAgentCode_Display,
		    wDate,
		    wRollingAPlayHKD,
		    wAgentGrp
		)
		SELECT cte.wAgentCode_Old,
               cte.wAgentCode,
               cte.wAgentCodeIn,
               cte.wAgentCode_Display,     
               cte.ShiftDate,
               SUM(wRollingAPlayHKD) AS wRollingAPlayHKD,
			   cte.wAgentGrp
        FROM cteVirtualAgentRollingdtl  cte
		GROUP BY cte.wAgentCode_Old,
				 cte.wAgentCode,
				 cte.wAgentCodeIn,
				 cte.wAgentCode_Display,     
				 cte.ShiftDate,
				 cte.wAgentGrp

	/*
	
	
    		---尊皇卡+尊盈卡   虛擬戶口
    		INSERT INTO #tmpVirtualAgentRolling
    		( wAgentCode_Old,wAgentCode,wAgentCodeIn,wAgentCode_Display,wDate,wRollingAPlayHKD,wAgentGrp)
    		VALUES
    		(  N'AA10002',  N'001組 10002', '',  N'(AA) 001組 10002', DATEADD(DAY,1,@sStartDateWeek1), 6792,'A'),
    		(  N'AA10002',  N'001組 10002', '',  N'(AA) 001組 10002', DATEADD(DAY,2,@sStartDateWeek1), 3735,'A'),
    		(  N'AA10002',  N'001組 10002', '',  N'(AA) 001組 10002', DATEADD(DAY,3,@sStartDateWeek1), 6591,'A'),
    		(  N'AA10002',  N'001組 10002', '',  N'(AA) 001組 10002', DATEADD(DAY,4,@sStartDateWeek1), 3441,'A'),
    		(  N'AA10002',  N'001組 10002', '',  N'(AA) 001組 10002', DATEADD(DAY,5,@sStartDateWeek1), 4401,'A'),
    		(  N'AA10002',  N'001組 10002', '',  N'(AA) 001組 10002', DATEADD(DAY,6,@sStartDateWeek1), 0,'A'),
    		(  N'AA10002',  N'001組 10002', '',  N'(AA) 001組 10002', DATEADD(DAY,7,@sStartDateWeek1), 5088,'A')
    
    
    		INSERT INTO #tmpVirtualAgentRolling
    		( wAgentCode_Old,wAgentCode,wAgentCodeIn,wAgentCode_Display,wDate,wRollingAPlayHKD,wAgentGrp)
    		VALUES
    		(  N'XX16041',  N'345組 16041', '',  N'(XX) 345組 16041', DATEADD(DAY,1,@sStartDateWeek1), 3955,'A'),
    		(  N'XX16041',  N'345組 16041', '',  N'(XX) 345組 16041', DATEADD(DAY,2,@sStartDateWeek1), 4880,'A'),
    		(  N'XX16041',  N'345組 16041', '',  N'(XX) 345組 16041', DATEADD(DAY,3,@sStartDateWeek1), 0,'A'),
    		(  N'XX16041',  N'345組 16041', '',  N'(XX) 345組 16041', DATEADD(DAY,4,@sStartDateWeek1), 208,'A'),
    		(  N'XX16041',  N'345組 16041', '',  N'(XX) 345組 16041', DATEADD(DAY,5,@sStartDateWeek1), 4241,'A'),
    		(  N'XX16041',  N'345組 16041', '',  N'(XX) 345組 16041', DATEADD(DAY,6,@sStartDateWeek1), 5585,'A'),
    		(  N'XX16041',  N'345組 16041', '',  N'(XX) 345組 16041', DATEADD(DAY,7,@sStartDateWeek1), 6900,'A')
    
    		INSERT INTO #tmpVirtualAgentRolling
    		( wAgentCode_Old,wAgentCode,wAgentCodeIn,wAgentCode_Display,wDate,wRollingAPlayHKD,wAgentGrp)
    		VALUES
    		(  N'ZZ21523',  N'678組 21523', '',  N'(ZZ) 678組 21523', DATEADD(DAY,1,@sStartDateWeek1), 1696,'A'),
    		(  N'ZZ21523',  N'678組 21523', '',  N'(ZZ) 678組 21523', DATEADD(DAY,2,@sStartDateWeek1), 0,'A'),
    		(  N'ZZ21523',  N'678組 21523', '',  N'(ZZ) 678組 21523', DATEADD(DAY,3,@sStartDateWeek1), 4138,'A'),
    		(  N'ZZ21523',  N'678組 21523', '',  N'(ZZ) 678組 21523', DATEADD(DAY,4,@sStartDateWeek1), 9669,'A'),
    		(  N'ZZ21523',  N'678組 21523', '',  N'(ZZ) 678組 21523', DATEADD(DAY,5,@sStartDateWeek1), 6567,'A'),
    		(  N'ZZ21523',  N'678組 21523', '',  N'(ZZ) 678組 21523', DATEADD(DAY,6,@sStartDateWeek1), 0,'A'),
    		(  N'ZZ21523',  N'678組 21523', '',  N'(ZZ) 678組 21523', DATEADD(DAY,7,@sStartDateWeek1), 0,'A')
    
    
    	
    
    
    		---尊悅卡   虛擬戶口
    	
    		INSERT INTO #tmpVirtualAgentRolling
    		( wAgentCode_Old,wAgentCode,wAgentCodeIn,wAgentCode_Display,wDate,wRollingAPlayHKD,wAgentGrp)
    		VALUES
    		(  N'XX10514',  N'345組 10514', '',  N'(XX) 345組 10514', DATEADD(DAY,1,@sStartDateWeek1), 3170,'B'),	
    		(  N'XX10514',  N'345組 10514', '',  N'(XX) 345組 10514', DATEADD(DAY,2,@sStartDateWeek1), 1743,'B'),	
    		(  N'XX10514',  N'345組 10514', '',  N'(XX) 345組 10514', DATEADD(DAY,3,@sStartDateWeek1), 3076,'B'),	
    		(  N'XX10514',  N'345組 10514', '',  N'(XX) 345組 10514', DATEADD(DAY,4,@sStartDateWeek1), 1606,'B'),	
    		(  N'XX10514',  N'345組 10514', '',  N'(XX) 345組 10514', DATEADD(DAY,5,@sStartDateWeek1), 2054,'B'),
    		(  N'XX10514',  N'345組 10514', '',  N'(XX) 345組 10514', DATEADD(DAY,6,@sStartDateWeek1), 0,'B'),
    		(  N'XX10514',  N'345組 10514', '',  N'(XX) 345組 10514', DATEADD(DAY,7,@sStartDateWeek1), 2374,'B')
    	
    		INSERT INTO #tmpVirtualAgentRolling
    		( wAgentCode_Old,wAgentCode,wAgentCodeIn,wAgentCode_Display,wDate,wRollingAPlayHKD,wAgentGrp)
    		VALUES
    		(  N'AA18899',  N'001組 18899', '',  N'(AA) 001組 18899', DATEADD(DAY,1,@sStartDateWeek1), 1825,'B'),		
    		(  N'AA18899',  N'001組 18899', '',  N'(AA) 001組 18899', DATEADD(DAY,2,@sStartDateWeek1), 2252,'B'),		
    		(  N'AA18899',  N'001組 18899', '',  N'(AA) 001組 18899', DATEADD(DAY,3,@sStartDateWeek1), 0,'B'),	
    		(  N'AA18899',  N'001組 18899', '',  N'(AA) 001組 18899', DATEADD(DAY,4,@sStartDateWeek1), 96,'B'),	
    		(  N'AA18899',  N'001組 18899', '',  N'(AA) 001組 18899', DATEADD(DAY,5,@sStartDateWeek1), 1957,'B'),	
    		(  N'AA18899',  N'001組 18899', '',  N'(AA) 001組 18899', DATEADD(DAY,6,@sStartDateWeek1), 2578,'B'),	
    		(  N'AA18899',  N'001組 18899', '',  N'(AA) 001組 18899', DATEADD(DAY,7,@sStartDateWeek1), 3185,'B')
    	
    
    		INSERT INTO #tmpVirtualAgentRolling
    		( wAgentCode_Old,wAgentCode,wAgentCodeIn,wAgentCode_Display,wDate,wRollingAPlayHKD,wAgentGrp)
    		VALUES
    		(  N'JJ90115',  N'456組 90115', '',  N'(JJ) 456組 90115', DATEADD(DAY,1,@sStartDateWeek1), 771,'B'),	
    		(  N'JJ90115',  N'456組 90115', '',  N'(JJ) 456組 90115', DATEADD(DAY,2,@sStartDateWeek1), 0,'B'),	
    		(  N'JJ90115',  N'456組 90115', '',  N'(JJ) 456組 90115', DATEADD(DAY,3,@sStartDateWeek1), 1881,'B'),	
    		(  N'JJ90115',  N'456組 90115', '',  N'(JJ) 456組 90115', DATEADD(DAY,4,@sStartDateWeek1), 4395,'B'),	
    		(  N'JJ90115',  N'456組 90115', '',  N'(JJ) 456組 90115', DATEADD(DAY,5,@sStartDateWeek1), 2985,'B'),	
    		(  N'JJ90115',  N'456組 90115', '',  N'(JJ) 456組 90115', DATEADD(DAY,6,@sStartDateWeek1), 0,'B'),	
    		(  N'JJ90115',  N'456組 90115', '',  N'(JJ) 456組 90115', DATEADD(DAY,7,@sStartDateWeek1), 0,'B')
    	*/
	


	;WITH cteAgentLabel AS (	
		SELECT ma.wAgentCodeIn,
			   mae.wStopM,
			   ma.wIsDirectCreditAcc,
			   mae.wCreditBlackList
		FROM RollsMary.dbo.mAgent ma
		LEFT JOIN RollsMary.dbo.mAgentExt mae ON mae.wAgentCodeIn = ma.wAgentCodeIn
		GROUP BY ma.wAgentCodeIn,
			   mae.wStopM,
			   ma.wIsDirectCreditAcc,
			   mae.wCreditBlackList
	 ),cteInputAgentGroup AS (
			SELECT wAccountType,
				IIF(LEFT(ma.wAccountType, 1) IN ('S','A'), 'A',  IIF(LEFT(ma.wAccountType, 1) IN ('G'), 'B', 'C')) wAgentGroup
			FROM RollsMary.dbo.mAgent ma
			WHERE ma.wAgentCodeIn=@pAgentCodeIn 
	
	), cteAgentGroup AS (
		SELECT wAgentCodeIn, IIF(LEFT(cteiag.wAccountType, 1) IN ('S','A'), 'A',  IIF(LEFT(cteiag.wAccountType, 1) IN ('G'), 'B', 'C')) AgentGroup
		FROM cteInputAgentGroup cteiag
		INNER JOIN RollsMary.dbo.mAgent ma ON IIF(LEFT(ma.wAccountType, 1) IN ('S','A'), 'A',  IIF(LEFT(ma.wAccountType, 1) IN ('G'), 'B', 'C'))=  IIF(LEFT(cteiag.wAccountType, 1) IN ('S','A'), 'A',  IIF(LEFT(cteiag.wAccountType, 1) IN ('G'), 'B', 'C'))  AND ma.wLineGrp NOT IN ('V','Q')
	
	),cteAgentGroupFilter AS(
		SELECT ctega.wAgentCodeIn,
			   ctega.AgentGroup
			   FROM cteAgentGroup ctega
		 INNER join  cteAgentLabel cteal ON cteal.wAgentCodeIn=ctega.wAgentCodeIn AND cteal.wStopM <>'Y' AND cteal.wCreditBlackList <>'Y'
		 WHERE ctega.AgentGroup IN('A','B')
	),cteAgentRollingWithVirtualAgent AS (
		SELECT   mabrd.wAgentCodeIn ,ma.wAgentCode,ma.wAgentCode_Display,SUM(mabrd.wRollingAPlayHKD) RollingHKD FROM RollsMary.dbo.mAgentBalRollingDay mabrd
		INNER JOIN cteAgentGroupFilter cteA ON cteA.wAgentCodeIn = mabrd.wAgentCodeIn
		INNER JOIN RollsMary.dbo.mCompany mc ON mc.wCompNo=mabrd.wCompNo AND  mc.wLocation='macau'
		  INNER JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn=cteA.wAgentCodeIn
		WHERE mabrd.wDate>=@pStartGamingDate AND mabrd.wDate<=@pEndGamingDate
		GROUP BY mabrd.wAgentCodeIn	,ma.wAgentCode,ma.wAgentCode_Display 
		UNION ALL
		SELECT tvar.wAgentCodeIn,tvar.wAgentCode,tvar.wAgentCode_Display,SUM(wRollingAPlayHKD*10000) RollingHKD
		FROM  #tmpVirtualAgentRolling tvar
		INNER JOIN cteInputAgentGroup cteiag ON cteiag.wAgentGroup=tvar.wAgentGrp
		WHERE  tvar.wDate>=@pStartGamingDate AND tvar.wDate<=@pEndGamingDate 
		GROUP BY  tvar.wAgentCodeIn,tvar.wAgentCode,tvar.wAgentCode_Display

	),cteTop3AgentGroupRating AS (
		SELECT  TOP 3  ROW_NUMBER() OVER (ORDER BY RollingHKD DESC) Rating, 
				cteAgtr.wAgentCodeIn,
                cteAgtr.wAgentCode,
                cteAgtr.wAgentCode_Display,
                cteAgtr.RollingHKD 
		FROM cteAgentRollingWithVirtualAgent cteAgtr 
		ORDER BY RollingHKD DESC
			),cteResult AS(
	SELECT CAST(ctetop3.Rating AS INT) Rating,
           ctetop3.wAgentCodeIn,
		   ctetop3.wAgentCode,
		   ctetop3.wAgentCode_Display,
           ctetop3.RollingHKD  RollingHKD,
		   'HKD' AS currCode,
		   @pStartGamingDate AS StartGamingDate,
		   @pEndGamingDate AS  EndGamingDate
		   FROM cteTop3AgentGroupRating ctetop3		 
	 UNION ALL
     SELECT 0 AS Rating, 
			ma.wAgentCodeIn,
			ma.wAgentCode,
			ma.wAgentCode_Display,
			ISNULL(SUM( mabrd.wRollingAPlayHKD),0) RollingHKD ,
			'HKD' AS currCode,
		    @pStartGamingDate AS StartGamingDate,
		    @pEndGamingDate AS  EndGamingDate	 
	 FROM RollsMary.dbo.mAgent ma 
	 left JOIN RollsMary.dbo.mAgentBalRollingDay mabrd   ON ma.wAgentCodeIn=mabrd.wAgentCodeIn AND mabrd.wDate>=@pStartGamingDate AND mabrd.wDate<=@pEndGamingDate 
	 WHERE  ma.wAgentCodeIn=@pAgentCodeIn
	 GROUP BY ma.wAgentCode,ma.wAgentCodeIn,ma.wAgentCode_Display
	 )
	 SELECT cteResult.Rating,
			cteResult.wAgentCode,
            cteResult.wAgentCodeIn,
            cteResult.wAgentCode_Display,
            CAST(cteResult.RollingHKD  AS NUMERIC(22,4)) RollingHKD,
            cteResult.currCode,
            cteResult.StartGamingDate,
            cteResult.EndGamingDate
	  FROM cteResult
	  ORDER BY cteResult.Rating ASC

	  	

		
	 IF OBJECT_ID('tempdb..#tmpVirtualAgentRolling') IS NOT NULL 
		DROP TABLE #tmpVirtualAgentRolling		

		
	 IF OBJECT_ID('tempdb..#tmpVirtualAgentRollingdtl') IS NOT NULL 
		DROP TABLE #tmpVirtualAgentRollingdtl		
END

GO
