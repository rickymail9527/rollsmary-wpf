SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[Finance_GetSubAgentLatestRecords]
(
    @pAgentCodeIn VARCHAR(14),
	@pAppType VARCHAR(20)=''  
	/*
       Finance App
	   4.11 Get Sub Agent Latest Records 下線管理-下線最新記錄

	   EXEC [apiGet].[Finance_GetSubAgentLatestRecords]  '1000010016'
	*/
)
AS

BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	DECLARE @sRtnLst AS TABLE
	 ( 
	    AgentCodeIn VARCHAR(14),
	    CurrCode VARCHAR(3),				-- 貨幣
		Marker NUMERIC(18,4) NOT NULL,		-- 下線貸款
		Rolling NUMERIC(18,4) NOT NULL,     -- 下線轉碼
		Comm NUMERIC(18,4) NOT NULL,        -- 下線收益
		DrinkShare NUMERIC(18,4) NOT NULL, -- 共通積分
		DrinkWynn NUMERIC(18,4) NOT NULL   -- 永利積分
	);

	--FOR DBML 
	 
	  --Select * from @sRtnLst
	  --RETURN
	
	
	----------CREATE TABLE  --------------

	CREATE TABLE #sAgentLevelInfo
	(
		wLevel			INT,
		wAgentCodeIn	VARCHAR(14),
		wAgentLevel		INT,
		wAgentCodeIn_Up	VARCHAR(14), 
		wAgentLevel_Up	INT, 
		wDirectDownLine	INT,
		wTotalDownLine	INT
	)

	CREATE TABLE #sIOU
	(
	   wCurrCode  VARCHAR(3),
	   wIOU NUMERIC(18,4)
	)

	CREATE TABLE #sRoll 
	(
	   wCurrCode  VARCHAR(3), 
	   wRoll NUMERIC(18,4)
	)

	CREATE TABLE #sCommDrink(
	   wCurrCode  VARCHAR(3),
	   wComm NUMERIC(18,4),
	   wDrinkShare NUMERIC(18,4),
	   wDrinkWynn NUMERIC(18,4)
	)

	CREATE TABLE #sCurrLst (
	   CurrCode	   VARCHAR(3)
    );
	----------CREATE TABLE END --------------
	DECLARE @sAgentCodeIn varchar(14),
	        @sAgentCode NVARCHAR(20) ,
			@sType VARCHAR(10),
	        @sYearMth VARCHAR(6),
			@sCutOffDate DATETIME = CONVERT(DATE, GETDATE());

    -- Get YearMth
	SELECT @sYearMth = MAX(msp.wYear + msp.wMonth)
	FROM Rollsmary.dbo.mSettlePeriod msp
	WHERE GETDATE() BETWEEN msp.wStartDateTime AND msp.wEndDateTime

	IF @sYearMth IS NULL
	BEGIN
		SET @sYearMth = CONVERT(VARCHAR(4), YEAR(@sCutOffDate)) + RIGHT('0' + CAST(MONTH(@sCutOffDate) AS VARCHAR(2)), 2);
	END

	INSERT INTO #sCurrLst(CurrCode) 
	SELECT mc.wCurrCode
	FROM Rollsmary.dbo.mCurrency mc
	GROUP BY mc.wCurrCode
	---------------------------------------------------------------
	SET @sAgentCodeIn = @pAgentCodeIn;

	SELECT  @sAgentCode =  ma.wAgentCode, 
	     @sType = ma.wType 
	FROM Rollsmary.dbo.mAgent ma WITH (NOLOCK) 
	WHERE ma.wAgentCodeIn = @pAgentCodeIn

	IF (@sType != 'AGENT') BEGIN
		SELECT @sAgentCodeIn = wAgentCodeIn 
		FROM Rollsmary.dbo.mAgent ma WITH (NOLOCK) 
		WHERE ma.wAgentCode = @sAgentCode AND ma.wType = 'AGENT' AND ma.wStatus = 'A'
	 END

 	--下線戶口
	SELECT *
	INTO #sSubAgentCodeIn
	FROM Rollsmary.dbo.mAgentLevel mal
	WHERE mal.wLvlAgentCodeIn = @sAgentCodeIn AND
		  (
			mal.wEffectYearMth <= @sYearMth AND
            (mal.wExpireYearMth ='' OR mal.wExpireYearMth >= @sYearMth)
		  ) AND
		  (mal.wAgentCodeIn <> @sAgentCodeIn)

	--下線貸款(拿總數)
	;WITH cteIOU AS (
		SELECT 
			e.wCurrCode,
			SUM(ISNULL(e.wAmount, 0) - ISNULL(e.wTotSetAmt, 0)) AS wIOU
		FROM Rollsmary.dbo.eIOUTran e WITH (NOLOCK)
		INNER JOIN #sSubAgentCodeIn sab ON sab.wAgentCodeIn = e.wAgentCodeIn
		WHERE e.wTranType IN ('SO', 'IO', 'CIO') AND
				CONVERT(DATE, ISNULL(e.wCheckOutDateTime, e.wCurDateTime)) <= @sCutOffDate AND
				(
				( 
					e.wStatus = 'O' OR
					CONVERT(DATE, e.wLastSettleDate) > @sCutOffDate
				)
				) 
		GROUP BY sab.wLvlAgentCodeIn,e.wCurrCode

		UNION ALL 

		SELECT
			e.wCurrCode,
			SUM(ISNULL(e.wAmount, 0) - ISNULL(e.wTotSetAmt, 0) ) AS wIOU
		FROM Rollsmary.dbo.eSpecialIOUTran e WITH (NOLOCK)
		INNER JOIN #sSubAgentCodeIn sab ON sab.wAgentCodeIn = e.wAgentCodeIn
		WHERE e.wTranType IN ('SO', 'IO', 'CIO') AND
				e.wType IN ('Y', 'F') AND
				CONVERT(DATE, ISNULL(e.wCheckOutDateTime, e.wCurDateTime)) <= @sCutOffDate AND
				(
				(   
					e.wStatus = 'O' OR
					CONVERT(DATE, e.wLastSettleDate) > @sCutOffDate
				)
				)
		GROUP BY e.wCurrCode
	)
	INSERT INTO #sIOU (wCurrCode,wIOU)
	SELECT ci.wCurrCode, ci.wIOU 
	FROM cteIOU ci

	--下線轉碼(只拿本月)
	;WITH cteAgentBalRollingMonth AS(
		SELECT mabrm.wCurrCode, SUM(mabrm.wRollingAPlay + mabrm.wRollingBPlay) AS wRoll
		FROM Rollsmary.dbo.mAgentBalRollingMonth mabrm
		INNER JOIN #sSubAgentCodeIn ssa ON ssa.wAgentCodeIn = mabrm.wAgentCodeIn
		WHERE mabrm.wYearMth = @sYearMth
		GROUP BY mabrm.wCurrCode
	)
	INSERT INTO #sRoll
	(
	    wCurrCode,
	    wRoll
	)
	SELECT cabrm.wCurrCode,
		   cabrm.wRoll
	FROM cteAgentBalRollingMonth cabrm

	--下線收益 共通積分 永利積分(只拿本月)
	CREATE TABLE #sLocalCommRtnList
	(	
		wSeqNo INT,
		wCompNo INT,
		wCompCName NVARCHAR(30),
		wAgentCode NVARCHAR(20),
    	wAgentCodeIn VARCHAR(14),
		wAgentCName NVARCHAR(30),
		wLvlAgentCode VARCHAR(14),
		wLvlAgentCodeIn VARCHAR(14),
		wLvlAgentCName NVARCHAR(30),
		wOrgCurrCode VARCHAR(6),
		wRolling NUMERIC(22,4) DEFAULT 0,
		wComm NUMERIC(18,4) DEFAULT 0,
		wDrinkShare NUMERIC(18,4) DEFAULT 0,
		wDrinkNonShare NUMERIC(18,4) DEFAULT 0,
		wType NVARCHAR(2)
	);

	INSERT INTO #sLocalCommRtnList (wSeqNo,	wCompNo, wCompCName, wAgentCode, wAgentCodeIn, wAgentCName,	wLvlAgentCode,
									wLvlAgentCodeIn, wLvlAgentCName, wOrgCurrCode, wRolling, wComm, wDrinkShare, wDrinkNonShare, wType)
	EXEC Rollsmary.spq.GetAgentCommDrinkDtl_AgentLine 0, @sYearMth, @sAgentCodeIn, '', '', '', '', ''

	INSERT INTO #sCommDrink (wCurrCode, wComm , wDrinkShare ,wDrinkWynn)	
	SELECT 
	   lc.wOrgCurrCode,
	   SUM(ISNULL(lc.wComm,0)) AS wComm,
	   SUM(ISNULL(lc.wDrinkShare,0)) AS wDrinkShare,
	   SUM(ISNULL(lc.wDrinkNonShare,0)) AS wDrinkWynn
	FROM #sSubAgentCodeIn  sba 
	INNER JOIN #sLocalCommRtnList lc ON sba.wAgentCodeIn = lc.wAgentCodeIn 
	GROUP BY lc.wOrgCurrCode
    
	INSERT INTO @sRtnLst ( AgentCodeIn,CurrCode,Marker,Rolling,Comm,DrinkShare,DrinkWynn )
	SELECT 
	   @sAgentCodeIn AS AgentCodeIn,
	   cl.CurrCode,
	   ISNULL(i.wIOU,0) AS Marker,
	   ISNULL(r.wRoll,0) AS Rolling,
	   ISNULL(cd.wComm,0) AS Comm,
	   ISNULL(cd.wDrinkShare,0) AS DrinkShare,
	   ISNULL(cd.wDrinkWynn,0) AS DrinkWynn
	FROM #sCurrLst cl 
	LEFT JOIN #sIOU i ON i.wCurrCode = cl.CurrCode 
	LEFT JOIN #sRoll r ON r.wCurrCode = cl.CurrCode
	LEFT JOIN #sCommDrink cd ON cd.wCurrCode = cl.CurrCode
	WHERE ISNULL(i.wIOU,0) + ISNULL(r.wRoll,0)+ISNULL(cd.wComm,0)+ISNULL(cd.wDrinkShare,0)+ISNULL(cd.wDrinkWynn,0) > 0
 
    SELECT * FROM @sRtnLst

	IF OBJECT_ID('tempdb..#sSubAgentCodeIn') IS NOT NULL
		DROP TABLE #sSubAgentCodeIn
	IF OBJECT_ID('tempdb..#sIOU') IS NOT NULL
		DROP TABLE #sIOU
	IF OBJECT_ID('tempdb..#sRoll') IS NOT NULL
		DROP TABLE #sRoll
	IF OBJECT_ID('tempdb..#sCommDrink') IS NOT NULL
		DROP TABLE #sCommDrink
	IF OBJECT_ID('tempdb..#sLocalCommRtnList') IS NOT NULL
		DROP TABLE #sLocalCommRtnList
	IF OBJECT_ID('tempdb..#sCurrLst') IS NOT NULL
		DROP TABLE #sCurrLst
END
GO
