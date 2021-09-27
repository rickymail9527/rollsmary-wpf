SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptMonthlyInterestGoal]
(
	/*
		版面: 月息達標
			
	*/

	@pYearMth			VARCHAR(6)
)
AS

--DECLARE
--	@pYearMth			VARCHAR(6) = '201904'

BEGIN
	SET NOCOUNT ON;

	CREATE TABLE #sTmpAgentLvlList_lv (
		wUpLvlAgentCodeIn varchar(14),
		wAgentCodeIn varchar(14),
		wAgentLevel  INT,
		wShareLevel INT 
	)
	DECLARE @sDate DATETIME2 

	SET @sDate = DATEADD(DAY, - 1, DATEADD(MM,1,LEFT(@pYearMth, 4) + '-' + RIGHT(@pYearMth, 2) + '-01'))	-- if @yearMth = '201608', 2016-08-31
	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@sDate)
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheCapitalTran VARCHAR(1);

	SET @sTable = 'eCapitalTran';
	SET @sDateTime = @sDate;
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheCapitalTran OUTPUT;

	--唔理二線股東 OP#30328
	SELECT wAgentCodeIn 
	INTO #sSpecialAgent
	FROM dbo.mAgent WHERE wAgentCode = 'RR1' AND wType = 'agent'

	------------------------------------------------------------------------------------------------------------------------------------------------------------------
	-- 有月息的Agent 戶口
	;WITH cteAllCapitalTran AS (
		SELECT RowID, wType, wTranType, wStatus, wLastSettleDate, wOrgDate, wRefNo, wCurDateTime, wLinkRefNo, wCurrCode,
		wCompNo, wCageCodeIn, wAmount, wRate, wCustomerRid, wCounter, wAgentCodeIn
		FROM dbo.eCapitalTran AS ect WITH (nolock)
		UNION ALL
		SELECT RowID, wType, wTranType, wStatus, wLastSettleDate, wOrgDate, wRefNo, wCurDateTime, wLinkRefNo, wCurrCode,
		wCompNo, wCageCodeIn, wAmount, wRate, wCustomerRid, wCounter, wAgentCodeIn FROM arch.vwCapitalTran AS vct WITH (nolock) WHERE @sUseArcheCapitalTran = 'Y'
	)
	SELECT 
		RowID, wType, wTranType, wStatus, wLastSettleDate, 
		wOrgDate, wRefNo, wCurDateTime, wLinkRefNo, wCurrCode,
		wCompNo, wCageCodeIn, wAmount, wRate, wCustomerRid, 
		wCounter, wAgentCodeIn 
	INTO #sTmpCapitalList
	FROM cteAllCapitalTran ect
	WHERE ect.wType = 'M'
		AND ect.wTranType = 'CS'
		AND (
			ect.wStatus = 'O'
			OR Convert(DATE, ect.wLastSettleDate) >= @sDate		-- if 31/08/2016 提走, 都有息
			)
		AND (
			Convert(DATE, ect.wOrgDate) <= DATEADD(DAY,-1,@sDate)		-- get 單 up to 30/08/2016
			)
		AND ect.wRefNo NOT IN (SELECT ect2.wRefNo 
								FROM cteAllCapitalTran ect2 WHERE 
									ect2.wType = 'M'
								AND 
									ect2.wTranType = 'CS'
								AND 
									(
									ect.wStatus = 'O'
									OR Convert(DATE, ect.wLastSettleDate) >= @sDate
								)
								AND
									Convert(DATE, ect2.wCurDateTime) >= @sDate
								AND 
									ISNULL(ect2.wLinkRefNo ,'')!=''
								)
		AND (ect.wCurrCode = 'HKD' OR ect.wCurrCode = 'CNY' ) -- only hkd, have cny later but rollex have not handle now 20150928

	
	--------------------------------------------------------------
	;WITH cteCapital AS (
		SELECT stcl.wAgentCodeIn FROM #sTmpCapitalList stcl GROUP BY stcl.wAgentCodeIn
	)
	INSERT INTO #sTmpAgentLvlList_lv
	(
		wUpLvlAgentCodeIn,
		wAgentCodeIn,
		wAgentLevel,
		wShareLevel
	)
	SELECT
		DISTINCT -- 如果上下線都有月息..會出現重覆記錄
		ma.wUpLvlAgentCodeIn, 
		mal.wAgentCodeIn,
		ma.wAgentLevel,
		CASE WHEN cc.wagentCodeIn IN (SELECT cc.wAgentCodeIn FROM #sSpecialAgent) THEN 1 ELSE mal2.wShareLevel END AS wShareLevel
		--mal2.wShareLevel
	FROM dbo.mAgentLevel mal
	INNER JOIN dbo.mAgent ma
		ON mal.wAgentCodeIn = ma.wAgentCodeIn
	INNER JOIN cteCapital cc
		ON mal.wLvlAgentCodeIn = cc.wAgentCodeIn 
	INNER JOIN dbo.mAgentLevel mal2
		ON mal.wAgentCodeIn = mal2.wAgentCodeIn
		AND mal.wAgentCodeIn = mal2.wLvlAgentCodeIn
		AND (
			mal2.wEffectYearMth <= @pYearMth
			AND (
				mal2.wExpireYearMth = ''
				OR mal2.wExpireYearMth >= @pYearMth
				)
			)
	WHERE (
			mal.wEffectYearMth <= @pYearMth
			AND (
				mal.wExpireYearMth = ''
				OR mal.wExpireYearMth >= @pYearMth
				)
			)
		
	------------------------------------------------------------------------------------------------------------------------------------------------------------------
	-- OP#24509 Get Rolling Sum 月息計算業績方法:(澳門+韓國+澳洲+越南+柬埔寨+菲律賓)A數+(菲律賓)B數/2,全部以HKD結算
	-- OP#26186 月息及股東倍數新計法(19年4月起用)
	/*
		1. 如下線月息轉碼不達標, 月息只收0.5%的話, 該下線之轉碼歸上線;
		2. 如下線月息轉碼剛好1:1達標, 月息收1%的話, 該下線之轉碼不歸上線;
		3. 如下線月息轉碼大於1:1超標, 月息收1%的話, 該下線超出1:1 之轉碼歸上線.
	*/

	--SELECT stcl.wAgentCodeIn, SUM(wAmount) AS wMthIntAmt FROM #sTmpCapitalList stcl　 GROUP BY stcl.wAgentCodeIn

	;WITH cteCapital AS (
		SELECT stcl.wAgentCodeIn, SUM(wAmount * cr.wFxRate) AS wMthIntAmt 
		FROM #sTmpCapitalList stcl
		LEFT JOIN dbo.fnGetCurrList('','HKD',@pYearMth,'','') cr 
		ON stcl.wCurrCode = cr.wCurr
		GROUP BY stcl.wAgentCodeIn
	), cteRolling AS (
		SELECT 
		sall.wShareLevel
		,sall.wUpLvlAgentCodeIn
		,sall.wAgentCodeIn
		,sall.wAgentLevel
		,ISNULL(cc.wMthIntAmt,0) AS wMthIntAmt
		,SUM(ISNULL(mabrm.wRollingAPlayHKD + CASE WHEN (mc.wLocationGrp = 'philip02' OR mabrm.wCompNo = 54) THEN mabrm.wRollingBPlayHKD / 2 ELSE 0 END,0)) AS wRolling
		,cast(0 as decimal(22,4)) AS wUpLvRolling
		,cast(0 as decimal(22,4)) AS wDnLvRolling
		,cast(0 as decimal(22,4)) AS wRealRolling
		,cast(0 as decimal(22,4)) AS wDnLvGoalRolling
		FROM #sTmpAgentLvlList_lv sall				
		LEFT JOIN dbo.mAgentBalRollingMonth mabrm
			ON mabrm.wAgentCodeIn = sall.wAgentCodeIn
			AND mabrm.wYearMth = @pYearMth
		LEFT JOIN dbo.mCompany mc
			ON mc.wCompNo = mabrm.wCompNo
		LEFT JOIN cteCapital cc
			ON sall.wAgentCodeIn = cc.wAgentCodeIn
		GROUP BY sall.wShareLevel
		,sall.wUpLvlAgentCodeIn
		,sall.wAgentCodeIn
		,sall.wAgentLevel		
		,ISNULL(cc.wMthIntAmt,0)	
			
	)

	SELECT cr.wShareLevel,
			cr.wUpLvlAgentCodeIn,
            cr.wAgentCodeIn,
            cr.wAgentLevel,
            cr.wMthIntAmt,
            cr.wRolling,
            cr.wUpLvRolling,
			cr.wDnLvRolling,
            cr.wRealRolling,
			cr.wDnLvGoalRolling	
	INTO #sAgentRolling
	FROM cteRolling cr
	ORDER BY cr.wAgentLevel DESC
				
	DECLARE @sLoopEND INT = 1, @sLoopStart INT = 10
	WHILE (@sLoopStart >= @sLoopEND)
	BEGIN
		IF (SELECT COUNT(1) FROM #sAgentRolling WHERE wAgentLevel = @sLoopStart) > 0
		BEGIN
			UPDATE ar SET
			ar.wUpLvRolling = CASE WHEN wRolling + wDnLvRolling >= wMthIntAmt  THEN wRolling + wDnLvRolling - wMthIntAmt ELSE wRolling + wDnLvRolling END
			,ar.wRealRolling = CASE WHEN wRolling + wDnLvRolling >= wMthIntAmt  THEN wMthIntAmt ELSE 0 END
			FROM #sAgentRolling ar 
			WHERE wAgentLevel = @sLoopStart

			IF (SELECT COUNT(1) FROM #sAgentRolling ar WHERE ar.wAgentLevel = @sLoopStart - 1) > 0
			BEGIN
					
				;WITH cteUp AS (
					SELECT * FROM #sAgentRolling ar WHERE ar.wAgentLevel = @sLoopStart - 1	
				), cteDown AS (
					SELECT * FROM #sAgentRolling ar WHERE ar.wAgentLevel = @sLoopStart AND ar.wUpLvRolling > 0
				), cteDownGroup AS (
					SELECT up.wAgentCodeIn
					, SUM(dn.wUpLvRolling) AS wUpLvRolling
					, SUM(dn.wRealRolling + dn.wDnLvGoalRolling) AS wUpLvGoalRolling
					FROM cteUp up
					INNER JOIN cteDown dn
					ON up.wAgentCodeIn = dn.wUpLvlAgentCodeIn
					AND dn.wShareLevel = up.wShareLevel
					GROUP BY up.wAgentCodeIn
				)

				UPDATE up 
				SET up.wDnLvRolling = dn.wUpLvRolling 
				, up.wDnLvGoalRolling = dn.wUpLvGoalRolling
				FROM #sAgentRolling up
				INNER JOIN cteDownGroup dn
				ON up.wAgentCodeIn = dn.wAgentCodeIn

			END
		END
		SET @sLoopStart = @sLoopStart - 1
	END

	--SELECT * FROM #sTmpAgentLvlList_lv 
	--SELECT * FROM #sAgentRolling
	------------------------------------------------------------------------------------------------------------------------------------------------------------------
	

	--Checking
	SELECT 
	ar.wUpLvlAgentCodeIn 
	, uma.wAgentCode AS wUpLvAgentCode
	, uma.wCName AS wUpLvCName
	, uma.wAgentCode_Display AS wUpLvAgentCode_Display
	, ar.wAgentCodeIn AS wAgentCodeIn
	, ma.wAgentCode
	, ma.wCName
	, ma.wAgentCode_Display
	, ar.wRolling + ar.wDnLvRolling AS wTtlRolling
	, ar.wRolling
	, ar.wDnLvRolling
	, ar.wDnLvGoalRolling
	, ar.wMthIntAmt
	, CASE WHEN ar.wRolling + ar.wDnLvRolling > ar.wMthIntAmt THEN 'Y' ELSE 'N' END AS wGoal
	, ar.wShareLevel
	, ar.wAgentLevel
	FROM #sAgentRolling ar
	INNER JOIN dbo.mAgent uma
	ON uma.wAgentCodeIn = ar.wUpLvlAgentCodeIn
	INNER JOIN dbo.mAgent ma
	ON ar.wAgentCodeIn = ma.wAgentCodeIn
	WHERE ar.wMthIntAmt > 0
	ORDER BY uma.wAgentCode, ar.wAgentLevel, ma.wAgentCode


	---------------------------------------------------------------------------------------------------
	
		IF OBJECT_ID('tempdb..#sTmpCapitalList') IS NOT NULL
			DROP TABLE #sTmpCapitalList	
		IF OBJECT_ID('tempdb..#sAgentRolling') IS NOT NULL
			DROP TABLE #sAgentRolling
		IF OBJECT_ID('tempdb..#sTmpAgentLvlList_lv') IS NOT NULL
			DROP TABLE #sTmpAgentLvlList_lv
		IF OBJECT_ID('tempdb..#sSpecialAgent') IS NOT NULL
			DROP TABLE #sSpecialAgent
END












GO
