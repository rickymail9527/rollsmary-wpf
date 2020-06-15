SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/****** Script for SelectTopNRows command from SSMS  ******/
CREATE PROCEDURE  [apiGet].[SUN_GetRollingRatingByPeriod]
(	
	@pAgentCodeIn		VARCHAR(14)='1000010079',
	@pStartGamingDate  DATE='2019/10/03',
	@pEndGamingDate   DATE='2019/12/07'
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

	DECLARE @sStartDateWeek1 DATE= '0001-01-01'

	CREATE TABLE #tmpVirtualAgentRolling  (
		wAgentCode_Old  NVARCHAR(20),
		wAgentCode NVARCHAR(20),
        wAgentCodeIn VARCHAR(14),
        wAgentCode_Display NVARCHAR(30),
		wDate DATE,
		wRollingAPlayHKD NUMERIC(22,4),
		wAgentGrp   VARCHAR(1)
	)
 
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

END

GO
