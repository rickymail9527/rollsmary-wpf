SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [test].[GetAgentSummaryCredit_UpLvl_Dtl_V2] (
	
	--EXEC [test].[GetAgentSummaryCredit_UpLvl_Dtl_V2] '1000010180','Y'
	/*
		版面:查數易,唱M POPUP
	*/

	@pAgentCodeIn VARCHAR(18),
	@pIsUpAgent CHAR(1) = 'N',
	@pType VARCHAR(5) = 'ALL',			--ALL | SO | IOU | CH | F | Y
	@pMode	VARCHAR(5) = 'ALL'			--ALL | OD = Overdue | N = Normal | NS = Not Settle | STORE | L = Loan | OD_L = Overdue Loan | N_L = Normal Loan | H_M = Marker Hold Comm
	)
AS
BEGIN
	SET NOCOUNT ON
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	--For DBML
	--DECLARE @ResultData TABLE
	--(
	--	wAgentCodeIn VARCHAR(14)
	--	,wAgentCode NVARCHAR(40)
	--	,wAgentCode_Display NVARCHAR(60)
	--	,wAgentCName NVARCHAR(60)
	--	,wAgentLevel INT
	--	,wSite VARCHAR(15)
	--	,wCompName VARCHAR(60)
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
	--	,wUpdBy NVARCHAR(60)
	--  ,wIOUType VARCHAR(5)
		
	--	,wAmount NUMERIC(18,4)
	--	,wOutstanding NUMERIC(18,4)

	--	,wHoldIOUAmount NUMERIC(18,4)
	--	,wHoldIOUOutstanding NUMERIC(18,4)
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
	exec [spq].[GetCurrList] '', 'HKD', '', ''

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
		,wCurrCode varchar(3)
		,wAmount_Org NUMERIC(18,4)	
		,wOutstanding_Org NUMERIC(18,4)	

	)
	CREATE INDEX tmpAgentIOU_idx ON #tmpAgentIOU (wAgentCodeIn ASC,wAgentLevel ASC, wMType ASC, wRollSource ASC)

	--Convert TranType to IOUSource when IOUSource is null or empty
	;WITH cte_AgentIOU AS (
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
		LEFT JOIN dbo.eIOUTran u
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
		,CASE WHEN iou.wAmount > 0 THEN ISNULL(u.wMaxIOUHoldAmt,spu.wMaxIOUHoldAmt) * ((iou.wAmount - iou.wTotSetAmt) / iou.wAmount) ELSE 0 END  AS wOutstanding
		,CASE WHEN iou.wAmount > 0 THEN ISNULL(u.wMaxIOUHoldAmt,spu.wMaxIOUHoldAmt) * ((iou.wAmountHKD - iou.wTotSetAmtHKD) / iou.wAmountHKD) ELSE 0 END  AS wOutstandingHKD
		,iou.wMType
		,iou.wTranType
		,iou.wOverdue
		,iou.wBadDebt
		,iou.wRefRID
		,iou.wLastSettleDt
		,iou.wCreditDay
		,iou.wPenaltyRate
		,iou.wCompNo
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
		LEFT JOIN dbo.eIOUTran u
		ON iou.wRefNo = u.wRefNo
		AND iou.wRefRID = u.RowID
		LEFT JOIN dbo.eSpecialIOUTran spu
		ON iou.wRefNo = spu.wRefNo
		AND iou.wRefRID = spu.RowID		
		WHERE ISNULL(u.wMaxIOUHoldAmt,spu.wMaxIOUHoldAmt) > 0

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
		LEFT JOIN #tmpCurrRate curr
		ON iou.wCurrCode = curr.wCurrCode
		AND curr.wToCurrCode = 'HKD'
		WHERE iou.wStatus = 'O'
		AND iou.wTranType IN ('CWO','TSO')		
		AND @pType = 'Y'
	)
		
	INSERT INTO #tmpAgentIOU
	SELECT al.wAgentCodeIn
	,al.wAgentLevel
	,iou.wCompNo
	,iou.wRefNo
	,iou.wRefRID
	,iou.wCreditDay
	,iou.wMType
	,iou.wRollSource

	,SUM(iou.wHoldIOUAmount * CASE WHEN iou.wRateType = 'D' THEN curr.wFxRate ELSE iou.wFxRate END) AS wHoldIOUAmount
	,SUM(iou.wHoldIOUOutstanding * CASE WHEN iou.wRateType = 'D' THEN curr.wFxRate ELSE iou.wFxRate END) AS wHoldIOUOutstanding

	,SUM(iou.wAmount * CASE WHEN iou.wRateType = 'D' THEN curr.wFxRate ELSE iou.wFxRate END) AS wAmount
	,SUM(iou.wOutstanding * CASE WHEN iou.wRateType = 'D' THEN curr.wFxRate ELSE iou.wFxRate END) AS wOutstanding

	,SUM(iou.wOutstanding 
	* CASE WHEN iou.wOverdue = 'N' THEN 1 ELSE 0 END 
	* CASE WHEN iou.wRateType = 'D' THEN curr.wFxRate ELSE iou.wFxRate END) AS wOutstanding_N
	
	,SUM(iou.wOutstanding 
	* CASE WHEN iou.wOverdue = 'Y' THEN 1 ELSE 0 END 
	* CASE WHEN iou.wRateType = 'D' THEN curr.wFxRate ELSE iou.wFxRate END) AS wOutstanding_OD

	,SUM(iou.wOutstanding 
	* CASE WHEN iou.wRateType = 'D' THEN curr.wFxRate ELSE iou.wFxRate END
	* CASE WHEN iou.wIsSettle = 'Y' THEN 1 ELSE 0 END
	* CASE WHEN iou.wTranType NOT IN ('CWO','TSO') THEN 1 ELSE 0 END) AS wOutstanding_loan
	,SUM(iou.wOutstanding 
	* CASE WHEN iou.wOverdue = 'N' THEN 1 ELSE 0 END 
	* CASE WHEN iou.wRateType = 'D' THEN curr.wFxRate ELSE iou.wFxRate END
	* CASE WHEN iou.wIsSettle = 'Y' THEN 1 ELSE 0 END
	* CASE WHEN iou.wTranType NOT IN ('CWO','TSO') THEN 1 ELSE 0 END) AS wOutStanding_N_loan
	,SUM(iou.wOutstanding 
	* CASE WHEN iou.wOverdue = 'Y' THEN 1 ELSE 0 END 
	* CASE WHEN iou.wRateType = 'D' THEN curr.wFxRate ELSE iou.wFxRate END
	* CASE WHEN iou.wTranType NOT IN ('CWO','TSO') THEN 1 ELSE 0 END) AS wOutstanding_OD_loan
	,SUM(iou.wOutstanding 
	* CASE WHEN iou.wRateType = 'D' THEN curr.wFxRate ELSE iou.wFxRate END
	* CASE WHEN iou.wIsSettle = 'Y' THEN 1 ELSE 0 END
	* CASE WHEN iou.wTranType in ('CWO','TSO') THEN 1 ELSE 0 END) AS wOutstanding_Store
	,SUM(iou.wOutstanding 
	* CASE WHEN iou.wRateType = 'D' THEN curr.wFxRate ELSE iou.wFxRate END
	* CASE WHEN iou.wIsSettle = 'N' THEN 1 ELSE 0 END
	* CASE WHEN iou.wTranType NOT in ('CWO','TSO') THEN 1 ELSE 0 END) AS wOutStanding_NSettle
	,max(iou.wCurrCode) as wCurrCode
	,SUM(iou.wAmount) AS wAmount_Org
	,SUM(iou.wOutstanding) AS wOutstanding_Org
	
	FROM #tmpAgentLvl al
	INNER JOIN cte_AgentIOU iou 
	ON al.wAgentCodeIn = iou.wAgentCodeIn
	--AND iou.wCheckOutDateTime IS NOT NULL 
	LEFT JOIN #tmpCurrRate curr
	ON iou.wCurrCode = curr.wCurrCode 
	AND curr.wToCurrCode = 'HKD'
	
	GROUP BY 
	al.wAgentCodeIn
	,al.wAgentLevel
	,iou.wCompNo
	,iou.wRefNo
	,iou.wRefRID
	,iou.wCreditDay
	,iou.wMType
	,iou.wRollSource

	SELECT 
		agiou.wAgentCodeIn 
		,ag.wAgentCode
		,ag.wAgentCode_Display
		,ag.wCName AS wAgentCName
		,agiou.wAgentLevel 
		--,spiou.wSite
		,ml.wTitle AS wSite
		,mc.wCName AS wCompName
		,agiou.wRefNo	
		,agiou.wRefRID 
		
		,agiou.wMType 
		,agiou.wRollSource

		,ISNULL(iou.wCurDateTime,spiou.wCurDateTime) AS wCurDateTime
		,ISNULL(ISNULL(iou.wCheckOutDateTime,spiou.wCheckOutDateTime),ISNULL(iou.wCurDateTime,spiou.wCurDateTime)) AS wCheckOutDateTime
		,ISNULL(iouCust.wCustCName,spiouCust.wCustCName) AS wBorrower
		,ISNULL(iou.wRemark,spiou.wRemark) AS wRemark
		,ISNULL(iou.wSysRemark,spiou.wSysRemark) AS wSysRemark
		,agiou.wCreditDay
		,DATEDIFF(DAY,ISNULL(ISNULL(iou.wCheckOutDateTime,spiou.wCheckOutDateTime),dbo.fnUTC8Now()),dbo.fnUTC8Now()) + 1 AS wDaysPassed
		,ISNULL(iouUsr.wCName,spiouUsr.wCName) AS wUpdBy
		,CASE WHEN agiou.wMType = 'F' THEN 'FIOU'
		WHEN agiou.wMType = 'Y' THEN 'YIOU'
		ELSE agiou.wMType END AS wIOUType

		,agiou.wAmount
		,CASE WHEN @pMode = 'ALL' THEN agiou.wOutstanding 
		WHEN @pMode = 'OD' THEN agiou.wOutstanding_OD
		WHEN @pMode = 'N' THEN agiou.wOutstanding_N
		WHEN @pMode = 'NS' THEN agiou.wOutStanding_NSettle
		WHEN @pMode = 'STORE' THEN agiou.wOutStanding_Store
		WHEN @pMode = 'L' THEN agiou.wOutStanding_loan
		WHEN @pMode = 'OD_L' THEN agiou.wOutStanding_OD_loan
		WHEN @pMode = 'N_L' THEN agiou.wOutStanding_N_loan
		END AS wOutstanding

		,agiou.wHoldIOUAmount
		,agiou.wHoldIOUOutstanding
		,agiou.wCurrCode 
		,agiou.wAmount_Org
		,agiou.wOutstanding_Org

	FROM #tmpAgentIOU agiou
	INNER JOIN dbo.mAgent ag
	ON agiou.wAgentCodeIn = ag.wAgentCodeIn
	INNER JOIN dbo.mCompany mc
	ON agiou.wCompNo = mc.wCompNo

	LEFT JOIN dbo.eIOUTran iou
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

	WHERE (@pType = 'ALL' 
	OR (@pType NOT IN ('SO','IOU') AND @pType = agiou.wMType)
	OR (@pType = 'SO' AND agiou.wMType = 'IOU' AND agiou.wRollSource = 'CAPITAL')
	OR (@pType = 'IOU' AND agiou.wMType = 'IOU' AND agiou.wRollSource <> 'CAPITAL'))
	AND CASE WHEN @pMode = 'ALL' THEN agiou.wOutstanding 
		WHEN @pMode = 'OD' THEN agiou.wOutstanding_OD
		WHEN @pMode = 'N' THEN agiou.wOutstanding_N
		WHEN @pMode = 'NS' THEN agiou.wOutStanding_NSettle
		WHEN @pMode = 'STORE' THEN agiou.wOutStanding_Store
		WHEN @pMode = 'L' THEN agiou.wOutStanding_loan
		WHEN @pMode = 'OD_L' THEN agiou.wOutStanding_OD_loan
		WHEN @pMode = 'N_L' THEN agiou.wOutStanding_N_loan
		END != 0
	ORDER BY ISNULL(iou.wCurDateTime,spiou.wCurDateTime) desc

	IF object_id('tempdb..#ResultData') IS NOT NULL
		DROP TABLE #ResultData

	IF object_id('tempdb..#tmpCurrRate') IS NOT NULL
		DROP TABLE #tmpCurrRate

	IF object_id('tempdb..#tmpAgentLvl') IS NOT NULL
		DROP TABLE #tmpAgentLvl

	IF object_id('tempdb..#tmpAgentIOU') IS NOT NULL
		DROP TABLE #tmpAgentIOU

END
GO
