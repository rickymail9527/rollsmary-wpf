CREATE PROCEDURE  [test].[GetAgentSummaryCredit_UpLvl_V2] (
	
	--EXEC [test].[GetAgentSummaryCredit_UpLvl_V2] '1000010180','Y'

	@pAgentCodeIn VARCHAR(18),
	@pIsUpAgent CHAR(1) = 'N' 
	)
AS
BEGIN
	SET NOCOUNT ON
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	
	/*
	唱M基本原理

	1.計算下線總借貸(自己凍M不計算..扣減後先推上線) ** 其他線凍Ｍ只扣減第三層
	2.下線 先以 月息(如有) 扣除自己借貸
	3.餘額推上上一層
	4.上一層同樣以月息(如有) 扣除借貸
	5.如股東級別,則以股本及月息 扣除

	6.本人則以CREDIT 額對扣所有借貸
	次序為 股本(+娛樂場額)>>批額>>月息>>IOU

	** 所以金額兌換成HKD 對扣
	*** 借貨類型以IOUSOURCE 為準
	**** 股本月息以mAgentBal 為準
	
	/*  消費信用額
		1. 當沒有Marker的時候：股本ｘ５％ ＋ 當月未提取月息利息ｘ１００％ + 批額ｘ２％
        2. 當有Marker [已用月息轉碼]但沒有過期M的時候：股本ｘ５％＋批額ｘ２％+當月未提取月息利息ｘ１００％
        3. 當有過期M的時候: (批額＋股本＋月息存款－過期M-U可簽M)ｘ２％
        註明：批額包括Ｕ額＋營運額
    */

	***** Load 上線至Lv 2

	*/
	
	----For DBML
	--DECLARE @ResultData TABLE
	--(
	--	wAgentCodeIn VARCHAR(14)
	--	,wAgentCode NVARCHAR(40)
	--	,wAgentCode_Display NVARCHAR(60)
	--	,wCName NVARCHAR(60)
	--	,wAgentLevel INT
		
	--	,wUpLvlAgentCodeIn VARCHAR(14)
	--	,wUpLvlAgentCode_Display NVARCHAR(60)
	--	,wUpLvlCName NVARCHAR(60)

	--  ,wURemark VARCHAR(20)
	
	--	,wCreditAmt NUMERIC(18,4)
	--	,wCapitalAmt NUMERIC(18,4)
	--	,wMthInterestAmt NUMERIC(18,4)	
	--	,wCreditCapitalAmt NUMERIC(18,4)
	--	,wCashLoanAmt NUMERIC(18,4)
	--	,wMasterCasinoCreditAmt NUMERIC(18,4)
	--	,wEXPCreditAmt NUMERIC(18,4)
	--	,wTTLEXPCreditAmt NUMERIC(18,4)
	--	,wCreditAmtYellow NUMERIC(18,4)
	--	,wCreditAmtForeign NUMERIC(18,4)

	--	,wFreezeAmt NUMERIC(18,4)
	--	,wTTLFreezeAmt NUMERIC(18,4)

	--	--凍M(自己)
	--	,wIOUFreezeAmt NUMERIC(18,4)
	--	,wIOUFreezeAmt_OD NUMERIC(18,4)
		
	--	--凍M(下線)
	--	,wTTLIOUFreezeAmt NUMERIC(18,4)
	--	,wTTLIOUFreezeAmt_OD NUMERIC(18,4)

	--	--個人 未扣凍M 借貸
	--	,wOutstanding_CAP NUMERIC(18,4)
	--	,wOutstanding_IO NUMERIC(18,4)
	--	,wOutstanding_CH NUMERIC(18,4)
	--	,wOutstanding_Y NUMERIC(18,4)
	--	,wOutstanding_Y_loan NUMERIC(18,4)
	--	,wOutstanding_Y_Store NUMERIC(18,4)
	--	,wOutstanding_Y_NSettle NUMERIC(18,4)
	--	,wOutstanding_F NUMERIC(18,4)
	--	,wOutstanding_F_loan NUMERIC(18,4)
	--	,wOutstanding_F_Store NUMERIC(18,4)
	--	,wOutstanding_F_NSettle NUMERIC(18,4)

	--	--個人 未扣凍M 借貸 -- 未過期
	--	,wOutstanding_CAP_N NUMERIC(18,4)
	--	,wOutstanding_IO_N NUMERIC(18,4)
	--	,wOutstanding_CH_N NUMERIC(18,4)
	--	,wOutstanding_Y_N NUMERIC(18,4)
	--	,wOutstanding_Y_N_loan NUMERIC(18,4)
	--	,wOutstanding_F_N NUMERIC(18,4)
	--	,wOutstanding_F_N_loan NUMERIC(18,4)

	--	--個人 未扣凍M 借貸 -- 已過期
	--	,wOutstanding_CAP_OD NUMERIC(18,4)
	--	,wOutstanding_IO_OD NUMERIC(18,4)
	--	,wOutstanding_CH_OD NUMERIC(18,4)
	--	,wOutstanding_Y_OD NUMERIC(18,4)
	--	,wOutstanding_Y_OD_loan NUMERIC(18,4)
	--	,wOutstanding_F_OD NUMERIC(18,4)
	--	,wOutstanding_F_OD_loan NUMERIC(18,4)

	------------------------------------------------------------------------

	--	--連下線 總 借貸
	--	,wTTLOutstanding_CAP NUMERIC(18,4)
	--	,wTTLOutstanding_IO NUMERIC(18,4)
	--	,wTTLOutstanding_CH NUMERIC(18,4)
	--	,wTTLOutstanding_Y NUMERIC(18,4)
	--	,wTTLOutstanding_Y_loan NUMERIC(18,4)
	--	,wTTLOutstanding_Y_Store NUMERIC(18,4)
	--	,wTTLOutstanding_Y_NSettle NUMERIC(18,4)
	--	,wTTLOutstanding_F NUMERIC(18,4)
	--	,wTTLOutstanding_F_loan NUMERIC(18,4)
	--	,wTTLOutstanding_F_Store NUMERIC(18,4)
	--	,wTTLOutstanding_F_NSettle NUMERIC(18,4)
	
	--	--連下線 總 借貸 -- 未過期
	--	,wTTLOutstanding_CAP_N NUMERIC(18,4)
	--	,wTTLOutstanding_IO_N NUMERIC(18,4)
	--	,wTTLOutstanding_CH_N NUMERIC(18,4)
	--	,wTTLOutstanding_Y_N NUMERIC(18,4)
	--	,wTTLOutstanding_Y_N_loan NUMERIC(18,4)
	--	,wTTLOutstanding_F_N NUMERIC(18,4)
	--	,wTTLOutstanding_F_N_loan NUMERIC(18,4)

	--	--連下線 總 借貸 -- 已過期
	--	,wTTLOutstanding_CAP_OD NUMERIC(18,4)
	--	,wTTLOutstanding_IO_OD NUMERIC(18,4)
	--	,wTTLOutstanding_CH_OD NUMERIC(18,4)
	--	,wTTLOutstanding_Y_OD NUMERIC(18,4)
	--	,wTTLOutstanding_Y_OD_loan NUMERIC(18,4)
	--	,wTTLOutstanding_F_OD NUMERIC(18,4)
	--	,wTTLOutstanding_F_OD_loan NUMERIC(18,4)

	------------------------------------------------------------------------

	--	--連下線 已扣凍M 借貸
	--	,wRealOutstanding_CAP NUMERIC(18,4)
	--	,wRealOutstanding_IO NUMERIC(18,4)
	--	,wRealOutstanding_CH NUMERIC(18,4)
	--	,wRealOutstanding_Y NUMERIC(18,4)
	--	,wRealOutstanding_F NUMERIC(18,4)
	
	--	--連下線 已扣凍M 借貸 -- 未過期
	--	,wRealOutstanding_CAP_N NUMERIC(18,4)
	--	,wRealOutstanding_IO_N NUMERIC(18,4)
	--	,wRealOutstanding_CH_N NUMERIC(18,4)
	--	,wRealOutstanding_Y_N NUMERIC(18,4)
	--	,wRealOutstanding_F_N NUMERIC(18,4)

	--	--連下線 已扣凍M 借貸 -- 已過期
	--	,wRealOutstanding_CAP_OD NUMERIC(18,4)
	--	,wRealOutstanding_IO_OD NUMERIC(18,4)
	--	,wRealOutstanding_CH_OD NUMERIC(18,4)
	--	,wRealOutstanding_Y_OD NUMERIC(18,4)
	--	,wRealOutstanding_F_OD NUMERIC(18,4)

	--	,wDnLvlAgentCodeIn VARCHAR(14)

	--)

	--SELECT * FROM @ResultData
	--RETURN

	--Result Set------------------------------------------------------------
	CREATE TABLE #ResultData
	(
		wAgentCodeIn VARCHAR(14)
		,wAgentCode NVARCHAR(40)
		,wAgentCode_Display NVARCHAR(60)
		,wCName NVARCHAR(60)
		,wAgentLevel INT
		
		,wUpLvlAgentCodeIn VARCHAR(14)
		,wUpLvlAgentCode_Display NVARCHAR(60)
		,wUpLvlCName NVARCHAR(60)

		,wURemark VARCHAR(20)

		,wCreditAmt NUMERIC(18,4)
		,wCapitalAmt NUMERIC(18,4)
		,wMthInterestAmt NUMERIC(18,4)	
		,wCreditCapitalAmt NUMERIC(18,4)
		,wCashLoanAmt NUMERIC(18,4)
		,wMasterCasinoCreditAmt NUMERIC(18,4)
		,wEXPCreditAmt NUMERIC(18,4)
		,wTTLEXPCreditAmt NUMERIC(18,4)
		,wCreditAmtYellow NUMERIC(18,4)
		,wCreditAmtForeign NUMERIC(18,4)

		,wFreezeAmt NUMERIC(18,4)
		,wTTLFreezeAmt NUMERIC(18,4)

		--凍M(自己)
		,wIOUFreezeAmt NUMERIC(18,4)
		,wIOUFreezeAmt_OD NUMERIC(18,4)
		
		--凍M(下線)
		,wTTLIOUFreezeAmt NUMERIC(18,4)
		,wTTLIOUFreezeAmt_OD NUMERIC(18,4)

		--個人 未扣凍M 借貸
		,wOutstanding_CAP NUMERIC(18,4)
		,wOutstanding_IO NUMERIC(18,4)
		,wOutstanding_CH NUMERIC(18,4)
		,wOutstanding_Y NUMERIC(18,4)
		,wOutstanding_Y_loan NUMERIC(18,4)
		,wOutstanding_Y_Store NUMERIC(18,4)
		,wOutstanding_Y_NSettle NUMERIC(18,4)
		,wOutstanding_F NUMERIC(18,4)
		,wOutstanding_F_loan NUMERIC(18,4)
		,wOutstanding_F_Store NUMERIC(18,4)
		,wOutstanding_F_NSettle NUMERIC(18,4)

		--個人 未扣凍M 借貸 -- 未過期
		,wOutstanding_CAP_N NUMERIC(18,4)
		,wOutstanding_IO_N NUMERIC(18,4)
		,wOutstanding_CH_N NUMERIC(18,4)
		,wOutstanding_Y_N NUMERIC(18,4)
		,wOutstanding_Y_N_loan NUMERIC(18,4)
		,wOutstanding_F_N NUMERIC(18,4)
		,wOutstanding_F_N_loan NUMERIC(18,4)

		--個人 未扣凍M 借貸 -- 已過期
		,wOutstanding_CAP_OD NUMERIC(18,4)
		,wOutstanding_IO_OD NUMERIC(18,4)
		,wOutstanding_CH_OD NUMERIC(18,4)
		,wOutstanding_Y_OD NUMERIC(18,4)
		,wOutstanding_Y_OD_loan NUMERIC(18,4)
		,wOutstanding_F_OD NUMERIC(18,4)
		,wOutstanding_F_OD_loan NUMERIC(18,4)

	----------------------------------------------------------------------

		--連下線 總 借貸
		,wTTLOutstanding_CAP NUMERIC(18,4)
		,wTTLOutstanding_IO NUMERIC(18,4)
		,wTTLOutstanding_CH NUMERIC(18,4)
		,wTTLOutstanding_Y NUMERIC(18,4)
		,wTTLOutstanding_Y_loan NUMERIC(18,4)
		,wTTLOutstanding_Y_Store NUMERIC(18,4)
		,wTTLOutstanding_Y_NSettle NUMERIC(18,4)
		,wTTLOutstanding_F NUMERIC(18,4)
		,wTTLOutstanding_F_loan NUMERIC(18,4)
		,wTTLOutstanding_F_Store NUMERIC(18,4)
		,wTTLOutstanding_F_NSettle NUMERIC(18,4)
	
		--連下線 總 借貸 -- 未過期
		,wTTLOutstanding_CAP_N NUMERIC(18,4)
		,wTTLOutstanding_IO_N NUMERIC(18,4)
		,wTTLOutstanding_CH_N NUMERIC(18,4)
		,wTTLOutstanding_Y_N NUMERIC(18,4)
		,wTTLOutstanding_Y_N_loan NUMERIC(18,4)
		,wTTLOutstanding_F_N NUMERIC(18,4)
		,wTTLOutstanding_F_N_loan NUMERIC(18,4)

		--連下線 總 借貸 -- 已過期
		,wTTLOutstanding_CAP_OD NUMERIC(18,4)
		,wTTLOutstanding_IO_OD NUMERIC(18,4)
		,wTTLOutstanding_CH_OD NUMERIC(18,4)
		,wTTLOutstanding_Y_OD NUMERIC(18,4)
		,wTTLOutstanding_Y_OD_loan NUMERIC(18,4)
		,wTTLOutstanding_F_OD NUMERIC(18,4)
		,wTTLOutstanding_F_OD_loan NUMERIC(18,4)

	----------------------------------------------------------------------

		--連下線 已扣凍M 借貸
		,wRealOutstanding_CAP NUMERIC(18,4)
		,wRealOutstanding_IO NUMERIC(18,4)
		,wRealOutstanding_CH NUMERIC(18,4)
		,wRealOutstanding_Y NUMERIC(18,4)
		,wRealOutstanding_F NUMERIC(18,4)
	
		--連下線 已扣凍M 借貸 -- 未過期
		,wRealOutstanding_CAP_N NUMERIC(18,4)
		,wRealOutstanding_IO_N NUMERIC(18,4)
		,wRealOutstanding_CH_N NUMERIC(18,4)
		,wRealOutstanding_Y_N NUMERIC(18,4)
		,wRealOutstanding_F_N NUMERIC(18,4)

		--連下線 已扣凍M 借貸 -- 已過期
		,wRealOutstanding_CAP_OD NUMERIC(18,4)
		,wRealOutstanding_IO_OD NUMERIC(18,4)
		,wRealOutstanding_CH_OD NUMERIC(18,4)
		,wRealOutstanding_Y_OD NUMERIC(18,4)
		,wRealOutstanding_F_OD NUMERIC(18,4)

	)
	CREATE INDEX ResultData_idx ON #ResultData (wAgentCodeIn ASC,wAgentLevel ASC)

	-------------------------------------------------------------------------------------------------------------------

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
	WHERE lv.wLvlAgentCodeIn = CASE WHEN @pIsUpAgent = 'Y' THEN (SELECT wLvlAgentCodeIn FROM dbo.mAgentLevel WHERE wAgentCodeIn = @pAgentCodeIn AND wAgentLevel = '2') ELSE @pAgentCodeIn END
	AND lv.wExpireYearMth = ''

	--SELECT N'Agent',* FROM #tmpAgentLvl

	---------------------------------------------------------------------------------------------------------------------
	--Get Agent 
	CREATE TABLE #tmpAgentUPLvl(
		wAgentCodeIn VARCHAR(14)
		,wAgentLevel INT
		,wUpLvlAgentCodeIn VARCHAR(14)
	)
	CREATE INDEX tmpAgentUPLvl_idx ON #tmpAgentUPLvl (wAgentCodeIn ASC,wAgentLevel ASC)

	INSERT INTO #tmpAgentUPLvl
	SELECT lv.wAgentCodeIn, lv.wAgentLevel, lv.wLvlAgentCodeIn
	FROM dbo.mAgentLevel lv
	WHERE lv.wAgentCodeIn = @pAgentCodeIn
	AND lv.wExpireYearMth = ''

	--SELECT N'Agent',* FROM #tmpAgentUPLvl

	---------------------------------------------------------------------------------------------------------------------
	--Get Agent Freeze Amt with Convert to HKD (自己凍自己下線Ｍ)
	CREATE TABLE #tmpAgentFreeze(
		wAgentCodeIn VARCHAR(14)
		, wMType VARCHAR(5)
		, wIOUSource VARCHAR(15)
		, wIOUFreezeAmt NUMERIC(18,4)
		, wIOUFreezeAmt_OD NUMERIC(18,4)
	)

	CREATE INDEX tmpAgentFreeze_idx ON #tmpAgentFreeze (wAgentCodeIn ASC)

	CREATE TABLE #tmpAgentFreeze_Other(
		wAgentCodeIn VARCHAR(14)
		, wMType VARCHAR(5)
		, wIOUSource VARCHAR(15)
		, wIOUFreezeAmt NUMERIC(18,4)
		, wIOUFreezeAmt_OD NUMERIC(18,4)
	)

	CREATE INDEX tmpAgentFreeze_Other_idx ON #tmpAgentFreeze_Other (wAgentCodeIn ASC)

	INSERT INTO #tmpAgentFreeze
	SELECT ctf.wAgentCodeIn
	,ISNULL(iou.wIOUType,spiou.wType) AS wMType
	,CASE WHEN ISNULL(ISNULL(iou.wIOUSource,spiou.wIOUSource),'') = '' THEN 
			 CASE 
				WHEN ISNULL(iou.wTranType,spiou.wTranType) = 'SO' THEN 'CAPITAL'
				WHEN ISNULL(iou.wTranType,spiou.wTranType) = 'IO' THEN 'IOU'
				WHEN ISNULL(iou.wTranType,spiou.wTranType) = 'CIO' THEN 'CIO'
			 END
			 WHEN ISNULL(iou.wIOUSource,spiou.wIOUSource) IN ('CAPITAL','CAPITAL_M','CREDIT','HOLD_COMM','HOLD_STORE','MTHINT','MTHINT_M') THEN 'CAPITAL' 
			 ELSE ISNULL(iou.wIOUSource,spiou.wIOUSource) END AS wIOUSource

	,SUM((ctf.wFreezeAmt - ctf.wSettleAmt) * CASE WHEN ISNULL(iou.wRateType,spiou.wRateType) = 'D' THEN curr.wFxRate ELSE ctf.wFxRate END) AS wIOUFreezeAmt

	,SUM((ctf.wFreezeAmt - ctf.wSettleAmt) * CASE WHEN ISNULL(iou.wRateType,spiou.wRateType) = 'D' THEN curr.wFxRate ELSE ctf.wFxRate END 
	* CASE WHEN DATEADD(DAY, ISNULL(iou.wCreditDay,spiou.wCreditDay), CAST(ISNULL(iou.wCheckOutDateTime,spiou.wCheckOutDateTime) AS DATE)) < dbo.fnUTC8Now() THEN 1 ELSE -1 END
	) AS wIOUFreezeAmt_OD
	FROM dbo.eCapitalTranFreezeDtl ctf
	INNER JOIN #tmpCurrRate curr
	ON ctf.wCurrCode = curr.wCurrCode
	AND curr.wToCurrCode = 'HKD'

	INNER JOIN #tmpAgentLvl al
	ON al.wAgentCodeIn = ctf.wAgentCodeIn

	INNER JOIN #tmpAgentLvl ald
	ON ald.wAgentCodeIn = ctf.wIOUAgentCodeIn

	INNER JOIN dbo.mAgentLevel lv
	ON ctf.wAgentCodeIn = lv.wLvlAgentCodeIn
	AND ctf.wIOUAgentCodeIn = lv.wAgentCodeIn
	AND lv.wExpireYearMth = ''

	LEFT JOIN dbo.eIOUTran iou
	ON ctf.wIOURid = iou.RowID
	AND ctf.wIOURefNo = iou.wRefNo

	LEFT JOIN dbo.eSpecialIOUTran spiou
	ON ctf.wIOURid = spiou.RowID
	AND ctf.wIOURefNo = spiou.wRefNo

	WHERE ctf.wSettleAmt < ctf.wFreezeAmt

	GROUP BY ctf.wAgentCodeIn,iou.wIOUSource,spiou.wIOUSource,iou.wTranType,spiou.wTranType,iou.wIOUType,spiou.wType

	---------------------------------------------------------------------------------------------------------------------
	--其他線凍

	--;WITH cteFreezByOther AS (
	--SELECT 
	--ctf.wIOUAgentCodeIn AS  wAgentCodeIn
	--,CASE WHEN ISNULL(ISNULL(iou.wIOUSource,spiou.wIOUSource),'') = '' THEN 
	--		 CASE 
	--			WHEN ISNULL(iou.wTranType,spiou.wTranType) = 'SO' THEN 'CAPITAL'
	--			WHEN ISNULL(iou.wTranType,spiou.wTranType) = 'IO' THEN 'IOU'
	--			WHEN ISNULL(iou.wTranType,spiou.wTranType) = 'CIO' THEN 'CIO'
	--		 END
	--		 WHEN ISNULL(iou.wIOUSource,spiou.wIOUSource) IN ('CAPITAL','CAPITAL_M','CREDIT','HOLD_COMM','HOLD_STORE','MTHINT','MTHINT_M') THEN 'CAPITAL' 
	--		 ELSE ISNULL(iou.wIOUSource,spiou.wIOUSource) END AS wIOUSource
	--,SUM((ctf.wFreezeAmt - ctf.wSettleAmt) * CASE WHEN ISNULL(iou.wRateType,spiou.wRateType) = 'D' THEN curr.wFxRate ELSE ctf.wFxRate END) AS wIOUFreezeAmt
	
	--,SUM((ctf.wFreezeAmt - ctf.wSettleAmt) * CASE WHEN ISNULL(iou.wRateType,spiou.wRateType) = 'D' THEN curr.wFxRate ELSE ctf.wFxRate END 
	--* CASE WHEN DATEADD(DAY, ISNULL(iou.wCreditDay,spiou.wCreditDay), CAST(ISNULL(iou.wCheckOutDateTime,spiou.wCheckOutDateTime) AS DATE)) < dbo.fnUTC8Now() THEN 1 ELSE -1 END
	--) AS wIOUFreezeAmt_OD
	--FROM dbo.eCapitalTranFreezeDtl ctf
	--INNER JOIN #tmpCurrRate curr
	--ON ctf.wCurrCode = curr.wCurrCode
	--AND curr.wToCurrCode = 'HKD'

	--LEFT JOIN #tmpAgentLvl al
	--ON al.wAgentCodeIn = ctf.wAgentCodeIn

	--INNER JOIN #tmpAgentLvl ald
	--ON ald.wAgentCodeIn = ctf.wIOUAgentCodeIn

	--LEFT JOIN dbo.mAgentLevel lv
	--ON ctf.wAgentCodeIn = lv.wLvlAgentCodeIn
	--AND ctf.wIOUAgentCodeIn = lv.wAgentCodeIn
	--AND lv.wExpireYearMth = ''

	--LEFT JOIN dbo.eIOUTran iou
	--ON ctf.wIOURid = iou.RowID
	--AND ctf.wIOURefNo = iou.wRefNo

	--LEFT JOIN dbo.eSpecialIOUTran spiou
	--ON ctf.wIOURid = spiou.RowID
	--AND ctf.wIOURefNo = spiou.wRefNo

	--WHERE ctf.wSettleAmt < ctf.wFreezeAmt
	--AND (lv.wAgentCodeIn IS NULL
	--OR al.wAgentCodeIn IS NULL)

	--GROUP BY ctf.wIOUAgentCodeIn,iou.wIOUSource,spiou.wIOUSource,iou.wTranType,spiou.wTranType
	--)

	--INSERT INTO #tmpAgentFreeze_Other
	--SELECT lv.wLvlAgentCodeIn AS wAgentCodeIn
	--, wIOUSource
	--, SUM(bo.wIOUFreezeAmt) AS wIOUFreezeAmt
	--FROM cteFreezByOther bo
	--INNER JOIN dbo.mAgentLevel lv
	--ON bo.wAgentCodeIn = lv.wAgentCodeIn 
	--WHERE lv.wAgentLevel = 3
	--GROUP BY lv.wLvlAgentCodeIn,wIOUSource

	--SELECT * FROM #tmpAgentFreeze

	------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
	--Get AgentIOU with Convert to HKD
	CREATE TABLE #tmpAgentIOU(
		wAgentCodeIn VARCHAR(14)
		,wAgentLevel INT	
		,wMType VARCHAR(5)
		,wIOUSource VARCHAR(15)

		,wIOUFreezeAmt NUMERIC(18,4)
		,wIOUFreezeAmt_OD NUMERIC(18,4)
		
		,wTTLIOUFreezeAmt NUMERIC(18,4)
		,wTTLIOUFreezeAmt_OD NUMERIC(18,4)

		,wOutstanding NUMERIC(18,4)
		,wRealOutstanding NUMERIC(18,4)
	
		,wOutstanding_N NUMERIC(18,4)
		,wRealOutstanding_N NUMERIC(18,4)
	
		,wOutstanding_OD NUMERIC(18,4)
		,wRealOutstanding_OD NUMERIC(18,4)

		,wOutStanding_loan NUMERIC(18,4)
		,wOutStanding_N_loan NUMERIC(18,4)
		,wOutStanding_OD_loan NUMERIC(18,4)
		,wOutStanding_Store NUMERIC(18,4)
		,wOutStanding_NSettle NUMERIC(18,4)

	)
	CREATE INDEX tmpAgentIOU_idx ON #tmpAgentIOU (wAgentCodeIn ASC,wAgentLevel ASC, wMType ASC, wIOUSource ASC)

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
		,CASE WHEN ISNULL(iou.wIOUSource,'') = '' THEN 
		 CASE 
			WHEN iou.wTranType = 'SO' THEN 'CAPITAL'
			WHEN iou.wTranType = 'IO' THEN 'IOU'
			WHEN iou.wTranType = 'CIO' THEN 'CIO'
		 END
		 WHEN iou.wIOUSource IN ('CAPITAL','CAPITAL_M','CREDIT','HOLD_COMM','HOLD_STORE','MTHINT','MTHINT_M') THEN 'CAPITAL' 
		 ELSE iou.wIOUSource END AS wIOUSource
		,iou.wRateType 
		,CASE WHEN iou.wCheckOutDateTime IS NULL THEN 'N' ELSE 'Y' END AS wIsSettle
		FROM #tmpAgentLvl al
		INNER JOIN dbo.mAgentIOU iou
		ON al.wAgentCodeIn = iou.wAgentCodeIn
		AND iou.wIOUSource NOT IN ('HOLD_COMM','HOLD_STORE')
		--AND iou.wCheckOutDateTime IS NOT NULL 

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
		,CASE WHEN ISNULL(iou.wIOUSource,'') = '' THEN 
		 CASE 
			WHEN iou.wTranType = 'SO' THEN 'CAPITAL'
			WHEN iou.wTranType = 'IO' THEN 'IOU'
			WHEN iou.wTranType = 'CIO' THEN 'CIO'
		 END
		 WHEN iou.wIOUSource IN ('CAPITAL','CAPITAL_M','CREDIT','HOLD_COMM','HOLD_STORE','MTHINT','MTHINT_M') THEN 'CAPITAL' 
		 ELSE iou.wIOUSource END AS wIOUSource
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

	)

	INSERT INTO #tmpAgentIOU
	SELECT al.wAgentCodeIn
	,al.wAgentLevel
	,iou.wMType
	,iou.wIOUSource

	--,SUM(iou.wFreezeAmt * CASE WHEN iou.wRateType = 'D' THEN curr.wFxRate ELSE iou.wFxRate END) AS wIOUFreezeAmt
	--,SUM(iou.wFreezeAmt 
	--* CASE WHEN iou.wOverdue = 'Y' THEN 1 ELSE 0 END
	--* CASE WHEN iou.wRateType = 'D' THEN curr.wFxRate ELSE iou.wFxRate END) AS wIOUFreezeAmt_OD

	, 0 AS wIOUFreezeAmt
	, 0 AS wIOUFreezeAmt_OD

	, 0 AS wTTLIOUFreezeAmt
	, 0 AS wTTLIOUFreezeAmt_OD

	,SUM(iou.wOutstanding * CASE WHEN iou.wRateType = 'D' THEN curr.wFxRate ELSE iou.wFxRate END) AS wOutstanding
	--,SUM((iou.wOutstanding - iou.wFreezeAmt) * CASE WHEN iou.wRateType = 'D' THEN curr.wFxRate ELSE iou.wFxRate END) AS wRealOutstanding
	,SUM((iou.wOutstanding) * CASE WHEN iou.wRateType = 'D' THEN curr.wFxRate ELSE iou.wFxRate END) AS wRealOutstanding

	,SUM(iou.wOutstanding 
	* CASE WHEN iou.wOverdue = 'N' THEN 1 ELSE 0 END 
	* CASE WHEN iou.wRateType = 'D' THEN curr.wFxRate ELSE iou.wFxRate END) AS wOutstanding_N
	
	--,SUM((iou.wOutstanding - iou.wFreezeAmt) 
	,SUM((iou.wOutstanding) 
	* CASE WHEN iou.wOverdue = 'N' THEN 1 ELSE 0 END 
	* CASE WHEN iou.wRateType = 'D' THEN curr.wFxRate ELSE iou.wFxRate END
	* CASE WHEN iou.wTranType NOT IN ('CWO','TSO') THEN 1 ELSE 0 END) AS wRealOutstanding_N
	
	,SUM(iou.wOutstanding 
	* CASE WHEN iou.wOverdue = 'Y' THEN 1 ELSE 0 END 
	* CASE WHEN iou.wRateType = 'D' THEN curr.wFxRate ELSE iou.wFxRate END) AS wOutstanding_OD

	--,SUM((iou.wOutstanding - iou.wFreezeAmt) 
	,SUM((iou.wOutstanding) 
	* CASE WHEN iou.wOverdue = 'Y' THEN 1 ELSE 0 END 
	* CASE WHEN iou.wRateType = 'D' THEN curr.wFxRate ELSE iou.wFxRate END
	* CASE WHEN iou.wTranType NOT IN ('CWO','TSO') THEN 1 ELSE 0 END) AS wRealOutstanding_OD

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
	,iou.wMType
	,iou.wIOUSource

	-- Update Freeze Amt Data.
	UPDATE iou SET 
	iou.wIOUFreezeAmt = ISNULL(Freeze.wIOUFreezeAmt,0)
	,iou.wIOUFreezeAmt_OD = ISNULL(Freeze.wIOUFreezeAmt_OD,0)
	,iou.wTTLIOUFreezeAmt = ISNULL(Freeze.wIOUFreezeAmt,0)
	,iou.wTTLIOUFreezeAmt_OD = ISNULL(Freeze.wIOUFreezeAmt_OD,0)
	,iou.wRealOutstanding = wRealOutstanding - ISNULL(Freeze.wIOUFreezeAmt,0)
	,iou.wRealOutstanding_OD = wRealOutstanding_OD - ISNULL(Freeze.wIOUFreezeAmt_OD,0)
	FROM #tmpAgentIOU iou
	LEFT JOIN #tmpAgentFreeze Freeze
	ON iou.wAgentCodeIn = Freeze.wAgentCodeIn
	AND iou.wMType = Freeze.wMType
	AND iou.wIOUSource = Freeze.wIOUSource

	
	--SELECT N'IOU',* FROM #tmpAgentIOU --WHERE wMType = 'F'
	--SELECT DISTINCT wMType,wIOUSource FROM #tmpAgentIOU 

	---------------------------------------------------------------------------------------------------------------------
	--Get Credit Tran with Convert to HKD

	CREATE TABLE #tmpAgentCredit(
		wAgentCodeIn VARCHAR(14)
		,wAgentLevel INT
		,wCreditAmt NUMERIC(18,4)
		,wCapitalAmt NUMERIC(18,4)
		,wMthInterestAmt NUMERIC(18,4)	
		,wCreditCapitalAmt NUMERIC(18,4)
		,wCashLoanAmt NUMERIC(18,4)
		,wMasterCasinoCreditAmt NUMERIC(18,4)
		,wEXPCreditAmt NUMERIC(18,4)
		,wTTLEXPCreditAmt NUMERIC(18,4)
		,wCreditAmtYellow NUMERIC(18,4)
		,wCreditYellow_Type VARCHAR(2)
		,wCreditAmtForeign NUMERIC(18,4)
		,wFreezeAmt NUMERIC(18,4)
		,wURemark VARCHAR(20)
	)
	CREATE INDEX tmpAgentCredit_idx ON #tmpAgentCredit (wAgentCodeIn ASC,wAgentLevel ASC)
	
	;WITH cte_AgentBal AS (
		SELECT al.wAgentCodeIn
		, ISNULL(SUM(ab.wCapitalAmt * curr.wFxRate + ab.wForeignCapitalAmt * curr.wFxRate),0) AS wCapitalAmt
		, ISNULL(SUM(ab.wMthInterestAmt * curr.wFxRate),0) AS wMthInterestAmt
		, ISNULL(SUM(ab.wFreezeAmt * curr.wFxRate),0) AS wFreezeAmt
		FROM #tmpAgentLvl al
		LEFT JOIN dbo.mAgentBal ab
		ON al.wAgentCodeIn = ab.wAgentCodeIn
		LEFT JOIN #tmpCurrRate curr
		ON ab.wCurrCode = curr.wCurrCode
		AND curr.wToCurrCode = 'HKD'
		GROUP BY al.wAgentCodeIn
	), cte_AgentCreditFilter AS (
		SELECT ct.* FROM 
		dbo.eCreditTran ct
		INNER JOIN #tmpAgentUPLvl uplv
		ON uplv.wUpLvlAgentCodeIn = ct.wAgentCodeIn
		WHERE ct.wStatus = 'O'
	), cte_AgentCredit AS (
		SELECT al.wAgentCodeIn
		, al.wAgentLevel
		, ISNULL(SUM(ct.wCreditAmt * curr.wFxRate),0) AS wCreditAmt
		, ISNULL(SUM(ct.wCapitalAmt * curr.wFxRate),0) AS wCapitalAmt
		, ISNULL(SUM(ct.wMthInterestAmt * curr.wFxRate),0) AS wMthInterestAmt 
		, ISNULL(SUM(ct.wCreditCapitalAmt * curr.wFxRate),0) AS wCreditCapitalAmt
		, ISNULL(SUM(ct.wCashLoanAmt * curr.wFxRate),0) AS wCashLoanAmt
		, ISNULL(SUM(ct.wMasterCasinoCreditAmt * curr.wFxRate),0) AS wMasterCasinoCreditAmt
		, ISNULL(SUM(ct.wCreditAmtYellow * curr.wFxRate),0) AS wCreditAmtYellow
		, ct.wCreditYellow_Type
		, ISNULL(SUM(ct.wCreditAmtForeign * curr.wFxRate),0) AS wCreditAmtForeign
		, MAX(ct.wURemark) AS wURemark
		FROM #tmpAgentLvl al
		LEFT JOIN cte_AgentCreditFilter ct
		ON al.wAgentCodeIn = ct.wAgentCodeIn
		LEFT JOIN #tmpCurrRate curr
		ON ct.wCurrCode = curr.wCurrCode 
		AND curr.wToCurrCode = 'HKD'
		GROUP BY al.wAgentCodeIn
		,al.wAgentLevel
		,ct.wCreditYellow_Type
	), cte_AgentEXPCredit AS (
		SELECT emi.wAgentCodeIn, 
		SUM(emi.wConfrimInterestAmount + emi.wConfrimPoint) AS wEXPCreditAmt
		FROM eMonthlyInterest emi
		INNER JOIN #tmpAgentUPLvl uplv
		ON uplv.wUpLvlAgentCodeIn = emi.wAgentCodeIn
		WHERE wStatus = 'A'
		GROUP BY emi.wAgentCodeIn
	), cte_AgentIOU AS (
		SELECT wAgentCodeIn , 
		SUM(wOutstanding_OD) AS wOutstanding_OD 
		FROM #tmpAgentIOU 
		GROUP BY wAgentCodeIn
	)


	INSERT INTO #tmpAgentCredit
	SELECT ac.wAgentCodeIn
	, ac.wAgentLevel
	, ac.wCreditAmt
	, ISNULL(ab.wCapitalAmt,0) AS wCapitalAmt
	, ISNULL(ab.wMthInterestAmt,0) AS wMthInterestAmt
	, ac.wCreditCapitalAmt
	, ac.wCashLoanAmt
	, ac.wMasterCasinoCreditAmt
	, EXPC.wEXPCreditAmt
	, CASE WHEN wOutstanding_OD = 0 THEN (ISNULL(ab.wCapitalAmt,0) * 0.05) + EXPC.wEXPCreditAmt + ((ac.wCreditAmt + ac.wCreditCapitalAmt + ac.wCreditAmtYellow) * 0.05)
	ELSE (((ac.wCreditAmt + ac.wCreditCapitalAmt + ac.wCreditAmtYellow) + ISNULL(ab.wCapitalAmt,0) + ISNULL(ab.wMthInterestAmt,0)) - iou.wOutstanding_OD) * 0.02 END 
	AS wTTLEXPCreditAmt
	, ac.wCreditAmtYellow
	, ac.wCreditYellow_Type
	, ac.wCreditAmtForeign
	, ISNULL(ab.wFreezeAmt,0) AS wFreezeAmt
	, ac.wURemark
	FROM cte_AgentCredit ac
	LEFT JOIN cte_AgentBal ab 
	ON ac.wAgentCodeIn = ab.wAgentCodeIn
	LEFT JOIN cte_AgentIOU iou
	ON ac.wAgentCodeIn = iou.wAgentCodeIn
	LEFT JOIN cte_AgentEXPCredit EXPC
	ON EXPC.wAgentCodeIn = ac.wAgentCodeIn

	--SELECT N'股本,批額,月息,etc',* FROM #tmpAgentCredit 

	---------------------------------------------------------------------------------------------------------------------

	CREATE TABLE #tmpAgentCredit_Dtl(
		wAgentCodeIn VARCHAR(14)
		,wAgentLevel INT

		,wURemark VARCHAR(20)

		,wCreditAmt NUMERIC(18,4)
		,wCapitalAmt NUMERIC(18,4)
		,wMthInterestAmt NUMERIC(18,4)
		,wCreditCapitalAmt NUMERIC(18,4)
		,wCashLoanAmt NUMERIC(18,4)
		,wMasterCasinoCreditAmt NUMERIC(18,4)
		,wEXPCreditAmt NUMERIC(18,4)
		,wTTLEXPCreditAmt NUMERIC(18,4)
		,wCreditAmtYellow NUMERIC(18,4)
		,wCreditYellow_Type VARCHAR(2)
		,wCreditAmtForeign NUMERIC(18,4)

		,wFreezeAmt NUMERIC(18,4)
		,wTTLFreezeAmt NUMERIC(18,4)

		,wIOUFreezeAmt NUMERIC(18,4)
		,wIOUFreezeAmt_OD NUMERIC(18,4)

		,wTTLIOUFreezeAmt NUMERIC(18,4)
		,wTTLIOUFreezeAmt_OD NUMERIC(18,4)

		--個人 未扣凍M 借貸
		,wOutstanding_CAP NUMERIC(18,4)
		,wOutstanding_IO NUMERIC(18,4)
		,wOutstanding_CH NUMERIC(18,4)
		,wOutstanding_Y NUMERIC(18,4)
		,wOutstanding_Y_loan NUMERIC(18,4)
		,wOutstanding_Y_Store NUMERIC(18,4)
		,wOutstanding_Y_NSettle NUMERIC(18,4)
		,wOutstanding_F NUMERIC(18,4)
		,wOutstanding_F_loan NUMERIC(18,4)
		,wOutstanding_F_Store NUMERIC(18,4)
		,wOutstanding_F_NSettle NUMERIC(18,4)

		--個人 未扣凍M 借貸 -- 未過期
		,wOutstanding_CAP_N NUMERIC(18,4)
		,wOutstanding_IO_N NUMERIC(18,4)
		,wOutstanding_CH_N NUMERIC(18,4)
		,wOutstanding_Y_N NUMERIC(18,4)
		,wOutstanding_Y_N_loan NUMERIC(18,4)
		,wOutstanding_F_N NUMERIC(18,4)
		,wOutstanding_F_N_loan NUMERIC(18,4)

		--個人 未扣凍M 借貸 -- 已過期
		,wOutstanding_CAP_OD NUMERIC(18,4)
		,wOutstanding_IO_OD NUMERIC(18,4)
		,wOutstanding_CH_OD NUMERIC(18,4)
		,wOutstanding_Y_OD NUMERIC(18,4)
		,wOutstanding_Y_OD_loan NUMERIC(18,4)
		,wOutstanding_F_OD NUMERIC(18,4)
		,wOutstanding_F_OD_loan NUMERIC(18,4)

	----------------------------------------------------------------------

		--連下線 總 借貸
		,wTTLOutstanding_CAP NUMERIC(18,4)
		,wTTLOutstanding_IO NUMERIC(18,4)
		,wTTLOutstanding_CH NUMERIC(18,4)
		,wTTLOutstanding_Y NUMERIC(18,4)
		,wTTLOutstanding_Y_loan NUMERIC(18,4)
		,wTTLOutstanding_Y_Store NUMERIC(18,4)
		,wTTLOutstanding_Y_NSettle NUMERIC(18,4)
		,wTTLOutstanding_F NUMERIC(18,4)
		,wTTLOutstanding_F_loan NUMERIC(18,4)
		,wTTLOutstanding_F_Store NUMERIC(18,4)
		,wTTLOutstanding_F_NSettle NUMERIC(18,4)
	
		--連下線 總 借貸 -- 未過期
		,wTTLOutstanding_CAP_N NUMERIC(18,4)
		,wTTLOutstanding_IO_N NUMERIC(18,4)
		,wTTLOutstanding_CH_N NUMERIC(18,4)
		,wTTLOutstanding_Y_N NUMERIC(18,4)
		,wTTLOutstanding_Y_N_loan NUMERIC(18,4)
		,wTTLOutstanding_F_N NUMERIC(18,4)
		,wTTLOutstanding_F_N_loan NUMERIC(18,4)

		--連下線 總 借貸 -- 已過期
		,wTTLOutstanding_CAP_OD NUMERIC(18,4)
		,wTTLOutstanding_IO_OD NUMERIC(18,4)
		,wTTLOutstanding_CH_OD NUMERIC(18,4)
		,wTTLOutstanding_Y_OD NUMERIC(18,4)
		,wTTLOutstanding_Y_OD_loan NUMERIC(18,4)
		,wTTLOutstanding_F_OD NUMERIC(18,4)
		,wTTLOutstanding_F_OD_loan NUMERIC(18,4)

	----------------------------------------------------------------------

		--連下線 已扣凍M 借貸
		,wRealOutstanding_CAP NUMERIC(18,4)
		,wRealOutstanding_IO NUMERIC(18,4)
		,wRealOutstanding_CH NUMERIC(18,4)
		,wRealOutstanding_Y NUMERIC(18,4)
		,wRealOutstanding_F NUMERIC(18,4)
	
		--連下線 已扣凍M 借貸 -- 未過期
		,wRealOutstanding_CAP_N NUMERIC(18,4)
		,wRealOutstanding_IO_N NUMERIC(18,4)
		,wRealOutstanding_CH_N NUMERIC(18,4)
		,wRealOutstanding_Y_N NUMERIC(18,4)
		,wRealOutstanding_F_N NUMERIC(18,4)

		--連下線 已扣凍M 借貸 -- 已過期
		,wRealOutstanding_CAP_OD NUMERIC(18,4)
		,wRealOutstanding_IO_OD NUMERIC(18,4)
		,wRealOutstanding_CH_OD NUMERIC(18,4)
		,wRealOutstanding_Y_OD NUMERIC(18,4)
		,wRealOutstanding_F_OD NUMERIC(18,4)

	)
	CREATE INDEX tmpAgentCredit_Dtl_idx ON #tmpAgentCredit_Dtl (wAgentCodeIn ASC,wAgentLevel ASC)
		
	;WITH cte_AgentCredit AS (
		SELECT ac.wAgentCodeIn
		,ac.wAgentLevel

		,ac.wURemark

		,ac.wCreditAmt
		,ac.wCapitalAmt
		,ac.wMthInterestAmt
		,ac.wCreditCapitalAmt
		,ac.wCashLoanAmt
		,ac.wMasterCasinoCreditAmt
		,ac.wEXPCreditAmt
		,CASE WHEN ac.wTTLEXPCreditAmt < 0 THEN 0 ELSE ac.wTTLEXPCreditAmt END AS wTTLEXPCreditAmt
		,ac.wCreditAmtYellow
		,ac.wCreditYellow_Type
		,ac.wCreditAmtForeign

		,ac.wFreezeAmt
		,ac.wFreezeAmt AS wTTLFreezeAmt

		,ISNULL(iou.wIOUFreezeAmt,0) AS wIOUFreezeAmt
		,ISNULL(iou.wIOUFreezeAmt_OD,0) AS wIOUFreezeAmt_OD

		,ISNULL(iou.wTTLIOUFreezeAmt,0) AS wTTLIOUFreezeAmt
		,ISNULL(iou.wTTLIOUFreezeAmt_OD,0) AS wTTLIOUFreezeAmt_OD

		,CASE WHEN iou.wIOUSource = 'CAPITAL' AND iou.wMType = 'IOU' THEN iou.wOutstanding ELSE 0 END AS wOutstanding_CAP
		,CASE WHEN iou.wMType = 'CH' THEN iou.wOutstanding ELSE 0 END AS wOutstanding_CH
		,CASE WHEN iou.wMType = 'Y' THEN iou.wOutstanding ELSE 0 END AS wOutstanding_Y
		,CASE WHEN iou.wMType = 'F' THEN iou.wOutstanding ELSE 0 END AS wOutstanding_F
		,CASE WHEN iou.wMType = 'IOU' AND iou.wIOUSource <> 'CAPITAL' THEN iou.wOutstanding ELSE 0 END AS wOutstanding_IO

		,CASE WHEN iou.wIOUSource = 'CAPITAL' AND iou.wMType = 'IOU' THEN iou.wOutstanding_N ELSE 0 END AS wOutstanding_CAP_N
		,CASE WHEN iou.wMType = 'CH' THEN iou.wOutstanding_N ELSE 0 END AS wOutstanding_CH_N
		,CASE WHEN iou.wMType = 'Y' THEN iou.wOutstanding_N ELSE 0 END AS wOutstanding_Y_N
		,CASE WHEN iou.wMType = 'F' THEN iou.wOutstanding_N ELSE 0 END AS wOutstanding_F_N
		,CASE WHEN iou.wMType = 'IOU' AND iou.wIOUSource <> 'CAPITAL' THEN iou.wOutstanding_N ELSE 0 END AS wOutstanding_IO_N

		,CASE WHEN iou.wIOUSource = 'CAPITAL' AND iou.wMType = 'IOU' THEN iou.wOutstanding_OD ELSE 0 END AS wOutstanding_CAP_OD
		,CASE WHEN iou.wMType = 'CH' THEN iou.wOutstanding_OD ELSE 0 END AS wOutstanding_CH_OD
		,CASE WHEN iou.wMType = 'Y' THEN iou.wOutstanding_OD ELSE 0 END AS wOutstanding_Y_OD
		,CASE WHEN iou.wMType = 'F' THEN iou.wOutstanding_OD ELSE 0 END AS wOutstanding_F_OD
		,CASE WHEN iou.wMType = 'IOU' AND iou.wIOUSource <> 'CAPITAL' THEN iou.wOutstanding_OD ELSE 0 END AS wOutstanding_IO_OD

		,CASE WHEN iou.wMType = 'Y' THEN iou.wOutstanding_loan ELSE 0 END AS wOutstanding_Y_loan
		,CASE WHEN iou.wMType = 'Y' THEN iou.wOutstanding_N_loan ELSE 0 END AS wOutstanding_Y_N_loan
		,CASE WHEN iou.wMType = 'Y' THEN iou.wOutstanding_OD_loan ELSE 0 END AS wOutstanding_Y_OD_loan
		,CASE WHEN iou.wMType = 'Y' THEN iou.wOutstanding_Store ELSE 0 END AS wOutstanding_Y_Store
		,CASE WHEN iou.wMType = 'Y' THEN iou.wOutstanding_NSettle ELSE 0 END AS wOutstanding_Y_NSettle

		,CASE WHEN iou.wMType = 'F' THEN iou.wOutstanding_loan ELSE 0 END AS wOutstanding_F_loan
		,CASE WHEN iou.wMType = 'F' THEN iou.wOutstanding_N_loan ELSE 0 END AS wOutstanding_F_N_loan
		,CASE WHEN iou.wMType = 'F' THEN iou.wOutstanding_OD_loan ELSE 0 END AS wOutstanding_F_OD_loan
		,CASE WHEN iou.wMType = 'F' THEN iou.wOutstanding_Store ELSE 0 END AS wOutstanding_F_Store
		,CASE WHEN iou.wMType = 'F' THEN iou.wOutstanding_NSettle ELSE 0 END AS wOutstanding_F_NSettle
		
		------------------------------------------------------------------------------

		,CASE WHEN iou.wIOUSource = 'CAPITAL' AND iou.wMType = 'IOU' THEN iou.wOutstanding ELSE 0 END AS wTTLOutstanding_CAP
		,CASE WHEN iou.wMType = 'CH' THEN iou.wOutstanding ELSE 0 END AS wTTLOutstanding_CH
		,CASE WHEN iou.wMType = 'Y' THEN iou.wOutstanding ELSE 0 END AS wTTLOutstanding_Y
		,CASE WHEN iou.wMType = 'F' THEN iou.wOutstanding ELSE 0 END AS wTTLOutstanding_F
		,CASE WHEN iou.wMType = 'IOU' AND iou.wIOUSource <> 'CAPITAL' THEN iou.wOutstanding ELSE 0 END AS wTTLOutstanding_IO

		,CASE WHEN iou.wIOUSource = 'CAPITAL' AND iou.wMType = 'IOU' THEN iou.wOutstanding_N ELSE 0 END AS wTTLOutstanding_CAP_N
		,CASE WHEN iou.wMType = 'CH' THEN iou.wOutstanding_N ELSE 0 END AS wTTLOutstanding_CH_N
		,CASE WHEN iou.wMType = 'Y' THEN iou.wOutstanding_N ELSE 0 END AS wTTLOutstanding_Y_N
		,CASE WHEN iou.wMType = 'F' THEN iou.wOutstanding_N ELSE 0 END AS wTTLOutstanding_F_N
		,CASE WHEN iou.wMType = 'IOU' AND iou.wIOUSource <> 'CAPITAL' THEN iou.wOutstanding_N ELSE 0 END AS wTTLOutstanding_IO_N

		,CASE WHEN iou.wIOUSource = 'CAPITAL' AND iou.wMType = 'IOU' THEN iou.wOutstanding_OD ELSE 0 END AS wTTLOutstanding_CAP_OD
		,CASE WHEN iou.wMType = 'CH' THEN iou.wOutstanding_OD ELSE 0 END AS wTTLOutstanding_CH_OD
		,CASE WHEN iou.wMType = 'Y' THEN iou.wOutstanding_OD ELSE 0 END AS wTTLOutstanding_Y_OD
		,CASE WHEN iou.wMType = 'F' THEN iou.wOutstanding_OD ELSE 0 END AS wTTLOutstanding_F_OD
		,CASE WHEN iou.wMType = 'IOU' AND iou.wIOUSource <> 'CAPITAL' THEN iou.wOutstanding_OD ELSE 0 END AS wTTLOutstanding_IO_OD

		,CASE WHEN iou.wMType = 'Y' THEN iou.wOutstanding_loan ELSE 0 END AS wTTLOutstanding_Y_loan
		,CASE WHEN iou.wMType = 'Y' THEN iou.wOutstanding_N_loan ELSE 0 END AS wTTLOutstanding_Y_N_loan
		,CASE WHEN iou.wMType = 'Y' THEN iou.wOutstanding_OD_loan ELSE 0 END AS wTTLOutstanding_Y_OD_loan
		,CASE WHEN iou.wMType = 'Y' THEN iou.wOutstanding_Store ELSE 0 END AS wTTLOutstanding_Y_Store
		,CASE WHEN iou.wMType = 'Y' THEN iou.wOutstanding_NSettle ELSE 0 END AS wTTLOutstanding_Y_NSettle

		,CASE WHEN iou.wMType = 'F' THEN iou.wOutstanding_loan ELSE 0 END AS wTTLOutstanding_F_loan
		,CASE WHEN iou.wMType = 'F' THEN iou.wOutstanding_N_loan ELSE 0 END AS wTTLOutstanding_F_N_loan
		,CASE WHEN iou.wMType = 'F' THEN iou.wOutstanding_OD_loan ELSE 0 END AS wTTLOutstanding_F_OD_loan
		,CASE WHEN iou.wMType = 'F' THEN iou.wOutstanding_Store ELSE 0 END AS wTTLOutstanding_F_Store
		,CASE WHEN iou.wMType = 'F' THEN iou.wOutstanding_NSettle ELSE 0 END AS wTTLOutstanding_F_NSettle
		
		------------------------------------------------------------------------------

		,CASE WHEN iou.wIOUSource = 'CAPITAL' AND iou.wMType = 'IOU' THEN iou.wRealOutstanding ELSE 0 END AS wRealOutstanding_CAP
		,CASE WHEN iou.wMType = 'CH' THEN iou.wRealOutstanding ELSE 0 END AS wRealOutstanding_CH
		,CASE WHEN iou.wMType = 'Y' THEN iou.wRealOutstanding ELSE 0 END AS wRealOutstanding_Y
		,CASE WHEN iou.wMType = 'F' THEN iou.wRealOutstanding ELSE 0 END AS wRealOutstanding_F
		,CASE WHEN iou.wMType = 'IOU' AND iou.wIOUSource <> 'CAPITAL' THEN iou.wRealOutstanding ELSE 0 END AS wRealOutstanding_IO

		,CASE WHEN iou.wIOUSource = 'CAPITAL' AND iou.wMType = 'IOU' THEN iou.wRealOutstanding_N ELSE 0 END AS wRealOutstanding_CAP_N
		,CASE WHEN iou.wMType = 'CH' THEN iou.wRealOutstanding_N ELSE 0 END AS wRealOutstanding_CH_N
		,CASE WHEN iou.wMType = 'Y' THEN iou.wRealOutstanding_N ELSE 0 END AS wRealOutstanding_Y_N
		,CASE WHEN iou.wMType = 'F' THEN iou.wRealOutstanding_N ELSE 0 END AS wRealOutstanding_F_N
		,CASE WHEN iou.wMType = 'IOU' AND iou.wIOUSource <> 'CAPITAL' THEN iou.wRealOutstanding_N ELSE 0 END AS wRealOutstanding_IO_N

		,CASE WHEN iou.wIOUSource = 'CAPITAL' AND iou.wMType = 'IOU' THEN iou.wRealOutstanding_OD ELSE 0 END AS wRealOutstanding_CAP_OD
		,CASE WHEN iou.wMType = 'CH' THEN iou.wRealOutstanding_OD ELSE 0 END AS wRealOutstanding_CH_OD
		,CASE WHEN iou.wMType = 'Y' THEN iou.wRealOutstanding_OD ELSE 0 END AS wRealOutstanding_Y_OD
		,CASE WHEN iou.wMType = 'F' THEN iou.wRealOutstanding_OD ELSE 0 END AS wRealOutstanding_F_OD
		,CASE WHEN iou.wMType = 'IOU' AND iou.wIOUSource <> 'CAPITAL' THEN iou.wRealOutstanding_OD ELSE 0 END AS wRealOutstanding_IO_OD
	
		FROM #tmpAgentCredit ac
		LEFT JOIN #tmpAgentIOU iou
		ON ac.wAgentCodeIn = iou.wAgentCodeIn
	)

	INSERT INTO #tmpAgentCredit_Dtl
	SELECT 
		ac.wAgentCodeIn
		,ac.wAgentLevel

		,ISNULL(ac.wURemark,'') AS wURemark

		,ISNULL(ac.wCreditAmt,0) AS wCreditAmt
		,ISNULL(ac.wCapitalAmt,0) AS wCapitalAmt
		,ISNULL(ac.wMthInterestAmt,0) AS wMthInterestAmt
		,ISNULL(ac.wCreditCapitalAmt,0) AS wCreditCapitalAmt
		,ISNULL(ac.wCashLoanAmt,0) AS wCashLoanAmt
		,ISNULL(ac.wMasterCasinoCreditAmt,0) AS wMasterCasinoCreditAmt
		,ISNULL(ac.wEXPCreditAmt,0) AS wEXPCreditAmt 
		,ISNULL(ac.wTTLEXPCreditAmt,0) AS wTTLEXPCreditAmt 
		,ISNULL(ac.wCreditAmtYellow,0) AS wCreditAmtYellow
		,ISNULL(ac.wCreditYellow_Type,1) AS wCreditYellow_Type
		,ISNULL(ac.wCreditAmtForeign,0) AS wCreditAmtForeign

		,ISNULL(ac.wFreezeAmt,0) AS wFreezeAmt
		,ISNULL(ac.wFreezeAmt,0) AS wTTLFreezeAmt

		,SUM(wIOUFreezeAmt) AS wIOUFreezeAmt
		,SUM(wIOUFreezeAmt_OD) AS wIOUFreezeAmt_OD

		,SUM(wTTLIOUFreezeAmt) AS wTTLIOUFreezeAmt
		,SUM(wTTLIOUFreezeAmt_OD) AS wTTLIOUFreezeAmt_OD

		,SUM(wOutstanding_CAP) AS wOutstanding_CAP
		,SUM(wOutstanding_IO) AS wOutstanding_IO
		,SUM(wOutstanding_CH) AS wOutstanding_CH
		,SUM(wOutstanding_Y) AS wOutstanding_Y
		,SUM(wOutstanding_Y_loan) AS wOutstanding_Y_loan	
		,SUM(wOutstanding_Y_Store) AS wOutstanding_Y_Store
		,SUM(wOutstanding_Y_NSettle) AS wOutstanding_Y_NSettle
		,SUM(wOutstanding_F) AS wOutstanding_F
		,SUM(wOutstanding_F_loan) AS wOutstanding_F_loan		
		,SUM(wOutstanding_F_Store) AS wOutstanding_F_Store
		,SUM(wOutstanding_F_NSettle) AS wOutstanding_F_NSettle	
	
		,SUM(wOutstanding_CAP_N) AS wOutstanding_CAP_N
		,SUM(wOutstanding_IO_N) AS wOutstanding_IO_N
		,SUM(wOutstanding_CH_N) AS wOutstanding_CH_N
		,SUM(wOutstanding_Y_N) AS wOutstanding_Y_N
		,SUM(wOutstanding_Y_N_loan) AS wOutstanding_Y_N_loan
		,SUM(wOutstanding_F_N) AS wOutstanding_F_N
		,SUM(wOutstanding_F_N_loan) AS wOutstanding_F_N_loan
	
		,SUM(wOutstanding_CAP_OD) AS wOutstanding_CAP_OD
		,SUM(wOutstanding_IO_OD) AS wOutstanding_IO_OD
		,SUM(wOutstanding_CH_OD) AS wOutstanding_CH_OD
		,SUM(wOutstanding_Y_OD) AS wOutstanding_Y_OD
		,SUM(wOutstanding_Y_OD_loan) AS wOutstanding_Y_OD_loan
		,SUM(wOutstanding_F_OD) AS wOutstanding_F_OD
		,SUM(wOutstanding_F_OD_loan) AS wOutstanding_F_OD_loan
					
		--------------------------------------------------------------------------------------

		,SUM(wTTLOutstanding_CAP) AS wTTLOutstanding_CAP
		,SUM(wTTLOutstanding_IO) AS wTTLOutstanding_IO
		,SUM(wTTLOutstanding_CH) AS wTTLOutstanding_CH
		,SUM(wTTLOutstanding_Y) AS wTTLOutstanding_Y
		,SUM(wTTLOutstanding_Y_loan) AS wTTLOutstanding_Y_loan
		,SUM(wTTLOutstanding_Y_Store) AS wTTLOutstanding_Y_Store
		,SUM(wTTLOutstanding_Y_NSettle) AS wTTLOutstanding_Y_NSettle
		,SUM(wTTLOutstanding_F) AS wTTLOutstanding_F
		,SUM(wTTLOutstanding_F_loan) AS wTTLOutstanding_F_loan
		,SUM(wTTLOutstanding_F_Store) AS wTTLOutstanding_F_Store
		,SUM(wTTLOutstanding_F_NSettle) AS wTTLOutstanding_F_NSettle

		,SUM(wTTLOutstanding_CAP_N) AS wTTLOutstanding_CAP_N
		,SUM(wTTLOutstanding_IO_N) AS wTTLOutstanding_IO_N
		,SUM(wTTLOutstanding_CH_N) AS wTTLOutstanding_CH_N
		,SUM(wTTLOutstanding_Y_N) AS wTTLOutstanding_Y_N
		,SUM(wTTLOutstanding_Y_N_loan) AS wTTLOutstanding_Y_N_loan
		,SUM(wTTLOutstanding_F_N) AS wTTLOutstanding_F_N
		,SUM(wTTLOutstanding_F_N_loan) AS wTTLOutstanding_F_N_loan

		,SUM(wTTLOutstanding_CAP_OD) AS wTTLOutstanding_CAP_OD
		,SUM(wTTLOutstanding_IO_OD) AS wTTLOutstanding_IO_OD
		,SUM(wTTLOutstanding_CH_OD) AS wTTLOutstanding_CH_OD
		,SUM(wTTLOutstanding_Y_OD) AS wTTLOutstanding_Y_OD
		,SUM(wTTLOutstanding_Y_OD_loan) AS wTTLOutstanding_Y_OD_loan
		,SUM(wTTLOutstanding_F_OD) AS wTTLOutstanding_F_OD
		,SUM(wTTLOutstanding_F_OD_loan) AS wTTLOutstanding_F_OD_loan
		
		--------------------------------------------------------------------------------------
	
		,SUM(wRealOutstanding_CAP) AS wRealOutstanding_CAP
		,SUM(wRealOutstanding_IO) AS wRealOutstanding_IO
		,SUM(wRealOutstanding_CH) AS wRealOutstanding_CH
		,SUM(wRealOutstanding_Y) AS wRealOutstanding_Y
		,SUM(wRealOutstanding_F) AS wOutstanding_F

		,SUM(wRealOutstanding_CAP_N) AS wRealOutstanding_CAP_N
		,SUM(wRealOutstanding_IO_N) AS wRealOutstanding_IO_N
		,SUM(wRealOutstanding_CH_N) AS wRealOutstanding_CH_N
		,SUM(wRealOutstanding_Y_N) AS wRealOutstanding_Y_N
		,SUM(wRealOutstanding_F_N) AS wOutstanding_F_N

		,SUM(wRealOutstanding_CAP_OD) AS wRealOutstanding_CAP_OD
		,SUM(wRealOutstanding_IO_OD) AS wRealOutstanding_IO_OD
		,SUM(wRealOutstanding_CH_OD) AS wRealOutstanding_CH_OD
		,SUM(wRealOutstanding_Y_OD) AS wRealOutstanding_Y_OD
		,SUM(wRealOutstanding_F_OD) AS wOutstanding_F_OD
	
	FROM cte_AgentCredit ac
	GROUP BY ac.wAgentCodeIn
		,ac.wAgentLevel
		,ac.wCreditAmt
		,ac.wCapitalAmt
		,ac.wMthInterestAmt
		,ac.wCreditCapitalAmt
		,ac.wCashLoanAmt
		,ac.wMasterCasinoCreditAmt
		,ac.wEXPCreditAmt
		,ac.wTTLEXPCreditAmt
		,ac.wCreditAmtYellow
		,ac.wCreditYellow_Type
		,ac.wCreditAmtForeign
		,ac.wFreezeAmt
		,ac.wURemark


	--SELECT * FROM #tmpAgentCredit_Dtl ORDER BY wAgentLevel

	--SELECT COUNT(*) FROM #tmpAgentLvl
	--SELECT COUNT(*) FROM #tmpAgentCredit_Dtl

	--Loop and Update Table
	DECLARE @sLoopCount INT = 12

	WHILE (@sLoopCount >= 0)
	BEGIN

		IF (SELECT COUNT(*) FROM #tmpAgentCredit_Dtl WHERE wAgentLevel = @sLoopCount) > 0 
		BEGIN

			--SELECT N'原DATA',* FROM #tmpAgentCredit_Dtl cd 
			--WHERE wAgentLevel = @sLoopCount
			--AND (cd.wRealOutstanding_CAP > 0 OR cd.wRealOutstanding_IO > 0 OR cd.wRealOutstanding_Y > 0 OR cd.wRealOutstanding_F > 0)

			--相同類Credit 對扣 (自己扣自己)
			UPDATE cd SET 
			--股本
			cd.wCapitalAmt = CASE WHEN wCapitalAmt >= wRealOutstanding_CAP THEN wCapitalAmt - wRealOutstanding_CAP ELSE 0 END
			,cd.wRealOutstanding_CAP = CASE WHEN wCapitalAmt >= wRealOutstanding_CAP THEN 0 ELSE wRealOutstanding_CAP - wCapitalAmt END
			--批額
			--月息
			--IOU
			,cd.wCreditCapitalAmt = CASE WHEN wCreditCapitalAmt >= wRealOutstanding_IO THEN wCreditCapitalAmt - wRealOutstanding_IO ELSE 0 END
			,cd.wRealOutstanding_IO = CASE WHEN wCreditCapitalAmt >= wRealOutstanding_IO THEN 0 ELSE wRealOutstanding_IO - wCreditCapitalAmt END
			--海外
			,cd.wCreditAmtForeign = CASE WHEN wCreditAmtForeign >= wRealOutstanding_F THEN wCreditAmtForeign - wRealOutstanding_F ELSE 0 END
			,cd.wRealOutstanding_F = CASE WHEN wCreditAmtForeign >= wRealOutstanding_F THEN 0 ELSE wRealOutstanding_F - wCreditAmtForeign END
			--營運
			,cd.wCreditAmtYellow = CASE WHEN wCreditAmtYellow >= wRealOutstanding_Y THEN wCreditAmtYellow - wRealOutstanding_Y ELSE 0 END
			,cd.wRealOutstanding_Y = CASE WHEN wCreditAmtYellow >= wRealOutstanding_Y THEN 0 ELSE wRealOutstanding_Y - wCreditAmtYellow END
			FROM #tmpAgentCredit_Dtl cd 
			WHERE wAgentLevel = @sLoopCount
			AND (cd.wRealOutstanding_CAP > 0 OR cd.wRealOutstanding_IO > 0 OR cd.wRealOutstanding_Y > 0 OR cd.wRealOutstanding_F > 0)
		
			--SELECT N'對扣相同CREDIT 類後',* FROM #tmpAgentCredit_Dtl cd 
			--WHERE wAgentLevel = @sLoopCount
			--AND (cd.wRealOutstanding_CAP > 0 OR cd.wRealOutstanding_IO > 0 OR cd.wRealOutstanding_Y > 0 OR cd.wRealOutstanding_F > 0)

			------------------------------------------------------------------------------------------------------------------
			--不同類扣數 次序為 股本>批額>月息>IOU
			DECLARE	@tmpAmt NUMERIC(18,4) = 0

			-- 股本
			UPDATE cd SET 
			@tmpAmt = CASE WHEN wCapitalAmt >= (wRealOutstanding_CAP + wRealOutstanding_IO + wRealOutstanding_F + CASE WHEN wCreditYellow_Type = 2 THEN 0 ELSE wRealOutstanding_Y END) 
			THEN wCapitalAmt - (wRealOutstanding_CAP + wRealOutstanding_IO + wRealOutstanding_F + CASE WHEN wCreditYellow_Type = 2 THEN 0 ELSE wRealOutstanding_Y END) ELSE 0 END 
			,cd.wCapitalAmt = @tmpAmt
		
			--股本
			,cd.wRealOutstanding_CAP = CASE WHEN wCapitalAmt >= wRealOutstanding_CAP THEN 0 ELSE wRealOutstanding_CAP - wCapitalAmt END
			--批額
			--月息
			--IOU
			,cd.wRealOutstanding_IO = CASE 
				WHEN wCapitalAmt - wRealOutstanding_CAP >= wRealOutstanding_IO THEN 0 
				WHEN wCapitalAmt - wRealOutstanding_CAP < 0 THEN wRealOutstanding_IO
				ELSE wRealOutstanding_IO - (wCapitalAmt - wRealOutstanding_CAP) END
			--海外
			,cd.wRealOutstanding_F = CASE 
				WHEN wCapitalAmt - wRealOutstanding_CAP - wRealOutstanding_IO >= wRealOutstanding_F THEN 0 
				WHEN wCapitalAmt - wRealOutstanding_CAP - wRealOutstanding_IO < 0 THEN wRealOutstanding_F
				ELSE wRealOutstanding_F - (wCapitalAmt - wRealOutstanding_CAP - wRealOutstanding_IO) END
			--營運
			,cd.wRealOutstanding_Y = CASE 
				WHEN wCreditYellow_Type = 2 THEN wRealOutstanding_Y
				WHEN wCapitalAmt - wRealOutstanding_CAP - wRealOutstanding_IO - wRealOutstanding_F >= wRealOutstanding_Y THEN 0 
				WHEN wCapitalAmt - wRealOutstanding_CAP - wRealOutstanding_IO - wRealOutstanding_F < 0 THEN wRealOutstanding_Y
				ELSE wRealOutstanding_Y - (wCapitalAmt - wRealOutstanding_CAP - wRealOutstanding_IO - wRealOutstanding_F) END
			FROM #tmpAgentCredit_Dtl cd 
			WHERE wAgentLevel = @sLoopCount
			AND (cd.wRealOutstanding_CAP > 0 OR cd.wRealOutstanding_IO > 0 OR cd.wRealOutstanding_F > 0 OR cd.wRealOutstanding_Y > 0) 
			AND wCapitalAmt > 0

			SET @tmpAmt = 0

			------------------------------------------------------------------------------------------------------------------
			-- 批額
			UPDATE cd SET 
			@tmpAmt = CASE WHEN wCreditAmt >= (wRealOutstanding_CAP + wRealOutstanding_IO + wRealOutstanding_F + CASE WHEN wCreditYellow_Type = 2 THEN 0 ELSE wRealOutstanding_Y END) 
			THEN wCreditAmt - (wRealOutstanding_CAP + wRealOutstanding_IO + wRealOutstanding_F + CASE WHEN wCreditYellow_Type = 2 THEN 0 ELSE wRealOutstanding_Y END) ELSE 0 END 
			,cd.wCreditAmt = @tmpAmt
		
			--股本
			,cd.wRealOutstanding_CAP = CASE WHEN wCreditAmt >= wRealOutstanding_CAP THEN 0 ELSE wRealOutstanding_CAP - wCreditAmt END
			--批額
			--月息
			--IOU
			,cd.wRealOutstanding_IO = CASE 
				WHEN wCreditAmt - wRealOutstanding_CAP >= wRealOutstanding_IO THEN 0 
				WHEN wCreditAmt - wRealOutstanding_CAP < 0 THEN wRealOutstanding_IO
				ELSE wRealOutstanding_IO - (wCreditAmt - wRealOutstanding_CAP) END
			--營運
			,cd.wRealOutstanding_F = CASE 
				WHEN wCreditAmt - wRealOutstanding_CAP - wRealOutstanding_IO >= wRealOutstanding_F THEN 0 
				WHEN wCreditAmt - wRealOutstanding_CAP - wRealOutstanding_IO < 0 THEN wRealOutstanding_F
				ELSE wRealOutstanding_F - (wCreditAmt - wRealOutstanding_CAP - wRealOutstanding_IO) END
			--海外
			,cd.wRealOutstanding_Y = CASE 
				WHEN wCreditYellow_Type = 2 THEN wRealOutstanding_Y
				WHEN wCreditAmt - wRealOutstanding_CAP - wRealOutstanding_IO - wRealOutstanding_F >= wRealOutstanding_Y THEN 0 
				WHEN wCreditAmt - wRealOutstanding_CAP - wRealOutstanding_IO - wRealOutstanding_F < 0 THEN wRealOutstanding_Y
				ELSE wRealOutstanding_Y - (wCreditAmt - wRealOutstanding_CAP - wRealOutstanding_IO - wRealOutstanding_F) END
			FROM #tmpAgentCredit_Dtl cd 
			WHERE wAgentLevel = @sLoopCount
			AND (cd.wRealOutstanding_CAP > 0 OR cd.wRealOutstanding_IO > 0 OR cd.wRealOutstanding_Y > 0 OR cd.wRealOutstanding_F > 0) 
			AND wCreditAmt > 0

			SET @tmpAmt = 0

			------------------------------------------------------------------------------------------------------------------
			-- 月息
			UPDATE cd SET 
			@tmpAmt = CASE WHEN wMthInterestAmt >= (wRealOutstanding_CAP + wRealOutstanding_IO + wRealOutstanding_F + CASE WHEN wCreditYellow_Type = 2 THEN 0 ELSE wRealOutstanding_Y END) 
			THEN wMthInterestAmt - (wRealOutstanding_CAP + wRealOutstanding_IO + wRealOutstanding_F + CASE WHEN wCreditYellow_Type = 2 THEN 0 ELSE wRealOutstanding_Y END) ELSE 0 END 
			,cd.wMthInterestAmt = @tmpAmt
		
			--股本
			,cd.wRealOutstanding_CAP = CASE WHEN wMthInterestAmt >= wRealOutstanding_CAP THEN 0 ELSE wRealOutstanding_CAP - wMthInterestAmt END
			--批額
			--月息
			--IOU
			,cd.wRealOutstanding_IO = CASE 
				WHEN wMthInterestAmt - wRealOutstanding_CAP >= wRealOutstanding_IO THEN 0 
				WHEN wMthInterestAmt - wRealOutstanding_CAP < 0 THEN wRealOutstanding_IO
				ELSE wRealOutstanding_IO - (wMthInterestAmt - wRealOutstanding_CAP) END
			--營運
			,cd.wRealOutstanding_F = CASE 
				WHEN wMthInterestAmt - wRealOutstanding_CAP - wRealOutstanding_IO >= wRealOutstanding_F THEN 0 
				WHEN wMthInterestAmt - wRealOutstanding_CAP - wRealOutstanding_IO < 0 THEN wRealOutstanding_F
				ELSE wRealOutstanding_F - (wMthInterestAmt - wRealOutstanding_CAP - wRealOutstanding_IO) END
			--海外
			,cd.wRealOutstanding_Y = CASE 
				WHEN wCreditYellow_Type = 2 THEN wRealOutstanding_Y
				WHEN wMthInterestAmt - wRealOutstanding_CAP - wRealOutstanding_IO - wRealOutstanding_F >= wRealOutstanding_Y THEN 0 
				WHEN wMthInterestAmt - wRealOutstanding_CAP - wRealOutstanding_IO - wRealOutstanding_F < 0 THEN wRealOutstanding_Y
				ELSE wRealOutstanding_Y - (wMthInterestAmt - wRealOutstanding_CAP - wRealOutstanding_IO - wRealOutstanding_F) END
			FROM #tmpAgentCredit_Dtl cd 
			WHERE wAgentLevel = @sLoopCount
			AND (cd.wRealOutstanding_CAP > 0 OR cd.wRealOutstanding_IO > 0 OR cd.wRealOutstanding_Y > 0 OR cd.wRealOutstanding_F > 0) 
			AND wMthInterestAmt > 0
		
			SET @tmpAmt = 0

			------------------------------------------------------------------------------------------------------------------
			-- IOU
			UPDATE cd SET 
			@tmpAmt = CASE WHEN wCreditCapitalAmt >= (wRealOutstanding_CAP + wRealOutstanding_IO + wRealOutstanding_F + CASE WHEN wCreditYellow_Type = 2 THEN 0 ELSE wRealOutstanding_Y END) 
			THEN wCreditCapitalAmt - (wRealOutstanding_CAP + wRealOutstanding_IO + wRealOutstanding_F + CASE WHEN wCreditYellow_Type = 2 THEN 0 ELSE wRealOutstanding_Y END) ELSE 0 END 
			,cd.wCreditCapitalAmt = @tmpAmt
		
			--股本
			,cd.wRealOutstanding_CAP = CASE WHEN wCreditCapitalAmt >= wRealOutstanding_CAP THEN 0 ELSE wRealOutstanding_CAP - wMthInterestAmt END
			--批額
			--月息
			--IOU
			,cd.wRealOutstanding_IO = CASE 
				WHEN wCreditCapitalAmt - wRealOutstanding_CAP >= wRealOutstanding_IO THEN 0 
				WHEN wCreditCapitalAmt - wRealOutstanding_CAP < 0 THEN wRealOutstanding_IO
				ELSE wRealOutstanding_IO - (wMthInterestAmt - wRealOutstanding_CAP) END
			--營運
			,cd.wRealOutstanding_F = CASE 
				WHEN wCreditCapitalAmt - wRealOutstanding_CAP - wRealOutstanding_IO >= wRealOutstanding_F THEN 0 
				WHEN wCreditCapitalAmt - wRealOutstanding_CAP - wRealOutstanding_IO < 0 THEN wRealOutstanding_F
				ELSE wRealOutstanding_F - (wMthInterestAmt - wRealOutstanding_CAP - wRealOutstanding_IO) END
			--海外
			,cd.wRealOutstanding_Y = CASE 
				WHEN wCreditYellow_Type = 2 THEN wRealOutstanding_Y
				WHEN wCreditCapitalAmt - wRealOutstanding_CAP - wRealOutstanding_IO - wRealOutstanding_F >= wRealOutstanding_Y THEN 0 
				WHEN wCreditCapitalAmt - wRealOutstanding_CAP - wRealOutstanding_IO - wRealOutstanding_F < 0 THEN wRealOutstanding_Y
				ELSE wRealOutstanding_Y - (wMthInterestAmt - wRealOutstanding_CAP - wRealOutstanding_IO - wRealOutstanding_F) END
			FROM #tmpAgentCredit_Dtl cd 
			WHERE wAgentLevel = @sLoopCount
			AND (cd.wRealOutstanding_CAP > 0 OR cd.wRealOutstanding_IO > 0 OR cd.wRealOutstanding_Y > 0 OR cd.wRealOutstanding_F > 0) 
			AND wCreditCapitalAmt > 0
		
			--SELECT N'對扣不同類後',* FROM #tmpAgentCredit_Dtl cd 
			--WHERE wAgentLevel = @sLoopCount
			--AND (cd.wRealOutstanding_CAP > 0 OR cd.wRealOutstanding_IO > 0 OR cd.wRealOutstanding_Y > 0 OR cd.wRealOutstanding_F > 0)


			--UPDATE 未過期/過期數
			UPDATE cd SET
		
			cd.wRealOutstanding_CAP_N = CASE WHEN cd.wRealOutstanding_CAP >= cd.wRealOutstanding_CAP_N THEN cd.wRealOutstanding_CAP_N ELSE cd.wRealOutstanding_CAP END 
			,cd.wRealOutstanding_IO_N = CASE WHEN cd.wRealOutstanding_IO >= cd.wRealOutstanding_IO_N THEN cd.wRealOutstanding_IO_N ELSE cd.wRealOutstanding_IO END
			,cd.wRealOutstanding_CH_N = CASE WHEN cd.wRealOutstanding_CH >= cd.wRealOutstanding_CH_N THEN cd.wRealOutstanding_CH_N ELSE cd.wRealOutstanding_CH END
			,cd.wRealOutstanding_Y_N = CASE WHEN cd.wRealOutstanding_Y >= cd.wRealOutstanding_Y_N THEN cd.wRealOutstanding_Y_N ELSE cd.wRealOutstanding_Y END
			,cd.wRealOutstanding_F_N = CASE WHEN cd.wRealOutstanding_F >= cd.wRealOutstanding_F_N THEN cd.wRealOutstanding_F_N ELSE cd.wRealOutstanding_F END

			,cd.wRealOutstanding_CAP_OD = CASE WHEN cd.wRealOutstanding_CAP - cd.wRealOutstanding_CAP_N > 0 THEN cd.wRealOutstanding_CAP - cd.wRealOutstanding_CAP_N ELSE 0 END
			,cd.wRealOutstanding_IO_OD = CASE WHEN cd.wRealOutstanding_IO - cd.wRealOutstanding_IO_N > 0 THEN cd.wRealOutstanding_IO - cd.wRealOutstanding_IO_N ELSE 0 END
			,cd.wRealOutstanding_CH_OD = CASE WHEN cd.wRealOutstanding_CH - cd.wRealOutstanding_CH_N > 0 THEN cd.wRealOutstanding_CH - cd.wRealOutstanding_CH_N ELSE 0 END
			,cd.wRealOutstanding_Y_OD = CASE WHEN cd.wRealOutstanding_Y - cd.wRealOutstanding_Y_N > 0 THEN cd.wRealOutstanding_Y - cd.wRealOutstanding_Y_N ELSE 0 END
			,cd.wRealOutstanding_F_OD = CASE WHEN cd.wRealOutstanding_F - cd.wRealOutstanding_F_N > 0 THEN cd.wRealOutstanding_F - cd.wRealOutstanding_F_N ELSE 0 END

			FROM #tmpAgentCredit_Dtl cd 
			WHERE wAgentLevel = @sLoopCount


			------------------------------------------------------------------------------------------------------------------
			-- JOIN to up lv agent

			;WITH cte_downAgent AS (
				SELECT lv.wUpLvlAgentCodeIn, cd.* 
				FROM #tmpAgentCredit_Dtl cd 
				INNER JOIN #tmpAgentLvl lv
				ON cd.wAgentCodeIn = lv.wAgentCodeIn
				WHERE cd.wAgentLevel = @sLoopCount
				AND (cd.wRealOutstanding_CAP > 0 OR cd.wRealOutstanding_IO > 0 OR cd.wRealOutstanding_Y > 0 OR cd.wRealOutstanding_F > 0
				OR cd.wTTLOutstanding_CAP > 0 OR cd.wTTLOutstanding_IO > 0 OR cd.wTTLOutstanding_Y > 0 OR cd.wTTLOutstanding_F > 0 
				OR cd.wTTLFreezeAmt > 0)
			), cte_downAgent_Sum AS (
				SELECT wUpLvlAgentCodeIn
				, SUM(wTTLFreezeAmt) AS wTTLFreezeAmt

				, SUM(wTTLIOUFreezeAmt) AS wTTLIOUFreezeAmt
				, SUM(wTTLIOUFreezeAmt_OD) AS wTTLIOUFreezeAmt_OD

				, SUM(wTTLOutstanding_CAP) AS wTTLOutstanding_CAP 
				, SUM(wTTLOutstanding_IO) AS wTTLOutstanding_IO
				, SUM(wTTLOutstanding_Y) AS wTTLOutstanding_Y
				, SUM(wTTLOutstanding_F) AS wTTLOutstanding_F
					   
				, SUM(wTTLOutstanding_CAP_N) AS wTTLOutstanding_CAP_N 
				, SUM(wTTLOutstanding_IO_N) AS wTTLOutstanding_IO_N
				, SUM(wTTLOutstanding_Y_N) AS wTTLOutstanding_Y_N
				, SUM(wTTLOutstanding_F_N) AS wTTLOutstanding_F_N
					   
				, SUM(wTTLOutstanding_CAP_OD) AS wTTLOutstanding_CAP_OD 
				, SUM(wTTLOutstanding_IO_OD) AS wTTLOutstanding_IO_OD
				, SUM(wTTLOutstanding_Y_OD) AS wTTLOutstanding_Y_OD
				, SUM(wTTLOutstanding_F_OD) AS wTTLOutstanding_F_OD

				, SUM(wTTLOutstanding_Y_loan) AS wTTLOutstanding_Y_loan
				, SUM(wTTLOutstanding_Y_N_loan) AS wTTLOutstanding_Y_N_loan
				, SUM(wTTLOutstanding_Y_OD_loan) AS wTTLOutstanding_Y_OD_loan
				, SUM(wTTLOutstanding_Y_Store) AS wTTLOutstanding_Y_Store
				, SUM(wTTLOutstanding_Y_NSettle) AS wTTLOutstanding_Y_NSettle
				  
				, SUM(wTTLOutstanding_F_loan) AS wTTLOutstanding_F_loan
				, SUM(wTTLOutstanding_F_N_loan) AS wTTLOutstanding_F_N_loan
				, SUM(wTTLOutstanding_F_OD_loan) AS wTTLOutstanding_F_OD_loan
				, SUM(wTTLOutstanding_F_Store) AS wTTLOutstanding_F_Store
				, SUM(wTTLOutstanding_F_NSettle) AS wTTLOutstanding_F_NSettle	
				------------------------------------------------------------
				
				, SUM(wRealOutstanding_CAP) AS wRealOutstanding_CAP 
				, SUM(wRealOutstanding_IO) AS wRealOutstanding_IO
				, SUM(wRealOutstanding_Y) AS wRealOutstanding_Y
				, SUM(wRealOutstanding_F) AS wRealOutstanding_F

				, SUM(wRealOutstanding_CAP_N) AS wRealOutstanding_CAP_N 
				, SUM(wRealOutstanding_IO_N) AS wRealOutstanding_IO_N
				, SUM(wRealOutstanding_Y_N) AS wRealOutstanding_Y_N
				, SUM(wRealOutstanding_F_N) AS wRealOutstanding_F_N

				, SUM(wRealOutstanding_CAP_OD) AS wRealOutstanding_CAP_OD 
				, SUM(wRealOutstanding_IO_OD) AS wRealOutstanding_IO_OD
				, SUM(wRealOutstanding_Y_OD) AS wRealOutstanding_Y_OD
				, SUM(wRealOutstanding_F_OD) AS wRealOutstanding_F_OD
				FROM cte_downAgent
				GROUP BY wUpLvlAgentCodeIn
			)

			UPDATE cd SET 
			cd.wTTLFreezeAmt = cd.wTTLFreezeAmt + da.wTTLFreezeAmt

			,cd.wTTLIOUFreezeAmt = cd.wTTLIOUFreezeAmt + da.wTTLIOUFreezeAmt
			,cd.wTTLIOUFreezeAmt_OD = cd.wTTLIOUFreezeAmt_OD + da.wTTLIOUFreezeAmt_OD

			,cd.wTTLOutstanding_CAP = cd.wTTLOutstanding_CAP + da.wTTLOutstanding_CAP
			,cd.wTTLOutstanding_IO = cd.wTTLOutstanding_IO + da.wTTLOutstanding_IO
			,cd.wTTLOutstanding_Y = cd.wTTLOutstanding_Y + da.wTTLOutstanding_Y
			,cd.wTTLOutstanding_F = cd.wTTLOutstanding_F + da.wTTLOutstanding_F
		
			,cd.wTTLOutstanding_CAP_N = cd.wTTLOutstanding_CAP_N + da.wTTLOutstanding_CAP_N
			,cd.wTTLOutstanding_IO_N = cd.wTTLOutstanding_IO_N + da.wTTLOutstanding_IO_N
			,cd.wTTLOutstanding_Y_N = cd.wTTLOutstanding_Y_N + da.wTTLOutstanding_Y_N
			,cd.wTTLOutstanding_F_N = cd.wTTLOutstanding_F_N + da.wTTLOutstanding_F_N

			,cd.wTTLOutstanding_CAP_OD = cd.wTTLOutstanding_CAP_OD + da.wTTLOutstanding_CAP_OD
			,cd.wTTLOutstanding_IO_OD = cd.wTTLOutstanding_IO_OD + da.wTTLOutstanding_IO_OD
			,cd.wTTLOutstanding_Y_OD = cd.wTTLOutstanding_Y_OD + da.wTTLOutstanding_Y_OD
			,cd.wTTLOutstanding_F_OD = cd.wTTLOutstanding_F_OD + da.wTTLOutstanding_F_OD

			,cd.wTTLOutstanding_Y_loan = cd.wTTLOutstanding_Y_loan + da.wTTLOutstanding_Y_loan
			,cd.wTTLOutstanding_Y_N_loan = cd.wTTLOutstanding_Y_N_loan + da.wTTLOutstanding_Y_N_loan
			,cd.wTTLOutstanding_Y_OD_loan = cd.wTTLOutstanding_Y_OD_loan + da.wTTLOutstanding_Y_OD_loan
			,cd.wTTLOutstanding_Y_Store = cd.wTTLOutstanding_Y_Store + da.wTTLOutstanding_Y_Store
			,cd.wTTLOutstanding_Y_NSettle = cd.wTTLOutstanding_Y_NSettle + da.wTTLOutstanding_Y_NSettle
								
			,cd.wTTLOutstanding_F_loan = cd.wTTLOutstanding_F_loan + da.wTTLOutstanding_F_loan
			,cd.wTTLOutstanding_F_N_loan = cd.wTTLOutstanding_F_N_loan + da.wTTLOutstanding_F_N_loan
			,cd.wTTLOutstanding_F_OD_loan = cd.wTTLOutstanding_F_OD_loan + da.wTTLOutstanding_F_OD_loan
			,cd.wTTLOutstanding_F_Store = cd.wTTLOutstanding_F_Store + da.wTTLOutstanding_F_Store
			,cd.wTTLOutstanding_F_NSettle = cd.wTTLOutstanding_F_NSettle + da.wTTLOutstanding_F_NSettle

			,cd.wRealOutstanding_CAP = cd.wRealOutstanding_CAP + da.wRealOutstanding_CAP
			,cd.wRealOutstanding_IO = cd.wRealOutstanding_IO + da.wRealOutstanding_IO
			,cd.wRealOutstanding_Y = cd.wRealOutstanding_Y + da.wRealOutstanding_Y
			,cd.wRealOutstanding_F = cd.wRealOutstanding_F + da.wRealOutstanding_F

			,cd.wRealOutstanding_CAP_N = cd.wRealOutstanding_CAP_N + da.wRealOutstanding_CAP_N
			,cd.wRealOutstanding_IO_N = cd.wRealOutstanding_IO_N + da.wRealOutstanding_IO_N
			,cd.wRealOutstanding_Y_N = cd.wRealOutstanding_Y_N + da.wRealOutstanding_Y_N
			,cd.wRealOutstanding_F_N = cd.wRealOutstanding_F_N + da.wRealOutstanding_F_N

			,cd.wRealOutstanding_CAP_OD = cd.wRealOutstanding_CAP_OD + da.wRealOutstanding_CAP_OD
			,cd.wRealOutstanding_IO_OD = cd.wRealOutstanding_IO_OD + da.wRealOutstanding_IO_OD
			,cd.wRealOutstanding_Y_OD = cd.wRealOutstanding_Y_OD + da.wRealOutstanding_Y_OD
			,cd.wRealOutstanding_F_OD = cd.wRealOutstanding_F_OD + da.wRealOutstanding_F_OD
			FROM cte_downAgent_Sum da
			INNER JOIN #tmpAgentCredit_Dtl cd
			ON da.wUpLvlAgentCodeIn = cd.wAgentCodeIn
		
			------------------------------------------------------------------------------------------------------------------------

				INSERT INTO #ResultData
						( wAgentCodeIn ,
						  wAgentCode ,
						  wAgentCode_Display ,
						  wCName ,
						  wAgentLevel ,

						  wURemark ,

						  wUpLvlAgentCodeIn ,
						  wUpLvlAgentCode_Display ,
						  wUpLvlCName ,
						  	
						  wCreditAmt ,
						  wCapitalAmt ,
						  wMthInterestAmt ,
						  wCreditCapitalAmt ,
						  wCashLoanAmt ,
						  wMasterCasinoCreditAmt ,
						  wEXPCreditAmt ,
						  wTTLEXPCreditAmt ,
						  wCreditAmtYellow ,
						  wCreditAmtForeign ,
						  
						  wFreezeAmt ,
						  wTTLFreezeAmt,
						  
						  wIOUFreezeAmt ,
						  wIOUFreezeAmt_OD ,

						  wTTLIOUFreezeAmt ,
						  wTTLIOUFreezeAmt_OD ,
						  
						  wOutstanding_CAP ,
						  wOutstanding_IO ,
						  wOutstanding_CH ,
						  wOutstanding_Y ,
						  wOutstanding_Y_loan ,
						  wOutstanding_Y_Store ,
						  wOutstanding_Y_NSettle ,
						  wOutstanding_F ,
						  wOutstanding_F_loan ,
						  wOutstanding_F_Store ,
						  wOutstanding_F_NSettle ,
						  wOutstanding_CAP_N ,
						  wOutstanding_IO_N ,
						  wOutstanding_CH_N ,
						  wOutstanding_Y_N ,
						  wOutstanding_Y_N_loan ,
						  wOutstanding_F_N ,
						  wOutstanding_F_N_loan ,
						  wOutstanding_CAP_OD ,
						  wOutstanding_IO_OD ,
						  wOutstanding_CH_OD ,
						  wOutstanding_Y_OD ,
						  wOutstanding_Y_OD_loan ,
						  wOutstanding_F_OD ,
						  wOutstanding_F_OD_loan ,

						  ----------------------------------

						  wTTLOutstanding_CAP ,
						  wTTLOutstanding_IO ,
						  wTTLOutstanding_CH ,
						  wTTLOutstanding_Y ,
						  wTTLOutstanding_Y_loan ,
						  wTTLOutstanding_Y_Store ,
						  wTTLOutstanding_Y_NSettle ,
						  wTTLOutstanding_F ,
						  wTTLOutstanding_F_loan ,
						  wTTLOutstanding_F_Store ,
						  wTTLOutstanding_F_NSettle ,
						  wTTLOutstanding_CAP_N ,
						  wTTLOutstanding_IO_N ,
						  wTTLOutstanding_CH_N ,
						  wTTLOutstanding_Y_N ,
						  wTTLOutstanding_Y_N_loan ,
						  wTTLOutstanding_F_N ,
						  wTTLOutstanding_F_N_loan ,
						  wTTLOutstanding_CAP_OD ,
						  wTTLOutstanding_IO_OD ,
						  wTTLOutstanding_CH_OD ,
						  wTTLOutstanding_Y_OD ,
						  wTTLOutstanding_Y_OD_loan ,
						  wTTLOutstanding_F_OD ,
						  wTTLOutstanding_F_OD_loan ,

						  ----------------------------------

						  wRealOutstanding_CAP ,
						  wRealOutstanding_IO ,
						  wRealOutstanding_CH ,
						  wRealOutstanding_Y ,
						  wRealOutstanding_F ,
						  wRealOutstanding_CAP_N ,
						  wRealOutstanding_IO_N ,
						  wRealOutstanding_CH_N ,
						  wRealOutstanding_Y_N ,
						  wRealOutstanding_F_N ,
						  wRealOutstanding_CAP_OD ,
						  wRealOutstanding_IO_OD ,
						  wRealOutstanding_CH_OD ,
						  wRealOutstanding_Y_OD ,
						  wRealOutstanding_F_OD
						)
			
				SELECT 
				cd.wAgentCodeIn	
				,ag.wAgentCode
				,ag.wAgentCode_Display	 	
				,ag.wCName
				,cd.wAgentLevel		

				,cd.wURemark

				,ag.wUpLvlAgentCodeIn 
				,lvag.wAgentCode_Display AS wUpLvlAgentCode_Display
				,lvag.wCName AS wUpLvlCName
			 	
				,cd.wCreditAmt 
				,cd.wCapitalAmt 
				,cd.wMthInterestAmt 
				,cd.wCreditCapitalAmt
				,cd.wCashLoanAmt
				,cd.wMasterCasinoCreditAmt 
				,cd.wEXPCreditAmt
				,cd.wTTLEXPCreditAmt
				,cd.wCreditAmtYellow 
				,cd.wCreditAmtForeign  	

				,cd.wFreezeAmt
				,cd.wTTLFreezeAmt
				
				,cd.wIOUFreezeAmt
				,cd.wIOUFreezeAmt_OD

				,cd.wTTLIOUFreezeAmt
				,cd.wTTLIOUFreezeAmt_OD
				
				,cd.wOutstanding_CAP  		
				,cd.wOutstanding_IO
				,cd.wOutstanding_CH 		
				,cd.wOutstanding_Y 
				,cd.wOutstanding_Y_loan 
				,cd.wOutstanding_Y_Store 
				,cd.wOutstanding_Y_NSettle
				,cd.wOutstanding_F 
				,cd.wOutstanding_F_loan 
				,cd.wOutstanding_F_Store 
				,cd.wOutstanding_F_NSettle
				,cd.wOutstanding_CAP_N 
				,cd.wOutstanding_IO_N 
				,cd.wOutstanding_CH_N 
				,cd.wOutstanding_Y_N 
				,cd.wOutstanding_Y_N_loan 
				,cd.wOutstanding_F_N 
				,cd.wOutstanding_F_N_loan 
				,cd.wOutstanding_CAP_OD 
				,cd.wOutstanding_IO_OD 
				,cd.wOutstanding_CH_OD 
				,cd.wOutstanding_Y_OD
				,cd.wOutstanding_Y_OD_loan 
				,cd.wOutstanding_F_OD 
				,cd.wOutstanding_F_OD_loan

				------------------------------------

				,cd.wTTLOutstanding_CAP  		
				,cd.wTTLOutstanding_IO
				,cd.wTTLOutstanding_CH 		
				,cd.wTTLOutstanding_Y
				,cd.wTTLOutstanding_Y_loan 
				,cd.wTTLOutstanding_Y_Store 
				,cd.wTTLOutstanding_Y_NSettle  		
				,cd.wTTLOutstanding_F
				,cd.wTTLOutstanding_F_loan 
				,cd.wTTLOutstanding_F_Store 
				,cd.wTTLOutstanding_F_NSettle 
				,cd.wTTLOutstanding_CAP_N 
				,cd.wTTLOutstanding_IO_N 
				,cd.wTTLOutstanding_CH_N 
				,cd.wTTLOutstanding_Y_N 
				,cd.wTTLOutstanding_Y_N_loan 
				,cd.wTTLOutstanding_F_N 
				,cd.wTTLOutstanding_F_N_loan 
				,cd.wTTLOutstanding_CAP_OD 
				,cd.wTTLOutstanding_IO_OD 
				,cd.wTTLOutstanding_CH_OD 
				,cd.wTTLOutstanding_Y_OD
				,cd.wTTLOutstanding_Y_OD_loan 
				,cd.wTTLOutstanding_F_OD 
				,cd.wTTLOutstanding_F_OD_loan

				------------------------------------
			
				,cd.wRealOutstanding_CAP 
				,cd.wRealOutstanding_IO
				,cd.wRealOutstanding_CH 
				,cd.wRealOutstanding_Y 
				,cd.wRealOutstanding_F 
				,cd.wRealOutstanding_CAP_N 
				,cd.wRealOutstanding_IO_N 
				,cd.wRealOutstanding_CH_N 
				,cd.wRealOutstanding_Y_N 
				,cd.wRealOutstanding_F_N 
				,cd.wRealOutstanding_CAP_OD 
				,cd.wRealOutstanding_IO_OD 
				,cd.wRealOutstanding_CH_OD 
				,cd.wRealOutstanding_Y_OD 
				,cd.wRealOutstanding_F_OD

				FROM #tmpAgentCredit_Dtl cd 
				INNER JOIN dbo.mAgent ag
				ON cd.wAgentCodeIn = ag.wAgentCodeIn
				INNER JOIN dbo.mAgent lvag
				ON ag.wUpLvlAgentCodeIn = lvag.wAgentCodeIn
				WHERE cd.wAgentLevel = @sLoopCount - 1		
			
			------------------------------------------------------------------------------------------------------------------------

			--扣減自己CREDIT 前 Agent Only
			--IF	(SELECT TOP 1 wAgentCodeIn FROM #tmpAgentCredit_Dtl cd WHERE wAgentLevel = @sLoopCount - 1) = @pAgentCodeIn
			--BEGIN

			--	SELECT N'扣減自己CREDIT 前',
		
			--	wAgentCodeIn		 	
			--	,wAgentLevel		 	

			--	,wCreditAmt = wCreditAmt / 10000
			--	,wCapitalAmt = wCapitalAmt / 10000
			--	,wMthInterestAmt = wMthInterestAmt / 10000
			--	,wCreditCapitalAmt = wCreditCapitalAmt / 10000
			--	,wCashLoanAmt = wCashLoanAmt / 10000
			--	,wMasterCasinoCreditAmt = wMasterCasinoCreditAmt / 10000
			--	,wCreditAmtYellow = wCreditAmtYellow / 10000
			--	,wCreditAmtForeign = wCreditAmtForeign / 10000 	
		
			--	,(wRealOutstanding_CAP + wRealOutstanding_IO) / 10000 AS wRealOutstanding
			--	,wRealOutstanding_CAP = wRealOutstanding_CAP / 10000 		
			--	,wRealOutstanding_IO = wRealOutstanding_IO / 10000		
			--	,wRealOutstanding_Y = wRealOutstanding_Y / 10000 		
			--	,wRealOutstanding_F = wRealOutstanding_F / 10000

			--	FROM #tmpAgentCredit_Dtl cd 
			--	WHERE wAgentLevel = @sLoopCount - 1		
			--	AND (cd.wRealOutstanding_CAP > 0 OR cd.wRealOutstanding_IO > 0 OR cd.wRealOutstanding_Y > 0 OR cd.wRealOutstanding_F > 0)
			
			--END
	
			------------------------------------------------------------------------------------------------------------------------

		END

		SET @sLoopCount = @sLoopCount -1
	END
	
	IF (@pIsUpAgent = 'Y')
	BEGIN

		DECLARE @sAgentLv INT = (SELECT wAgentLevel FROM dbo.mAgent WHERE wAgentCodeIn = @pAgentCodeIn)

		;WITH cteLvAgent AS (SELECT wLvlAgentCodeIn FROM dbo.mAgentLevel WHERE wAgentCodeIn = @pAgentCodeIn)
		, cteDnLvAgent AS (SELECT wAgentCodeIn, wAgentLevel - 1 AS wDnAgentLevel, wLvlAgentCodeIn FROM dbo.mAgentLevel WHERE wAgentCodeIn = @pAgentCodeIn)
		
		SELECT rd.*, dn.wLvlAgentCodeIn AS wDnLvlAgentCodeIn 
		FROM #ResultData rd 
		INNER JOIN cteLvAgent la
		ON rd.wAgentCodeIn = la.wLvlAgentCodeIn
		LEFT JOIN cteDnLvAgent dn 
		ON rd.wAgentLevel = dn.wDnAgentLevel
		ORDER by rd.wAgentLevel DESC
        
	END
	ELSE
	BEGIN
		SELECT *, @pAgentCodeIn AS wDnLvlAgentCodeIn FROM #ResultData WHERE wAgentCodeIn = @pAgentCodeIn
	END
	
	-----------------------------------------------------------------------------CHECKING --------------------------------------------------------------------------------

	DECLARE @base int = 10000
	
	--SELECT N'全線Credit'	
	--,FORMAT(SUM(wFreezeAmt) / @base,'0.##') AS wFreezeAmt
	--,FORMAT(SUM(wOutstanding_CAP) / @base,'0.##') AS wOutstanding_CAP
	--,FORMAT(SUM(wOutstanding_IO) / @base,'0.##') AS wOutstanding_IO
	--,FORMAT(SUM(wOutstanding_CAP + wOutstanding_IO) / @base,'0.##') AS wOutstanding_TTL
	--,FORMAT(SUM(wOutstanding_CAP + wOutstanding_IO - wMthInterestAmt) / @base,'0.##') AS wOutstanding_TTL_Mth
	--,FORMAT(SUM(wOutstanding_CH) / @base,'0.##') AS wOutstanding_CH
	--,FORMAT(SUM(wOutstanding_Y) / @base,'0.##') AS wOutstanding_Y
	--,FORMAT(SUM(wOutstanding_F) / @base,'0.##') AS wOutstanding_F
	--FROM #ResultData 

	--SELECT N'本人Credit'
	--,FORMAT(wFreezeAmt / @base,'0.##') AS wFreezeAmt
	--,FORMAT(wCapitalAmt / @base,'0.##') AS wCapitalAmt
	--,FORMAT(wMthInterestAmt / @base,'0.##') AS wMthInterestAmt
	--,FORMAT(wFreezeAmt / @base,'0.##') AS wFreezeAmt
	--,FORMAT(wMasterCasinoCreditAmt / @base,'0.##') AS wMasterCasinoCreditAmt
	--,FORMAT(wCreditAmt / @base,'0.##') AS wCreditAmt
	--,FORMAT(wCreditCapitalAmt / @base,'0.##') AS wCreditCapitalAmt
	--,FORMAT(wCashLoanAmt / @base,'0.##') AS wCashLoanAmt
	--,FORMAT(wCreditAmtYellow / @base,'0.##') AS wCreditAmtYellow
	--,FORMAT(wCreditAmtForeign / @base,'0.##') AS wCreditAmtForeign
	--FROM #ResultData 
	--WHERE wAgentCodeIn = @pAgentCodeIn

	--SELECT N'本人M數'
	--,FORMAT(wOutstanding_CAP / @base,'0.##') AS wOutstanding_CAP
	--,FORMAT(wOutstanding_IO / @base,'0.##') AS wOutstanding_IO
	--,FORMAT(wOutstanding_CH / @base,'0.##') AS wOutstanding_CH
	--,FORMAT(wOutstanding_Y / @base,'0.##') AS wOutstanding_Y
	--,FORMAT(wOutstanding_F / @base,'0.##') AS wOutstanding_F

	--,FORMAT(wOutstanding_CAP_N / @base,'0.##') AS wOutstanding_CAP_N
	--,FORMAT(wOutstanding_IO_N / @base,'0.##') AS wOutstanding_IO_N
	--,FORMAT(wOutstanding_CH_N / @base,'0.##') AS wOutstanding_CH_N
	--,FORMAT(wOutstanding_Y_N / @base,'0.##') AS wOutstanding_Y_N
	--,FORMAT(wOutstanding_F_N / @base,'0.##') AS wOutstanding_F_N

	--,FORMAT(wOutstanding_CAP_OD / @base,'0.##') AS wOutstanding_CAP_OD
	--,FORMAT(wOutstanding_IO_OD / @base,'0.##') AS wOutstanding_IO_OD
	--,FORMAT(wOutstanding_CH_OD / @base,'0.##') AS wOutstanding_CH_OD
	--,FORMAT(wOutstanding_Y_OD / @base,'0.##') AS wOutstanding_Y_OD
	--,FORMAT(wOutstanding_F_OD / @base,'0.##') AS wOutstanding_F_OD
	--FROM #ResultData 
	--WHERE wAgentCodeIn = @pAgentCodeIn

	--SELECT N'全線M數'
	--,FORMAT(wTTLOutstanding_CAP / @base,'0.##') AS wOutstanding_CAP
	--,FORMAT(wTTLOutstanding_IO / @base,'0.##') AS wOutstanding_IO
	--,FORMAT(wTTLOutstanding_CH / @base,'0.##') AS wOutstanding_CH
	--,FORMAT(wTTLOutstanding_Y / @base,'0.##') AS wOutstanding_Y
	--,FORMAT(wTTLOutstanding_F / @base,'0.##') AS wOutstanding_F

	--,FORMAT(wTTLOutstanding_CAP_N / @base,'0.##') AS wOutstanding_CAP_N
	--,FORMAT(wTTLOutstanding_IO_N / @base,'0.##') AS wOutstanding_IO_N
	--,FORMAT(wTTLOutstanding_CH_N / @base,'0.##') AS wOutstanding_CH_N
	--,FORMAT(wTTLOutstanding_Y_N / @base,'0.##') AS wOutstanding_Y_N
	--,FORMAT(wTTLOutstanding_F_N / @base,'0.##') AS wOutstanding_F_N

	--,FORMAT(wTTLOutstanding_CAP_OD / @base,'0.##') AS wOutstanding_CAP_OD
	--,FORMAT(wTTLOutstanding_IO_OD / @base,'0.##') AS wOutstanding_IO_OD
	--,FORMAT(wTTLOutstanding_CH_OD / @base,'0.##') AS wOutstanding_CH_OD
	--,FORMAT(wTTLOutstanding_Y_OD / @base,'0.##') AS wOutstanding_Y_OD
	--,FORMAT(wTTLOutstanding_F_OD / @base,'0.##') AS wOutstanding_F_OD
	--FROM #ResultData 
	--WHERE wAgentCodeIn = @pAgentCodeIn

	--SELECT N'全線M數(已扣)'
	--,FORMAT(wRealOutstanding_CAP / @base,'0.##') AS wOutstanding_CAP
	--,FORMAT(wRealOutstanding_IO / @base,'0.##') AS wOutstanding_IO
	--,FORMAT(wRealOutstanding_CH / @base,'0.##') AS wOutstanding_CH
	--,FORMAT(wRealOutstanding_Y / @base,'0.##') AS wOutstanding_Y
	--,FORMAT(wRealOutstanding_F / @base,'0.##') AS wOutstanding_F
	
	--,FORMAT(wRealOutstanding_CAP_N / @base,'0.##') AS wOutstanding_CAP_N
	--,FORMAT(wRealOutstanding_IO_N / @base,'0.##') AS wOutstanding_IO_N
	--,FORMAT(wRealOutstanding_CH_N / @base,'0.##') AS wOutstanding_CH_N
	--,FORMAT(wRealOutstanding_Y_N / @base,'0.##') AS wOutstanding_Y_N
	--,FORMAT(wRealOutstanding_F_N / @base,'0.##') AS wOutstanding_F_N

	--,FORMAT(wRealOutstanding_CAP_OD / @base,'0.##') AS wOutstanding_CAP_OD
	--,FORMAT(wRealOutstanding_IO_OD / @base,'0.##') AS wOutstanding_IO_OD
	--,FORMAT(wRealOutstanding_CH_OD / @base,'0.##') AS wOutstanding_CH_OD
	--,FORMAT(wRealOutstanding_Y_OD / @base,'0.##') AS wOutstanding_Y_OD
	--,FORMAT(wRealOutstanding_F_OD / @base,'0.##') AS wOutstanding_F_OD
	--FROM #ResultData 
	--WHERE wAgentCodeIn = @pAgentCodeIn

	--SELECT  N'個人 海外'
	--,FORMAT(wOutstanding_F / @base,'0.##') AS wOutstanding_F 
	--,FORMAT(wOutstanding_F_loan / @base,'0.##') AS wOutstanding_F_loan 
	--,FORMAT(wOutstanding_F_Store / @base,'0.##') AS wOutstanding_F_Store 
	--,FORMAT(wOutstanding_F_NSettle / @base,'0.##') AS wOutstanding_F_NSettle

	--,FORMAT(wOutstanding_F_N / @base,'0.##') AS wOutstanding_F_N 
	--,FORMAT(wOutstanding_F_N_loan / @base,'0.##') AS wOutstanding_F_N_loan 

	--,FORMAT(wOutstanding_F_OD / @base,'0.##') AS wOutstanding_F_OD 
	--,FORMAT(wOutstanding_F_OD_loan / @base,'0.##') AS wOutstanding_F_OD_loan
	--FROM #ResultData 
	--WHERE wAgentCodeIn = @pAgentCodeIn

	--SELECT  N'全線 海外'
	--,FORMAT(wTTLOutstanding_F / @base,'0.##') AS wOutstanding_F 
	--,FORMAT(wTTLOutstanding_F_loan / @base,'0.##') AS wOutstanding_F_loan 
	--,FORMAT(wTTLOutstanding_F_Store / @base,'0.##') AS wOutstanding_F_Store 
	--,FORMAT(wTTLOutstanding_F_NSettle / @base,'0.##') AS wOutstanding_F_NSettle

	--,FORMAT(wTTLOutstanding_F_N / @base,'0.##') AS wOutstanding_F_N 
	--,FORMAT(wTTLOutstanding_F_N_loan / @base,'0.##') AS wOutstanding_F_N_loan 

	--,FORMAT(wTTLOutstanding_F_OD / @base,'0.##') AS wOutstanding_F_OD 
	--,FORMAT(wTTLOutstanding_F_OD_loan / @base,'0.##') AS wOutstanding_F_OD_loan
	--FROM #ResultData 
	--WHERE wAgentCodeIn = @pAgentCodeIn

	--SELECT  N'個人 營運'
	--,FORMAT(wOutstanding_Y / @base,'0.##') AS wOutstanding_Y 
	--,FORMAT(wOutstanding_Y_loan / @base,'0.##') AS wOutstanding_Y_loan 
	--,FORMAT(wOutstanding_Y_Store / @base,'0.##') AS wOutstanding_Y_Store 
	--,FORMAT(wOutstanding_Y_NSettle / @base,'0.##') AS wOutstanding_Y_NSettle

	--,FORMAT(wOutstanding_Y_N / @base,'0.##') AS wOutstanding_Y_N 
	--,FORMAT(wOutstanding_Y_N_loan / @base,'0.##') AS wOutstanding_Y_N_loan 

	--,FORMAT(wOutstanding_Y_OD / @base,'0.##') AS wOutstanding_Y_OD
	--,FORMAT(wOutstanding_Y_OD_loan / @base,'0.##') AS wOutstanding_Y_OD_loan 

	--FROM #ResultData 
	--WHERE wAgentCodeIn = @pAgentCodeIn

	--SELECT  N'全線 營運'
	--,FORMAT(wTTLOutstanding_Y / @base,'0.##') AS wOutstanding_Y 
	--,FORMAT(wTTLOutstanding_Y_loan / @base,'0.##') AS wOutstanding_Y_loan 
	--,FORMAT(wTTLOutstanding_Y_Store / @base,'0.##') AS wOutstanding_Y_Store 
	--,FORMAT(wTTLOutstanding_Y_NSettle / @base,'0.##') AS wOutstanding_Y_NSettle

	--,FORMAT(wTTLOutstanding_Y_N / @base,'0.##') AS wOutstanding_Y_N 
	--,FORMAT(wTTLOutstanding_Y_N_loan / @base,'0.##') AS wOutstanding_Y_N_loan 

	--,FORMAT(wTTLOutstanding_Y_OD / @base,'0.##') AS wOutstanding_Y_OD
	--,FORMAT(wTTLOutstanding_Y_OD_loan / @base,'0.##') AS wOutstanding_Y_OD_loan 

	--FROM #ResultData 
	--WHERE wAgentCodeIn = @pAgentCodeIn

	-----------------------------------------------------------------------------End CHECKING --------------------------------------------------------------------------------

	IF object_id('tempdb..#ResultData') IS NOT NULL
		DROP TABLE #ResultData

	IF object_id('tempdb..#tmpCurrRate') IS NOT NULL
		DROP TABLE #tmpCurrRate

	IF object_id('tempdb..#tmpAgentLvl') IS NOT NULL
		DROP TABLE #tmpAgentLvl

	IF object_id('tempdb..#tmpAgentUPLvl') IS NOT NULL
		DROP TABLE #tmpAgentUPLvl

	IF object_id('tempdb..#tmpAgentIOU') IS NOT NULL
		DROP TABLE #tmpAgentIOU

	IF object_id('tempdb..#tmpAgentCredit') IS NOT NULL
		DROP TABLE #tmpAgentCredit
	
	IF object_id('tempdb..#tmpAgentCredit_Dtl') IS NOT NULL
		DROP TABLE #tmpAgentCredit_Dtl


    
    
END