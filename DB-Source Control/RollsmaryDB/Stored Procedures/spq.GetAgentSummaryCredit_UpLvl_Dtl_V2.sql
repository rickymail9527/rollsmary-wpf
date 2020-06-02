SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [spq].[GetAgentSummaryCredit_UpLvl_Dtl_V2] (
	

	--EXEC [spq].[GetAgentSummaryCredit_UpLvl_Dtl_V2] '1000010180','Y'
	/*
		版面:查數易,唱M POPUP
		2020-06-01_15:35:23  OP#38394, OP#38832 HIDE前外團櫃只是外線館的外線記錄,不是全部場館的,要加上外線團的判斷
		(因爲User只是要求list的位置 不Show， 所以UI上對應的單號， 如果是中eIOUTran 外線團特定的範圍， 則不Show)
	*/

	@pAgentCodeIn VARCHAR(14),
	@pIsUpAgent CHAR(1) = 'N',
	@pType VARCHAR(5) = 'ALL',			--ALL | SO | IOU | CH | F | Y
	@pMode	VARCHAR(5) = 'ALL'			--ALL | OD = Overdue | N = Normal | NS = Not Settle | STORE | L = Loan | OD_L = Overdue Loan | N_L = Normal Loan | H_M = Marker Hold Comm
	)
AS
BEGIN
	SET NOCOUNT ON
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

    --SET FMTONLY OFF

	--For DBML
	--DECLARE @ResultData TABLE
	--(
	--	wAgentCodeIn VARCHAR(14)
	--	,wAgentCode NVARCHAR(40)
	--	,wAgentCode_Display NVARCHAR(60)
	--	,wAgentCName NVARCHAR(60)
	--	,wAgentLevel INT
	--	,wSite NVARCHAR(15)
	--	,wCompCName NVARCHAR(60)
	--	,wCageCName NVARCHAR(60)
	--	,wRefNo VARCHAR(15)
	--	,wRefRID BIGINT

	--	,wMType VARCHAR(5)
	--	,wRollSource VARCHAR(15)

	--	,wCurDateTime DATETIME2
	--	,wCheckOutDateTime DATETIME2

	--	,wBorrower NVARCHAR(60)
	--	,wRemark NVARCHAR(3000)
	--	,wSysRemark NVARCHAR(3000)

	--	,wCreditDay INT
	--	,wDaysPassed INT
	--	,wDaysLeft INT
	--	,wUpdBy NVARCHAR(60)
	--	,wIOUType VARCHAR(5)
		
	--	,wAmount NUMERIC(18,4)
	--	,wOutstanding NUMERIC(18,4)

	--	,wHoldIOUAmount NUMERIC(18,4)
	--	,wHoldIOUOutstanding NUMERIC(18,4)
	--  ,wHoldIOUAmountDiff NUMERIC(18,4)
	--	,wHoldIOUOutstandingDiff NUMERIC(18,4)
	--)

	--SELECT * FROM @ResultData
	--RETURN

	DECLARE @pMarkerHoldComm CHAR(1) = 'N'

	IF	@pMode = 'H_M'
	BEGIN
		SET @pMarkerHoldComm = 'Y'
		SET @pMode = 'ALL'
	END 
	
	--Get Currency Rate------------------------------------------------------
	CREATE TABLE #tmpCurrRate
	(
		wCurrCode VARCHAR(3)
		,wCName NVARCHAR(30)
		,wEName VARCHAR(30)
		,wFxRate DECIMAL(18,6)
		,wFxRateDivide DECIMAL(18,6)
		,wFxRate_Mth DECIMAL(18,6)
		,wFxRateDivide_Mth DECIMAL(18,6)
		,wToCurrCode VARCHAR(3)
		,wCurrCodeAvailable CHAR(1)
	)

	INSERT INTO #tmpCurrRate        
	exec spq.GetCurrList 'HKD', '', '', ''

	---------------------------------------------------------------------------------------------------------------------
	--Get Agent 
	CREATE TABLE #tmpAgentLvl(
		wAgentCodeIn VARCHAR(14)
		,wAgentLevel INT
		,wUpLvlAgentCodeIn VARCHAR(14)
	)
	CREATE INDEX tmpAgentLvl_idx ON #tmpAgentLvl (wAgentCodeIn ASC,wAgentLevel ASC)

	INSERT INTO #tmpAgentLvl
	SELECT lv.wAgentCodeIn, ag.wAgentLevel, ag.wUpLvlAgentCodeIn
	FROM dbo.mAgentLevel lv
	INNER JOIN dbo.mAgent ag
	ON lv.wAgentCodeIn = ag.wAgentCodeIn
	WHERE lv.wLvlAgentCodeIn = @pAgentCodeIn 
	AND (@pIsUpAgent = 'Y' OR lv.wAgentCodeIn = @pAgentCodeIn)
	AND lv.wExpireYearMth = ''
	
	---------------------------------------------------------------------------------------------------------------------

	--Get AgentIOU with Convert to HKD
	CREATE TABLE #tmpAgentIOU(
		wAgentCodeIn VARCHAR(14)
		,wAgentLevel INT	
		,wCompNo INT
		,wCageCodeIn VARCHAR(14)
		,wRefNo	VARCHAR(15)
		,wRefRID BIGINT
		,wCreditDay INT
		,wMType VARCHAR(5)
		,wRollSource VARCHAR(15)

		,wHoldIOUAmount NUMERIC(18,4)
		,wHoldIOUOutstanding NUMERIC(18,4)

		,wAmount NUMERIC(18,4)	
		,wOutstanding NUMERIC(18,4)	
		,wOutstanding_N NUMERIC(18,4)	
		,wOutstanding_OD NUMERIC(18,4)

		,wOutStanding_loan NUMERIC(18,4)
		,wOutStanding_N_loan NUMERIC(18,4)
		,wOutStanding_OD_loan NUMERIC(18,4)
		,wOutStanding_Store NUMERIC(18,4)
		,wOutStanding_NSettle NUMERIC(18,4)

	)
	CREATE INDEX tmpAgentIOU_idx ON #tmpAgentIOU (wAgentCodeIn ASC,wAgentLevel ASC, wMType ASC, wRollSource ASC)

	--OP#38394 外線團
	SELECT RowID,wCompNo,wLineGrp,wEffectYearMth,wExpireYearMth
	INTO #sCompanyLineGrp
	FROM dbo.mCompanyLineGrp AS mclg 
	WHERE mclg.wLineGrp <> '' AND mclg.wHaveCounter = 1 and wLineGrp in('R',N'外OW','F') and wExpireYearMth <> ''
	ORDER BY wLineGrp DESC,mclg.wExpireYearMth DESC;

	--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
	--Cal 凍柴

	;WITH cteAllIOUTran AS (
		  SELECT RowID, wGuid, wMaxIOUHoldAmt, wAmount, wTotSetAmt, wAgentCodeIn, wTranType, wRefNo, wStatus 
		  FROM dbo.eIOUTran AS eit WITH ( NOLOCK )
		  UNION ALL
		  SELECT RowID, wGuid, wMaxIOUHoldAmt, wAmount, wTotSetAmt, wAgentCodeIn, wTranType, wRefNo, wStatus  
		  FROM arch.vwIOUTran AS vit WITH ( NOLOCK )
	),
	cteMaxIOUHold_u AS (
		SELECT 
		ROW_NUMBER() OVER (ORDER BY u.wGuid) AS tmpID
		,al.wAgentCodeIn
		,u.wGuid AS wGuid
		,SUM(u.wMaxIOUHoldAmt) AS wMaxIOUHoldAmt
		,SUM(u.wAmount) AS wTTLAmount
		,SUM(u.wTotSetAmt) AS wTTLTotSetAmt
		,CASE WHEN SUM(u.wMaxIOUHoldAmt) <= SUM(u.wAmount-u.wTotSetAmt) THEN SUM(u.wMaxIOUHoldAmt) ELSE SUM(u.wAmount-u.wTotSetAmt) END AS wOutStandingHoldAmt
		FROM #tmpAgentLvl al
		LEFT JOIN cteAllIOUTran u
		ON al.wAgentCodeIn = u.wAgentCodeIn
		AND RIGHT(u.wTranType,1) = 'O'
		GROUP BY al.wAgentCodeIn,u.wGuid
		HAVING SUM(u.wMaxIOUHoldAmt) > 0
		AND SUM(u.wAmount-u.wTotSetAmt) > 0

	), cteMaxIOUHold AS (
	
		SELECT * FROM cteMaxIOUHold_u

		UNION

		SELECT 
		ROW_NUMBER() OVER (ORDER BY u.wGuid) + (SELECT COUNT(*) FROM cteMaxIOUHold_u) AS tmpID
		,al.wAgentCodeIn
		,u.wGuid AS wGuid
		,SUM(u.wMaxIOUHoldAmt) AS wMaxIOUHoldAmt
		,SUM(u.wAmount) AS wTTLAmount
		,SUM(u.wTotSetAmt) AS wTTLTotSetAmt
		,CASE WHEN SUM(u.wMaxIOUHoldAmt) <= SUM(u.wAmount-u.wTotSetAmt) THEN SUM(u.wMaxIOUHoldAmt) ELSE SUM(u.wAmount-u.wTotSetAmt) END AS wOutStandingHoldAmt
		FROM #tmpAgentLvl al
		LEFT JOIN dbo.eSpecialIOUTran u
		ON al.wAgentCodeIn = u.wAgentCodeIn
		AND RIGHT(u.wTranType,1) = 'O'
		GROUP BY al.wAgentCodeIn,u.wGuid
		HAVING SUM(u.wMaxIOUHoldAmt) > 0
		AND SUM(u.wAmount-u.wTotSetAmt) > 0
	)


	SELECT 
		mih.*,
		ISNULL(u.wRefNo, spu.wRefNo) AS wRefNo,
		ISNULL(u.RowID, spu.RowID) AS RowID,
		ISNULL(u.wAmount, spu.wAmount) AS wAmount,
		ISNULL(u.wTotSetAmt, u.wTotSetAmt) AS wTotSetAmt,
		ISNULL(u.wMaxIOUHoldAmt, spu.wMaxIOUHoldAmt) AS wIOUHoldAmt,
		0 AS wRealMaxIOUHoldAmt
	INTO #tmpMaxIOUHold
	FROM cteMaxIOUHold mih
	LEFT JOIN cteAllIOUTran u
	ON mih.wAgentCodeIn = u.wAgentCodeIn
	AND mih.wGuid = u.wGuid
	AND u.wStatus = 'O'
	LEFT JOIN dbo.eSpecialIOUTran spu
	ON mih.wAgentCodeIn = spu.wAgentCodeIn
	AND mih.wGuid = spu.wGuid 
	AND spu.wStatus = 'O'

	DECLARE @sLoopIndex INT = 1 ,
			@sLoopCount INT = (SELECT ISNULL(MAX(tmpID),0) FROM #tmpMaxIOUHold),
			@stmpOutStandingHoldAmt DECIMAL(18,6),@stmpOutStandingHoldAmt_Org DECIMAL(18,6)

	WHILE	@sLoopIndex <= @sLoopCount
	BEGIN
		SELECT TOP 1 @stmpOutStandingHoldAmt = tmih.wOutStandingHoldAmt,
		@stmpOutStandingHoldAmt_Org = tmih.wOutStandingHoldAmt 
		FROM #tmpMaxIOUHold tmih WHERE tmih.tmpID = @sLoopIndex
	
		;WITH cteOrder AS (
			SELECT TOP 10000 *
			FROM #tmpMaxIOUHold tmih WHERE tmih.tmpID = @sLoopIndex ORDER BY tmih.wTotSetAmt 
		)

		UPDATE tmih SET 
		tmih.wRealMaxIOUHoldAmt = @stmpOutStandingHoldAmt_Org - @stmpOutStandingHoldAmt 
		,@stmpOutStandingHoldAmt_Org = CASE WHEN @stmpOutStandingHoldAmt_Org != @stmpOutStandingHoldAmt THEN @stmpOutStandingHoldAmt ELSE @stmpOutStandingHoldAmt_Org END
		,@stmpOutStandingHoldAmt = CASE WHEN  @stmpOutStandingHoldAmt - tmih.wIOUHoldAmt < 0 THEN 0 ELSE @stmpOutStandingHoldAmt - tmih.wIOUHoldAmt END 
		FROM cteOrder tmih

		IF	(@stmpOutStandingHoldAmt > 0 )
		BEGIN
			;WITH cteOrder AS (
				SELECT TOP 1 *
				FROM #tmpMaxIOUHold tmih WHERE tmih.tmpID = @sLoopIndex ORDER BY tmih.wRefNo desc 
			)

			UPDATE tmih SET 
			tmih.wRealMaxIOUHoldAmt = tmih.wRealMaxIOUHoldAmt + @stmpOutStandingHoldAmt 
			FROM cteOrder tmih
		END

		SET @sLoopIndex = @sLoopIndex + 1
	END

	--SELECT * FROM #tmpMaxIOUHold
	
	--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

	--Convert TranType to IOUSource when IOUSource is null or empty
	;WITH cteAllIOUTran AS (
		  SELECT RowID, wRefNo, wMaxIOUHoldAmt FROM dbo.eIOUTran AS eit WITH ( NOLOCK )
		  UNION ALL
		  SELECT RowID, wRefNo, wMaxIOUHoldAmt FROM arch.vwIOUTran AS vit WITH ( NOLOCK )
	),
	cte_AgentIOU AS (
		SELECT 
		al.wAgentCodeIn
		,iou.wRefNo
		,iou.wCurDateTime
		,iou.wCheckOutDateTime
		,iou.wCurrCode
		,iou.wFxRate
		,iou.wAmount
		,iou.wAmountHKD
		,iou.wTotSetAmt
		,iou.wTotSetAmtHKD
		,iou.wOutstanding
		,iou.wOutstandingHKD
		,0 AS wHoldIOUAmount
		,0 AS wHoldIOUOutstanding
		,iou.wMType
		,iou.wTranType
		,iou.wOverdue
		,iou.wBadDebt
		,iou.wRefRID
		,iou.wLastSettleDt
		,iou.wCreditDay
		,iou.wPenaltyRate
		,iou.wCompNo
		,iou.wCageCodeIn
		,iou.wFreezeAmt
		,iou.wFreezeAmtHKD
		,CASE WHEN ISNULL(iou.wRollSource,'') = '' THEN 
		 CASE 
			WHEN iou.wTranType = 'SO' THEN 'CAPITAL'
			WHEN iou.wTranType = 'IO' THEN 'IOU'
			WHEN iou.wTranType = 'CIO' THEN 'CIO'
		 END
		 WHEN iou.wRollSource IN ('CAPITAL','CAPITAL_M','CREDIT','HOLD_COMM','HOLD_STORE','MTHINT','MTHINT_M') THEN 'CAPITAL' 
		 ELSE iou.wRollSource END AS wRollSource
		,iou.wRateType 
		,CASE WHEN iou.wCheckOutDateTime IS NULL THEN 'N' ELSE 'Y' END AS wIsSettle
		FROM #tmpAgentLvl al
		INNER JOIN dbo.mAgentIOU iou
		ON al.wAgentCodeIn = iou.wAgentCodeIn
		AND 
		((@pMarkerHoldComm = 'N' AND iou.wRollSource NOT IN ('HOLD_COMM','HOLD_STORE')) 
		OR (@pMarkerHoldComm = 'Y' AND iou.wRollSource = 'HOLD_COMM'))
		LEFT JOIN cteAllIOUTran u
		ON iou.wRefNo = u.wRefNo
		AND iou.wRefRID = u.RowID
		LEFT JOIN dbo.eSpecialIOUTran spu
		ON iou.wRefNo = spu.wRefNo
		AND iou.wRefRID = spu.RowID		
		WHERE ISNULL(u.wMaxIOUHoldAmt,spu.wMaxIOUHoldAmt) = 0

		UNION
				
		SELECT 
		al.wAgentCodeIn
		,iou.wRefNo
		,iou.wCurDateTime
		,iou.wCheckOutDateTime
		,iou.wCurrCode
		,iou.wFxRate
		,iou.wAmount
		,iou.wAmountHKD
		,iou.wTotSetAmt
		,iou.wTotSetAmtHKD
		,iou.wOutstanding
		,iou.wOutstandingHKD

		,mh.wIOUHoldAmt AS wOutstanding
		,mh.wRealMaxIOUHoldAmt AS wHoldIOUOutstanding

		--,CASE WHEN iou.wAmount > 0 AND (iou.wAmount - iou.wTotSetAmt) >= ISNULL(u.wMaxIOUHoldAmt,spu.wMaxIOUHoldAmt) THEN ISNULL(u.wMaxIOUHoldAmt,spu.wMaxIOUHoldAmt) 
		--	WHEN iou.wAmount > 0 THEN (iou.wAmount - iou.wTotSetAmt) ELSE 0 END  AS wHoldIOUAmount
		--,CASE WHEN iou.wAmount > 0 AND (iou.wAmount - iou.wTotSetAmt) >= ISNULL(u.wMaxIOUHoldAmt,spu.wMaxIOUHoldAmt) THEN ISNULL(u.wMaxIOUHoldAmt,spu.wMaxIOUHoldAmt) * iou.wFxRate
		--	WHEN iou.wAmount > 0 THEN (iou.wAmountHKD - iou.wTotSetAmtHKD) ELSE 0 END  AS wHoldIOUOutstanding

		--,CASE WHEN iou.wAmount > 0 THEN ISNULL(u.wMaxIOUHoldAmt,spu.wMaxIOUHoldAmt) * ((iou.wAmount - iou.wTotSetAmt) / iou.wAmount) ELSE 0 END  AS wHoldIOUAmount
		--,CASE WHEN iou.wAmount > 0 THEN ISNULL(u.wMaxIOUHoldAmt,spu.wMaxIOUHoldAmt) * ((iou.wAmountHKD - iou.wTotSetAmtHKD) / iou.wAmountHKD) ELSE 0 END  AS wHoldIOUOutstanding
		,iou.wMType
		,iou.wTranType
		,iou.wOverdue
		,iou.wBadDebt
		,iou.wRefRID
		,iou.wLastSettleDt
		,iou.wCreditDay
		,iou.wPenaltyRate
		,iou.wCompNo
		,iou.wCageCodeIn
		,iou.wFreezeAmt
		,iou.wFreezeAmtHKD
		,CASE WHEN ISNULL(iou.wRollSource,'') = '' THEN 
		 CASE 
			WHEN iou.wTranType = 'SO' THEN 'CAPITAL'
			WHEN iou.wTranType = 'IO' THEN 'IOU'
			WHEN iou.wTranType = 'CIO' THEN 'CIO'
		 END
		 WHEN iou.wRollSource IN ('CAPITAL','CAPITAL_M','CREDIT','HOLD_COMM','HOLD_STORE','MTHINT','MTHINT_M') THEN 'CAPITAL' 
		 ELSE iou.wRollSource END AS wRollSource
		,iou.wRateType 
		,CASE WHEN iou.wCheckOutDateTime IS NULL THEN 'N' ELSE 'Y' END AS wIsSettle
		FROM #tmpAgentLvl al
		INNER JOIN dbo.mAgentIOU iou
		ON al.wAgentCodeIn = iou.wAgentCodeIn
		AND ((@pMarkerHoldComm = 'N') OR (@pMarkerHoldComm = 'Y' AND iou.wRollSource = 'HOLD_COMM'))
		INNER JOIN #tmpMaxIOUHold mh
		ON iou.wRefNo = mh.wRefNo
		AND iou.wRefRID = mh.RowID


		UNION

		SELECT 
		al.wAgentCodeIn
		,iou.wRefNo
		,iou.wCurDateTime
		,iou.wCheckOutDateTime
		,iou.wCurrCode
		,iou.wFxRate
		,iou.wAmount
		,iou.wAmountHKD
		,iou.wTotSetAmt
		,iou.wTotSetAmtHKD
		,iou.wAmount AS wOutstanding
		,iou.wAmountHKD AS wOutstandingHKD
		,0 AS wHoldIOUAmount
		,0 AS wHoldIOUOutstanding
		,iou.wType AS wMType
		,iou.wTranType
		,'N' AS wOverdue
		,iou.wBadDebt
		,iou.RowID AS wRefRID
		,iou.wLastSettleDate AS wLastSettleDt
		,iou.wCreditDay
		,iou.wPenaltyRate
		,iou.wCompNo
		,iou.wCageCodeIn
		,0 AS wFreezeAmt
		,0 AS wFreezeAmtHKD
		,CASE WHEN ISNULL(iou.wRollSource,'') = '' THEN 
		 CASE 
			WHEN iou.wTranType = 'SO' THEN 'CAPITAL'
			WHEN iou.wTranType = 'IO' THEN 'IOU'
			WHEN iou.wTranType = 'CIO' THEN 'CIO'
		 END
		 WHEN iou.wRollSource IN ('CAPITAL','CAPITAL_M','CREDIT','HOLD_COMM','HOLD_STORE','MTHINT','MTHINT_M') THEN 'CAPITAL' 
		 ELSE iou.wRollSource END AS wRollSource
		,iou.wRateType 
		,CASE WHEN iou.wCheckOutDateTime IS NULL THEN 'N' ELSE 'Y' END AS wIsSettle
		FROM dbo.eSpecialIOUTran iou
		INNER JOIN #tmpAgentLvl al
		on iou.wAgentCodeIn = al.wAgentCodeIn
		WHERE iou.wStatus = 'O'
		AND iou.wTranType IN ('CWO','TSO')		
		AND @pType = 'Y'
		AND ((@pMarkerHoldComm = 'N') OR (@pMarkerHoldComm = 'Y' AND iou.wRollSource = 'HOLD_COMM'))
	)
		
	INSERT INTO #tmpAgentIOU
	SELECT al.wAgentCodeIn
	,al.wAgentLevel
	,iou.wCompNo
	,iou.wCageCodeIn
	,iou.wRefNo
	,iou.wRefRID
	,iou.wCreditDay
	,iou.wMType
	,iou.wRollSource

	,SUM(iou.wHoldIOUAmount * CASE WHEN iou.wRateType = 'D' THEN (1/curr.wFxRate) ELSE iou.wFxRate END) AS wHoldIOUAmount
	,SUM(iou.wHoldIOUOutstanding * CASE WHEN iou.wRateType = 'D' THEN (1/curr.wFxRate) ELSE iou.wFxRate END) AS wHoldIOUOutstanding

	,SUM(iou.wAmount * CASE WHEN iou.wRateType = 'D' THEN (1/curr.wFxRate) ELSE iou.wFxRate END) AS wAmount
	,SUM(iou.wOutstanding * CASE WHEN iou.wRateType = 'D' THEN (1/curr.wFxRate) ELSE iou.wFxRate END) AS wOutstanding

	,SUM(iou.wOutstanding 
	* CASE WHEN iou.wOverdue = 'N' THEN 1 ELSE 0 END 
	* CASE WHEN iou.wRateType = 'D' THEN (1/curr.wFxRate) ELSE iou.wFxRate END) AS wOutstanding_N
	
	,SUM(iou.wOutstanding 
	* CASE WHEN iou.wOverdue = 'Y' THEN 1 ELSE 0 END 
	* CASE WHEN iou.wRateType = 'D' THEN (1/curr.wFxRate) ELSE iou.wFxRate END) AS wOutstanding_OD

	,SUM(iou.wOutstanding 
	* CASE WHEN iou.wRateType = 'D' THEN (1/curr.wFxRate) ELSE iou.wFxRate END
	* CASE WHEN iou.wIsSettle = 'Y' THEN 1 ELSE 0 END
	* CASE WHEN iou.wTranType NOT IN ('CWO','TSO') THEN 1 ELSE 0 END) AS wOutstanding_loan
	,SUM(iou.wOutstanding 
	* CASE WHEN iou.wOverdue = 'N' THEN 1 ELSE 0 END 
	* CASE WHEN iou.wRateType = 'D' THEN (1/curr.wFxRate) ELSE iou.wFxRate END
	* CASE WHEN iou.wIsSettle = 'Y' THEN 1 ELSE 0 END
	* CASE WHEN iou.wTranType NOT IN ('CWO','TSO') THEN 1 ELSE 0 END) AS wOutStanding_N_loan
	,SUM(iou.wOutstanding 
	* CASE WHEN iou.wOverdue = 'Y' THEN 1 ELSE 0 END 
	* CASE WHEN iou.wRateType = 'D' THEN (1/curr.wFxRate) ELSE iou.wFxRate END
	* CASE WHEN iou.wTranType NOT IN ('CWO','TSO') THEN 1 ELSE 0 END) AS wOutstanding_OD_loan
	,SUM(iou.wOutstanding 
	* CASE WHEN iou.wRateType = 'D' THEN (1/curr.wFxRate) ELSE iou.wFxRate END
	* CASE WHEN iou.wIsSettle = 'Y' THEN 1 ELSE 0 END
	* CASE WHEN iou.wTranType in ('CWO','TSO') THEN 1 ELSE 0 END) AS wOutstanding_Store
	,SUM(iou.wOutstanding 
	* CASE WHEN iou.wRateType = 'D' THEN (1/curr.wFxRate) ELSE iou.wFxRate END
	* CASE WHEN iou.wIsSettle = 'N' THEN 1 ELSE 0 END
	* CASE WHEN iou.wTranType NOT in ('CWO','TSO') THEN 1 ELSE 0 END) AS wOutStanding_NSettle
	
	FROM #tmpAgentLvl al
	INNER JOIN cte_AgentIOU iou 
	ON al.wAgentCodeIn = iou.wAgentCodeIn
	--AND iou.wCheckOutDateTime IS NOT NULL 
	LEFT JOIN #tmpCurrRate curr
	ON curr.wCurrCode = 'HKD' 
	AND curr.wToCurrCode = iou.wCurrCode
	
	GROUP BY 
	al.wAgentCodeIn
	,al.wAgentLevel
	,iou.wCompNo
	,iou.wCageCodeIn
	,iou.wRefNo
	,iou.wRefRID
	,iou.wCreditDay
	,iou.wMType
	,iou.wRollSource

	--2020-06-01_15:35:23  OP#38394, OP#38832 因爲User只是要求list的位置 不Show， 所以UI上對應的單號， 如果是中eIOUTran 外線團特定的範圍， 則不Show
	;WITH cteAllIOUTran AS (
		  SELECT RowID, wCurDateTime, wCheckOutDateTime, wRemark, wSysRemark, wRefNo, wCustomerRid, wUpdBy, wAgentCodeIn, wCompNo, wPeriodCodeIn
		  FROM dbo.eIOUTran AS eit WITH ( NOLOCK )
		  UNION ALL
		  SELECT RowID, wCurDateTime, wCheckOutDateTime, wRemark, wSysRemark, wRefNo, wCustomerRid, wUpdBy, wAgentCodeIn, wCompNo, wPeriodCodeIn  
		  FROM arch.vwIOUTran AS vit WITH ( NOLOCK )
	)
	SELECT
		agiou.wAgentCodeIn,
		ag.wAgentCode,
		ag.wAgentCode_Display,
		ag.wCName AS wAgentCName,
		agiou.wAgentLevel, 
		ml.wTitle AS wSite,
		mc.wCName AS wCompCName,
		mca.wCName AS wCageCName,
		agiou.wRefNo,
		agiou.wRefRID,
		agiou.wMType,
		agiou.wRollSource,
		ISNULL(iou.wCurDateTime, spiou.wCurDateTime) AS wCurDateTime,
		ISNULL(ISNULL(iou.wCheckOutDateTime, spiou.wCheckOutDateTime), ISNULL(iou.wCurDateTime, spiou.wCurDateTime)) AS wCheckOutDateTime,
		ISNULL(iouCust.wCustCName, spiouCust.wCustCName) AS wBorrower,
		ISNULL(iou.wRemark, spiou.wRemark) AS wRemark,
		ISNULL(iou.wSysRemark, spiou.wSysRemark) AS wSysRemark,
		agiou.wCreditDay,
		DATEDIFF(DAY, ISNULL(ISNULL(iou.wCheckOutDateTime, spiou.wCheckOutDateTime), dbo.fnUTC8Now()), dbo.fnUTC8Now()) + 1 AS wDaysPassed,
		( agiou.wCreditDay - ( DATEDIFF(DAY, ISNULL(ISNULL(iou.wCheckOutDateTime, spiou.wCheckOutDateTime), dbo.fnUTC8Now()), dbo.fnUTC8Now()) + 1 ) ) AS wDaysLeft,
		ISNULL(iouUsr.wCName, spiouUsr.wCName) AS wUpdBy,
		CASE WHEN agiou.wMType = 'F' THEN 'FIOU'
			 WHEN agiou.wMType = 'Y' THEN 'YIOU'
			 ELSE agiou.wMType
		END AS wIOUType,
		agiou.wAmount,
		CASE WHEN @pMode = 'ALL' THEN agiou.wOutstanding
			 WHEN @pMode = 'OD' THEN agiou.wOutstanding_OD
			 WHEN @pMode = 'N' THEN agiou.wOutstanding_N
			 WHEN @pMode = 'NS' THEN agiou.wOutStanding_NSettle
			 WHEN @pMode = 'STORE' THEN agiou.wOutStanding_Store
			 WHEN @pMode = 'L' THEN agiou.wOutStanding_loan
			 WHEN @pMode = 'OD_L' THEN agiou.wOutStanding_OD_loan
			 WHEN @pMode = 'N_L' THEN agiou.wOutStanding_N_loan
		END AS wOutstanding,
		agiou.wHoldIOUAmount,
		agiou.wHoldIOUOutstanding,
		( CASE WHEN agiou.wHoldIOUAmount = 0 THEN 0 ELSE ( agiou.wAmount - agiou.wHoldIOUAmount ) END ) AS wHoldIOUAmountDiff,
		( CASE WHEN agiou.wHoldIOUAmount = 0 THEN 0
				   ELSE ( CASE WHEN @pMode = 'ALL' THEN agiou.wOutstanding
							   WHEN @pMode = 'OD' THEN agiou.wOutstanding_OD
							   WHEN @pMode = 'N' THEN agiou.wOutstanding_N
							   WHEN @pMode = 'NS' THEN agiou.wOutStanding_NSettle
							   WHEN @pMode = 'STORE' THEN agiou.wOutStanding_Store
							   WHEN @pMode = 'L' THEN agiou.wOutStanding_loan
							   WHEN @pMode = 'OD_L' THEN agiou.wOutStanding_OD_loan
							   WHEN @pMode = 'N_L' THEN agiou.wOutStanding_N_loan
						  END - agiou.wHoldIOUOutstanding )
		END ) AS wHoldIOUOutstandingDiff,
		CASE WHEN eicduh.wIsUpdate = 'Y' THEN eicduh.wCustomerCName ELSE '' END AS wRealCustName
	FROM
		#tmpAgentIOU agiou
		INNER JOIN dbo.mAgent ag
		ON agiou.wAgentCodeIn = ag.wAgentCodeIn
		INNER JOIN dbo.mCompany mc
		ON agiou.wCompNo = mc.wCompNo
		INNER JOIN dbo.mCage mca
		ON agiou.wCageCodeIn = mca.wCageCodeIn
		LEFT JOIN cteAllIOUTran iou
		ON agiou.wRefNo = iou.wRefNo
		   AND agiou.wRefRID = iou.RowID
		LEFT JOIN dbo.mCustomer iouCust
		ON iouCust.RowID = iou.wCustomerRid
		LEFT JOIN dbo.mUsr iouUsr
		ON iouUsr.RowID = iou.wUpdBy
		LEFT JOIN dbo.eSpecialIOUTran spiou
		ON agiou.wRefNo = spiou.wRefNo
		   AND agiou.wRefRID = spiou.RowID
		LEFT JOIN dbo.mCustomer spiouCust
		ON spiouCust.RowID = spiou.wCustomerRid
		LEFT JOIN dbo.mUsr spiouUsr
		ON spiouUsr.RowID = spiou.wUpdBy
		LEFT JOIN dbo.mLookUp ml
		ON spiou.wSite = ml.wCode
		   AND ml.wType IN ('IOUSITE','F_GAMESITE')
		LEFT JOIN dbo.eIOUNewCreditDayUpdateHistory eicduh
		ON agiou.wRefNo = eicduh.wIOURefNo
		----2020-06-01_15:35:23  OP#38394, OP#38832 因爲User只是要求list的位置 不Show， 所以UI上對應的單號， 如果是中eIOUTran 外線團特定的範圍， 則不Show
		LEFT JOIN dbo.mAgent AS l_a WITH (NOLOCK)
					ON iou.wAgentCodeIn = l_a.wAgentCodeIn
		LEFT JOIN dbo.mSettlePeriod sp ON sp.wPeriodCodeIn = iou.wPeriodCodeIn
		OUTER APPLY(SELECT TOP 1 RowID FROM #sCompanyLineGrp AS mclg --外線團
									WHERE l_a.wLineGrp = mclg.wLineGrp
										AND iou.wCompNo = mclg.wCompNo 
										AND sp.wYear + sp.wMonth BETWEEN mclg.wEffectYearMth AND mclg.wExpireYearMth) AS mclg2
	WHERE
		( @pType = 'ALL'
		  OR ( @pType NOT IN ( 'SO', 'IOU' )
			   AND @pType = agiou.wMType )
		  OR ( @pType = 'SO'
			   AND agiou.wMType = 'IOU'
			   AND agiou.wRollSource = 'CAPITAL' )
		  OR ( @pType = 'IOU'
			   AND agiou.wMType = 'IOU'
			   AND agiou.wRollSource <> 'CAPITAL' ) )
		AND CASE WHEN @pMode = 'ALL' THEN agiou.wOutstanding
				 WHEN @pMode = 'OD' THEN agiou.wOutstanding_OD
				 WHEN @pMode = 'N' THEN agiou.wOutstanding_N
				 WHEN @pMode = 'NS' THEN agiou.wOutStanding_NSettle
				 WHEN @pMode = 'STORE' THEN agiou.wOutStanding_Store
				 WHEN @pMode = 'L' THEN agiou.wOutStanding_loan
				 WHEN @pMode = 'OD_L' THEN agiou.wOutStanding_OD_loan
				 WHEN @pMode = 'N_L' THEN agiou.wOutStanding_N_loan
			END != 0
			AND NOT ((ISNULL(l_a.wLineGrp,'') = 'R' OR ISNULL(l_a.wLineGrp,'') = N'OW線' OR ISNULL(l_a.wLineGrp,'') = 'F') AND mclg2.RowID IS NOT NULL)  -- OP#38394, Hide R線,外OW線&F線前外團櫃數記錄
	ORDER BY
		ISNULL(iou.wCurDateTime, spiou.wCurDateTime) DESC;

	IF object_id('tempdb..#ResultData') IS NOT NULL
		DROP TABLE #ResultData

	IF object_id('tempdb..#tmpCurrRate') IS NOT NULL
		DROP TABLE #tmpCurrRate

	IF object_id('tempdb..#tmpAgentLvl') IS NOT NULL
		DROP TABLE #tmpAgentLvl

	IF object_id('tempdb..#tmpAgentIOU') IS NOT NULL
		DROP TABLE #tmpAgentIOU

	IF object_id('tempdb..#tmpMaxIOUHold') IS NOT NULL
		DROP TABLE #tmpMaxIOUHold
	IF OBJECT_ID('tempdb..#sCompanyLineGrp') IS NOT NULL
		DROP TABLE #sCompanyLineGrp;

END



GO
