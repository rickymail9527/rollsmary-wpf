SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetExpTranSummaryByAgentCage]
(
	/*
		版面：查數易-->消費-->會員卡消費額popup
		exec spq.GetExpTranSummaryByAgentCage '1000010180', '', '', 'UO', 'E', '201505', '','',''
	*/
	@pAgentCodeIn			AS VARCHAR(14) = '',
	@pCageCodeIn			AS VARCHAR(14) = '',
	@pCardCodeIn			AS VARCHAR(14) = '',
	@pExpGroup				AS VARCHAR(10)='',		-- '' or 'UO'
	@pExpType				AS VARCHAR(2)='',
	@pYearMth				AS VARCHAR(6),
	@pLineGrp				AS NVARCHAR(10),
	@pExcludePrePayCard		AS VARCHAR(1)='' ,--Y = 不包包括預付卡的消費
	@pLocationGrp			AS VARCHAR(15)=''
)
AS
BEGIN
	SET NOCOUNT ON;
	
	--DB XML
	--SELECT wCompNo,wCompCName,wCompEName,wCurCode,wAmount,wAmount AS wAmountHKD FROM vwExpTran c;return;
	

	--2018-02-24 R#44410,OP#14782 [BTM API]AgentCard加消費貨幣和金額參數 (Branch:TeamB-MemberShip)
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

	-- SHR_MODE ----------------------------------------------------------------	
	declare @sTmpLevelList table(
    --CREATE TABLE @sTmpLevelList (
    	wAgentCodeIn varchar(14) Primary Key 
    )

    Declare @sSHRInterfaceOn VARCHAR(1) = 'N'
    IF dbo.fnSHRInterfaceOn(@pAgentCodeIn)  = 'Y' BEGIN
		SET @sSHRInterfaceOn = 'Y';
		INSERT INTO @sTmpLevelList
			SELECT wAgentCodeIn FROM dbo.fnGetLevelListWithFilter(null, @pYearMth, 'N', 'N', '', @pAgentCodeIn, 0, 'Y')
    END 
	ELSE BEGIN
		INSERT INTO @sTmpLevelList Select @pAgentCodeIn
	END
    ----------------------------------------------------------------------------

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheExpTran VARCHAR(1);

	SET @sTable = 'eExpTran';
	SET @sDateTime = CONCAT(@pYearMth, '01') ;
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheExpTran OUTPUT;

	;With cteSettlePeriod AS( --2018-03-02 OP#16132 戶口的消費額間隔性出錯
		SELECT sp.wYear, sp.wMonth,sp.wPeriodCodeIn
		FROM dbo.mSettlePeriod AS sp WITH (NOLOCK)
		WHERE sp.wYear = LEFT(@pYearMth, 4)
			AND sp.wMonth = RIGHT(@pYearMth, 2)
	),cteAllExpTran AS (
		SELECT 
				eet.RowID, eet.wCompNo, eet.wCageCodeIn, eet.wTranNo, eet.wDate, eet.wCurDateTime, eet.wShift, eet.wAgentCodeIn, eet.wCardCodeIn, eet.wCustName, 
				eet.wShopName, eet.wExpTypeCode, eet.wExpTargetCode, eet.wExpCode, eet.wExpSubCode1, eet.wCurCode, eet.wRoomNo, eet.wRoomCfmCode, eet.wRoomBookDt,
				eet.wForeignTranRefNo, eet.wRoomCheckInDt, eet.wRoomDeptDt, eet.wNight, eet.wUnit, eet.wPrice, eet.wRoomExpAmt, eet.wAmount, eet.wVoucherDt, eet.wRemark,
				eet.wPeriodCodeIn, eet.wExpType, eet.wExpLocation, eet.wVoucherNo, eet.wExpGroup, eet.wDeductType, eet.wPrtPage, eet.wPrtRow, eet.wTotSetAmt,
				eet.wUpdBy, eet.wUpdDt, eet.wExpSite, eet.wIsAdj, eet.wFxRateHKD, eet.wFxRateRMB, wAmountActual_CRM, wExtUpdBy, wExpDesc, wProductDetail, wProductCategory, wExpCategory,
				sp.wYear, sp.wMonth, eet.wAuthorizer_CRM
			FROM
				cteSettlePeriod AS sp WITH (NOLOCK) INNER JOIN
				dbo.eExpTran AS eet WITH (NOLOCK) ON sp.wPeriodCodeIn = eet.wPeriodCodeIn
		UNION ALL
		SELECT 
				vet.RowID, vet.wCompNo, vet.wCageCodeIn, vet.wTranNo, vet.wDate, vet.wCurDateTime, vet.wShift, vet.wAgentCodeIn, vet.wCardCodeIn, vet.wCustName, 
				vet.wShopName, vet.wExpTypeCode, vet.wExpTargetCode, vet.wExpCode, vet.wExpSubCode1, vet.wCurCode, vet.wRoomNo, vet.wRoomCfmCode, vet.wRoomBookDt,
				vet.wForeignTranRefNo, vet.wRoomCheckInDt, vet.wRoomDeptDt, vet.wNight, vet.wUnit, vet.wPrice, vet.wRoomExpAmt, vet.wAmount, vet.wVoucherDt, vet.wRemark,
				vet.wPeriodCodeIn, vet.wExpType, vet.wExpLocation, vet.wVoucherNo, vet.wExpGroup, vet.wDeductType, vet.wPrtPage, vet.wPrtRow, vet.wTotSetAmt,
				vet.wUpdBy, vet.wUpdDt, vet.wExpSite, vet.wIsAdj, vet.wFxRateHKD, vet.wFxRateRMB, wAmountActual_CRM, wExtUpdBy, wExpDesc, wProductDetail, wProductCategory, wExpCategory,
				sp.wYear, sp.wMonth, vet.wAuthorizer_CRM
			FROM 
				cteSettlePeriod AS sp WITH (NOLOCK) INNER JOIN
				arch.vwExpTran AS vet WITH (NOLOCK) ON sp.wPeriodCodeIn = vet.wPeriodCodeIn
			 WHERE @sUseArcheExpTran = 'Y'
	),cteExpTran AS( --2018-03-02 OP#16132 戶口的消費額間隔性出錯
		SELECT e.RowID, e.wCompNo, e.wCageCodeIn, e.wTranNo, e.wDate, e.wCurDateTime, e.wShift, e.wAgentCodeIn, e.wCardCodeIn, e.wCustName, 
				e.wShopName, e.wExpTypeCode, e.wExpTargetCode, e.wExpCode, e.wExpSubCode1, e.wCurCode, e.wRoomNo, e.wRoomCfmCode, e.wRoomBookDt,
				e.wForeignTranRefNo, e.wRoomCheckInDt, e.wRoomDeptDt, e.wNight, e.wUnit, e.wPrice, e.wRoomExpAmt, e.wAmount, e.wVoucherDt, e.wRemark,
				e.wPeriodCodeIn, e.wExpType, e.wExpLocation, e.wVoucherNo, e.wExpGroup, e.wDeductType, e.wPrtPage, e.wPrtRow, e.wTotSetAmt,
				e.wUpdBy, e.wUpdDt, e.wExpSite, e.wIsAdj, e.wFxRateHKD, e.wFxRateRMB, e.wAmountActual_CRM, e.wExtUpdBy, e.wExpDesc, e.wProductDetail, e.wProductCategory, e.wExpCategory,
				e.wYear, e.wMonth, e.wAuthorizer_CRM
		FROM cteAllExpTran e
		WHERE (@pAgentCodeIn = ''  OR  EXISTS(SELECT 1 FROM @sTmpLevelList tll WHERE tll.wAgentCodeIn = e.wAgentCodeIn)) --2018-03-02 OP#16132 戶口的消費額間隔性出錯
			 AND  (@pCageCodeIn = ''  OR  @pCageCodeIn = '0'  OR  e.wCageCodeIn = @pCageCodeIn)
			 AND  (@pCardCodeIn =''  OR  e.wCardCodeIn = @pCardCodeIn)
			 AND  ((@pExpGroup = ''  AND  e.wExpGroup != 'UO')  OR  (@pExpGroup != ''  AND  e.wExpGroup = @pExpGroup))
			 AND  (@pExpType = ''  OR  (@pExpType = 'E'  AND  (e.wExpType = ''  OR  e.wExpType = 'E'))  OR  (e.wExpType = @pExpType))
			 AND  (@pExcludePrePayCard = ''  OR  isnull(e.wDeductType, '') !='X')
	)
	SELECT * FROM (
	SELECT e.wCompNo
	,c.wCName AS wCompCName
	,c.wEName AS wCompEName
	,e.wCurCode
	,SUM(ISNULL(e.wAmount,0)) AS wAmount
	,SUM(ISNULL(e.wAmount, 0) * ISNULL(curr.wFxRate_Mth, 0)) AS wAmountHKD 
	FROM cteExpTran AS e
	LEFT OUTER JOIN dbo.mCompany AS c ON c.wCompNo = e.wCompNo
	LEFT OUTER JOIN dbo.mAgent AS a WITH (NOLOCK) ON a.wAgentCodeIn = e.wAgentCodeIn AND a.wType = 'AGENT'
	LEFT OUTER JOIN #tmpCurrRate AS curr ON curr.wCurrCode = e.wCurCode
	WHERE (
			@pLineGrp = ''
			OR a.wLineGrp = @pLineGrp
			OR a.wViewGrp = @pLineGrp
			) --2017-4-25  R#30398 加上wLineGrp處理
		AND (
			@pLocationGrp = ''
			OR c.wLocationGrp = @pLocationGrp
			)
	GROUP BY e.wCompNo,c.wCName,c.wEName,e.wCurCode
	UNION ALL 
		SELECT  '0'AS wCompNo
		,N'集團' AS wCompCName
		,N'集團' AS wCompEName
		,'' AS wCurCode
		,0 AS wAmount
		,ISNULL(SUM(ISNULL(e.wAmount, 0) * ISNULL(curr.wFxRate_Mth, 0)),0) AS wAmountHKD 
		FROM cteExpTran AS e
		LEFT OUTER JOIN dbo.mCompany AS c ON c.wCompNo = e.wCompNo
		LEFT OUTER JOIN dbo.mAgent AS a WITH (NOLOCK) ON a.wAgentCodeIn = e.wAgentCodeIn AND a.wType = 'AGENT'
		LEFT OUTER JOIN #tmpCurrRate AS curr ON curr.wCurrCode = e.wCurCode
		WHERE (
				@pLineGrp = ''
				OR a.wLineGrp = @pLineGrp
				OR a.wViewGrp = @pLineGrp
				) --2017-4-25  R#30398 加上wLineGrp處理
			AND (
				@pLocationGrp = ''
				OR c.wLocationGrp = @pLocationGrp
				)
		) AS rt ORDER BY wCompNo
	IF OBJECT_ID('tempdb..#tmpCurrRate') IS NOT NULL
		DROP TABLE #tmpCurrRate
END
GO
