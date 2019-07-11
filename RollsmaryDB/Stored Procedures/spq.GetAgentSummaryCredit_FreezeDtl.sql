SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE  [spq].[GetAgentSummaryCredit_FreezeDtl] (
	--版面：查數易-->信貸額概況V2-->凍結 金額 popup
	--EXEC [spq].[GetAgentSummaryCredit_FreezeDtl] '1000010180','N','TWD'

	@pAgentCodeIn VARCHAR(14) = '',
	@pIsUpAgent CHAR(1) = 'N',
	@pCurrCode VARCHAR(10) =''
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

	--	,wFreezeAgentCodeIn VARCHAR(14)
	--	,wFreezeAgentCode NVARCHAR(40)
	--	,wFreezeAgentCode_Display NVARCHAR(60)
	--	,wFreezeAgentCName NVARCHAR(60)
	--	,wCurrCode VARCHAR(3)
	--	,wOutstanding NUMERIC(18,4)
	--	,wToCurrCode VARCHAR(3)
	--	,wOutstandingRateTo NUMERIC(18,4)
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
	--SELECT * FROM [dbo].[fnGetCurrList_All]('HKD', '', '', '')
	SELECT * FROM [dbo].[fnGetCurrList_All](@pCurrCode, '', '', '')
	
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

	;WITH cteAllIOUTran AS (
		  SELECT eit.RowID, eit.wRateType, eit.wFxRate, eit.wRefNo, eit.wCurrCode, eit.wSourceCurrCode, eit.wSourceFxRate FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT vit.RowID, vit.wRateType, vit.wFxRate, vit.wRefNo, vit.wCurrCode, vit.wSourceCurrCode, vit.wSourceFxRate FROM arch.vwIOUTran AS vit
	),
	cteAllCapitalTranFreezeDtl AS (
		SELECT RowID, wIOUAgentCodeIn, wAgentCodeIn, wFreezeAmt, wSettleAmt, wIOURefNo, wIOURid, wCurrCode 
		FROM dbo.eCapitalTranFreezeDtl AS ectfd WITH (nolock)
		UNION ALL
		SELECT RowID, wIOUAgentCodeIn, wAgentCodeIn, wFreezeAmt, wSettleAmt, wIOURefNo, wIOURid, wCurrCode  
		FROM arch.vwCapitalTranFreezeDtl AS vctfd WITH (nolock) 
	)
	SELECT Dtl.wIOUAgentCodeIn AS wAgentCodeIn
	,agiou.wAgentCode
	,agiou.wAgentCode_Display
	,agiou.wCName AS wAgentCName
	,Dtl.wAgentCodeIn AS wFreezeAgentCodeIn
	,ag.wAgentCode_Display AS wFreezeAgentCode_Display
	,ag.wAgentCode AS wFreezeAgentCode
	,ag.wCName AS wFreezeAgentCName
	,dtl.wCurrCode
	,(Dtl.wFreezeAmt - Dtl.wSettleAmt) AS wOutstanding
	,@pCurrCode AS wToCurrCode
	,(Dtl.wFreezeAmt - Dtl.wSettleAmt)
	* CASE WHEN ISNULL(iou.wRateType, spiou.wRateType) = 'D' THEN (1 / ISNULL(curr.wFxRate,spcurr.wFxRate)) ELSE (ISNULL(iou.wSourceFxRate,spiou.wSourceFxRate) * (1 / ISNULL(currSrc.wFxRate,spcurrSrc.wFxRate))) END AS wOutstandingRateTo
	,Dtl.wIOURefNo AS wRefNo
	FROM cteAllCapitalTranFreezeDtl dtl
	INNER JOIN dbo.mAgent ag 
	ON dtl.wAgentCodeIn = ag.wAgentCodeIn
	INNER JOIN dbo.mAgent agiou
	ON dtl.wIOUAgentCodeIn = agiou.wAgentCodeIn

	LEFT JOIN cteAllIOUTran iou
	ON Dtl.wIOURefNo = iou.wRefNo
	AND Dtl.wIOURid = iou.RowID 

	LEFT JOIN dbo.eSpecialIOUTran spiou
	ON Dtl.wIOURefNo = spiou.wRefNo
	AND Dtl.wIOURid = spiou.RowID 

	INNER JOIN #tmpAgentLvl al
	ON Dtl.wAgentCodeIn = al.wAgentCodeIn

	LEFT JOIN #tmpCurrRate curr
	ON curr.wCurrCode = @pCurrCode-- 'HKD'
	AND curr.wToCurrCode = iou.wCurrCode

	LEFT JOIN #tmpCurrRate spcurr
	ON spcurr.wCurrCode = @pCurrCode --'HKD'
	AND spcurr.wToCurrCode = spiou.wCurrCode 

	LEFT JOIN #tmpCurrRate currSrc
	ON currSrc.wCurrCode =  @pCurrCode--'HKD'
	AND currSrc.wToCurrCode = iou.wSourceCurrCode

	LEFT JOIN #tmpCurrRate spcurrSrc
	ON spcurrSrc.wCurrCode = @pCurrCode--'HKD'
	AND spcurrSrc.wToCurrCode = spiou.wSourceCurrCode 

	WHERE dtl.wSettleAmt < dtl.wFreezeAmt
	AND (@pIsUpAgent = 'Y' OR Dtl.wAgentCodeIn = @pAgentCodeIn)

	IF object_id('tempdb..#tmpCurrRate') IS NOT NULL
	DROP TABLE #tmpCurrRate
	IF object_id('tempdb..#tmpAgentLvl') IS NOT NULL
	DROP TABLE #tmpAgentLvl


END

GO
