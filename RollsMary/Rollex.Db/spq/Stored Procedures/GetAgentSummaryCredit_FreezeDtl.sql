
CREATE PROCEDURE  [spq].[GetAgentSummaryCredit_FreezeDtl] (
	--版面：查數易-->信貸額概況V2-->凍結 金額 popup
	--EXEC [spq].[GetAgentSummaryCredit_FreezeDtl] '1000031592','N'

	@pAgentCodeIn NVARCHAR(14) = '',
	@pIsUpAgent CHAR(1) = 'N'
	)
AS
BEGIN
	SET NOCOUNT ON
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	----For DBML
	--DECLARE @ResultData TABLE
	--(
	--	wAgentCodeIn VARCHAR(14)
	--	,wAgentCode NVARCHAR(40)
	--	,wAgentCode_Display NVARCHAR(60)
	--	,wAgentCName NVARCHAR(60)

	--	,wFreezeAgentCodeIn VARCHAR(14)
	--	,wFreezeAgentCode NVARCHAR(40)
	--	,wFreezeAgentCode_Display NVARCHAR(60)
	--	,wFreezeAgentCName NVARCHAR(60)

	--	,wOutstanding NUMERIC(18,4)
	--	,wRefNo VARCHAR(15)

	--)

	--SELECT * FROM @ResultData
	--RETURN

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
	--exec [spq].[GetCurrList] '', 'HKD', '', ''
	SELECT * FROM [dbo].[fnGetCurrList_All]('', 'HKD', '', '')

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
	AND lv.wExpireYearMth = ''
	
	---------------------------------------------------------------------------------------------------------------------

	SELECT Dtl.wIOUAgentCodeIn AS wAgentCodeIn
	,agiou.wAgentCode
	,agiou.wAgentCode_Display
	,agiou.wCName AS wAgentCName
	,Dtl.wAgentCodeIn AS wFreezeAgentCodeIn
	,ag.wAgentCode_Display AS wFreezeAgentCode_Display
	,ag.wAgentCode AS wFreezeAgentCode
	,ag.wCName AS wFreezeAgentCName
	,(Dtl.wFreezeAmt - Dtl.wSettleAmt) 
	* CASE WHEN ISNULL(iou.wRateType,spiou.wRateType) = 'D' THEN ISNULL(curr.wFxRate,spcurr.wFxRate) ELSE ISNULL(iou.wFxRate,spiou.wFxRate) END AS wOutstanding
	,Dtl.wIOURefNo AS wRefNo

	FROM dbo.eCapitalTranFreezeDtl dtl
	INNER JOIN dbo.mAgent ag 
	ON dtl.wAgentCodeIn = ag.wAgentCodeIn
	INNER JOIN dbo.mAgent agiou
	ON dtl.wIOUAgentCodeIn = agiou.wAgentCodeIn

	LEFT JOIN dbo.eIOUTran iou
	ON Dtl.wIOURefNo = iou.wRefNo
	AND Dtl.wIOURid = iou.RowID 

	LEFT JOIN dbo.eSpecialIOUTran spiou
	ON Dtl.wIOURefNo = spiou.wRefNo
	AND Dtl.wIOURid = spiou.RowID 

	INNER JOIN #tmpAgentLvl al
	ON Dtl.wAgentCodeIn = al.wAgentCodeIn

	LEFT JOIN #tmpCurrRate curr
	ON iou.wCurrCode = curr.wCurrCode 
	AND curr.wToCurrCode = 'HKD'

	LEFT JOIN #tmpCurrRate spcurr
	ON spiou.wCurrCode = spcurr.wCurrCode 
	AND spcurr.wToCurrCode = 'HKD'

	WHERE dtl.wSettleAmt < dtl.wFreezeAmt
	AND (@pIsUpAgent = 'Y' OR Dtl.wAgentCodeIn = @pAgentCodeIn)

	IF object_id('tempdb..#tmpCurrRate') IS NOT NULL
	DROP TABLE #tmpCurrRate
	IF object_id('tempdb..#tmpAgentLvl') IS NOT NULL
	DROP TABLE #tmpAgentLvl

END