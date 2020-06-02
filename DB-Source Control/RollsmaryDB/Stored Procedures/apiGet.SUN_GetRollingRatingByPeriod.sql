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

	/*
	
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


	;WITH cteInputAgentGroup AS (
			SELECT wAccountType FROM RollsMary.dbo.mAgent ma
			WHERE ma.wAgentCodeIn=@pAgentCodeIn
	
	), cteGroupA AS (
		SELECT wAgentCodeIn,ma.wStatus FROM RollsMary.dbo.mAgent ma ,cteInputAgentGroup cteiag
		WHERE
		ma.wAccountType IN ('S02','S01','A04','A03','A02','A01'	)	AND
        cteiag.wAccountType IN ('S02','S01','A04','A03','A02','A01'	)
	),
	cteGroupB AS (
		SELECT wAgentCodeIn,ma.wStatus FROM RollsMary.dbo.mAgent ma ,cteInputAgentGroup cteiag
		WHERE
		ma.wAccountType IN ('G06','G05','G04','G03','G02','G01'	)	AND
        cteiag.wAccountType IN ('G06','G05','G04','G03','G02','G01'	)
	),cteGroupATop3Rating AS (
		SELECT TOP 3 ROW_NUMBER() OVER (ORDER BY SUM(mabrd.wRollingAPlayHKD) DESC) Rating, mabrd.wAgentCodeIn ,SUM(mabrd.wRollingAPlayHKD) RollingHKD FROM RollsMary.dbo.mAgentBalRollingDay mabrd
		INNER JOIN cteGroupA cteA ON cteA.wAgentCodeIn = mabrd.wAgentCodeIn
		WHERE mabrd.wDate>=@pStartGamingDate AND mabrd.wDate<=@pEndGamingDate
		GROUP BY mabrd.wAgentCodeIn	
		ORDER BY SUM( mabrd.wRollingAPlayHKD) DESC
	),cteGroupBTop3Rating AS (
		SELECT TOP 3 ROW_NUMBER() OVER (ORDER BY SUM(mabrd.wRollingAPlayHKD) DESC) Rating, mabrd.wAgentCodeIn ,SUM(mabrd.wRollingAPlayHKD) RollingHKD FROM RollsMary.dbo.mAgentBalRollingDay mabrd
		INNER JOIN cteGroupB cteA ON cteA.wAgentCodeIn = mabrd.wAgentCodeIn
		WHERE mabrd.wDate>=@pStartGamingDate AND mabrd.wDate<=@pEndGamingDate
		GROUP BY mabrd.wAgentCodeIn	
		ORDER BY SUM( mabrd.wRollingAPlayHKD) DESC
	),cteTop3Rating AS (
		SELECT * FROM cteGroupATop3Rating
		UNION 
		SELECT * FROM cteGroupBTop3Rating
	),cteResult AS(
	SELECT CAST(ctetop3.Rating AS INT) Rating,
           ctetop3.wAgentCodeIn,
		     ma.wAgentCode,
		   ma.wAgentCode_Display,
           ctetop3.RollingHKD  RollingHKD,
		   'HKD' AS currCode,
		   @pStartGamingDate AS StartGamingDate,
		   @pEndGamingDate AS  EndGamingDate
		   FROM cteTop3Rating ctetop3
		   INNER JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn=ctetop3.wAgentCodeIn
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
            CAST(cteResult.RollingHKD AS int) RollingHKD,
            cteResult.currCode,
            cteResult.StartGamingDate,
            cteResult.EndGamingDate FROM cteResult




END


GO
