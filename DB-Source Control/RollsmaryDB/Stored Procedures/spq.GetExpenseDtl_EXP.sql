SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetExpenseDtl_EXP]
/*
    版面：查數易--積分概況 -- 消費/卡消費 popup

	exec [spq].[GetExpenseDtl_EXP]  '201801','1000010180','UO',0,'HKD',''

	--2020-08-12 OP#39220, 新會籍SunPos消費
*/
	
	@pYearMth varchar(6),
	@pAgentCodeIn varchar(14),
	@pExpGroup nvarchar(10),
	@pDrinkGrp INT = 0, --通用 = 0, 不通用 = 1
	@pCurrCode varchar(3)='',
	@pLocationGrp nvarchar(15)=''
	
AS
BEGIN

	SET NOCOUNT ON;	
	-- dbml
	--SELECT CP.wCName AS wCompCName,
	--	cg.wCName AS wCageCName,
	--	d.wDate,
	--	d.wCurDateTime,
	--	d.wCustName,
	--	d.wVoucherNo,
	--	d.wRoomNo,
	--	d.wExpTypeCode,
	--	d.wExpDesc,
	--	d.wUnit,
	--	d.wCurCode,
	--	d.wPrice,
	--	d.wAmount,
	--	d.wAmountActual_CRM,
	--	d.wRoomExpAmt,
	--	d.wRoomBookDt,
	--	d.wRoomCheckInDt,
	--	d.wRoomDeptDt,
	--	d.wRemark,
	--	d.wRoomCfmCode,
	--	d.wVoucherDt, 
	--	d.wAmount AS wAmountHKD,
	--	d.wExpGroup
	--FROM dbo.eExpTran d 
	--INNER JOIN dbo.mCompany CP ON d.wCompNo = CP.wCompNo
	--INNER JOIN dbo.mCage cg ON cg.wCageCodeIn = d.wCageCodeIn
	--where 1=0
	--return;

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
	SELECT * FROM [dbo].[fnGetCurrList_All]('', 'HKD', '', '');

	DECLARE @sUseArch VARCHAR(1)
	SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))

	;WITH cteAllExpTran AS (
		  SELECT eet.wDate, eet.wCurDateTime, eet.wCustName, eet.wVoucherNo, eet.wRoomNo, eet.wExpTypeCode, eet.wExpDesc, eet.wUnit, eet.wCurCode, eet.wPrice, eet.wAmount, eet.wAmountActual_CRM,
		  eet.wRoomExpAmt, eet.wRoomBookDt, eet.wRoomCheckInDt, eet.wRoomDeptDt, eet.wRemark, eet.wRoomCfmCode, eet.wVoucherDt, eet.wCompNo, eet.wCageCodeIn, eet.wPeriodCodeIn, eet.wAgentCodeIn,
		  eet.wIsDeposit, eet.wIsDepositExposed, eet.wIsDepositDone, eet.wBookingRid, eet.wRefRid,eet.wExpType,eet.wShopName,eet.wExpGroup
		  FROM dbo.eExpTran AS eet
		  UNION ALL
		  SELECT vet.wDate, vet.wCurDateTime, vet.wCustName, vet.wVoucherNo, vet.wRoomNo, vet.wExpTypeCode, vet.wExpDesc, vet.wUnit, vet.wCurCode, vet.wPrice, vet.wAmount, vet.wAmountActual_CRM,
		  vet.wRoomExpAmt, vet.wRoomBookDt, vet.wRoomCheckInDt, vet.wRoomDeptDt, vet.wRemark, vet.wRoomCfmCode, vet.wVoucherDt, vet.wCompNo, vet.wCageCodeIn, vet.wPeriodCodeIn, vet.wAgentCodeIn,
		  vet.wIsDeposit, vet.wIsDepositExposed, vet.wIsDepositDone, vet.wBookingRid, vet.wRefRid,vet.wExpType,vet.wShopName,vet.wExpGroup
		  FROM arch.vwExpTran AS vet WHERE @sUseArch = 'Y'
	)
	SELECT CP.wCName AS wCompCName,
		cg.wCName AS wCageCName,
		ET.wDate,
		ET.wCurDateTime,
		ET.wCustName,
		ET.wVoucherNo,
		ET.wRoomNo,
		ET.wExpTypeCode,
		ET.wExpDesc,
		ISNULL(ET.wUnit, 0) AS wUnit,
		ET.wCurCode,
		ET.wPrice,
		ISNULL(ET.wAmount, 0) AS wAmount,
		ISNULL(ET.wAmountActual_CRM, 0) AS wAmountActual_CRM,
		ISNULL(ET.wRoomExpAmt, 0) AS wRoomExpAmt,
		ET.wRoomBookDt,
		ET.wRoomCheckInDt,
		ET.wRoomDeptDt,
		wRemark = ISNULL(ET.wRemark,'') + IIF(ET.wExpGroup='UO' AND ISNULL(ET.wRemark,'') = '',ISNULL(ET.wShopName,''),'') ,  --2018-07-18 OP#20007, 加消費及卡消費明細&商戶名稱顯示在備註
		ET.wRoomCfmCode,
		ET.wVoucherDt,
		ET.wBookingRid,
		ET.wRefRid,
		ET.wIsDeposit,
		ET.wIsDepositDone, 
		(ISNULL(ET.wAmount,0) * ISNULL(curr.wFxRate_Mth,0)) AS wAmountHKD, --2018-02-24 R#44410,OP#14782 [BTM API]AgentCard加消費貨幣和金額參數 (Branch:TeamB-MemberShip)
		ET.wExpGroup
	INTO #sExpTran
	FROM cteAllExpTran ET
	INNER JOIN dbo.mCompany CP
		ON ET.wCompNo = CP.wCompNo
	INNER JOIN dbo.mCage cg
		ON cg.wCageCodeIn = ET.wCageCodeIn
	INNER JOIN dbo.mSettlePeriod SP
		ON SP.wPeriodCodeIn = ET.wPeriodCodeIn
	LEFT JOIN #tmpCurrRate curr ON curr.wCurrCode = ET.wCurCode
	WHERE ET.wAgentCodeIn = @pAgentCodeIn
		AND (
			ISNULL(ET.wIsDeposit, 'N') = 'N'
			OR (
				ET.wIsDeposit = 'Y'
				AND (
					ET.wIsDepositExposed = 'Y'
					OR ET.wIsDepositDone = 'N'
					)
				)
			) -- CRM 按金不是所有都匯出
		AND (SP.wYear + SP.wMonth) = @pYearMth
		--AND ((ET.wExpGroup = @pExpGroup and @pExpGroup='UO') OR (ET.wExpGroup <> 'UO' and @pExpGroup = ''))
		AND CP.wDrinkGrp = @pDrinkGrp
		AND ET.wCurCode = @pCurrCode
		AND (
			@pLocationGrp = ''
			OR (
				(
					@pLocationGrp = 'philip'
					AND CP.wLocationGrp IN ('philip01', 'philip02')
					)
				OR (
					@pLocationGrp <> 'philip'
					AND CP.wLocationGrp = @pLocationGrp
					)
				)
			) --菲律賓特殊處理,傳philip獲取philip01和philip02
		AND (	 --2018-07-18 OP#20007, 加消費及卡消費明細&商戶名稱顯示在備註
				 (ISNULL(@pExpGroup,'') = '' AND (ET.wExpGroup NOT IN ('UO','SUNPOS') OR ET.wExpType = 'I')) 
			  OR (@pExpGroup = 'UO' AND ET.wExpGroup IN ('UO','SUNPOS') AND ET.wExpType = 'E') --2020-08-12 OP#39220, 新會籍SunPos消費，卡消費包SUNPOS卡外消費
			 )
	;WITH cetSumDeposie AS (
		SELECT c.wBookingRid, c.wRefRid, CASE WHEN ISNULL(SUM(ISNULL(c.wAmount, 0)), 0) = 0 THEN 'Y' ELSE 'N' END AS wIsHiddenDeposie 
		FROM #sExpTran AS c
		WHERE c.wIsDeposit = 'Y' AND c.wIsDepositDone = 'Y'
		GROUP BY c.wBookingRid, c.wRefRid
	)
	SELECT d.wCompCName,
		d.wCageCName,
		d.wDate,
		d.wCurDateTime,
		d.wCustName,
		d.wVoucherNo,
		d.wRoomNo,
		d.wExpTypeCode,
		d.wExpDesc,
		d.wUnit,
		d.wCurCode,
		d.wPrice,
		d.wAmount,
		d.wAmountActual_CRM,
		d.wRoomExpAmt,
		d.wRoomBookDt,
		d.wRoomCheckInDt,
		d.wRoomDeptDt,
		d.wRemark,
		d.wRoomCfmCode,
		d.wVoucherDt, 
		d.wAmountHKD,
		d.wExpGroup
	FROM #sExpTran AS d
	LEFT OUTER JOIN cetSumDeposie AS c
		ON d.wBookingRid = c.wBookingRid
			AND d.wRefRid = c.wRefRid
	WHERE IIF(d.wIsDeposit = 'N', 'N', ISNULL(c.wIsHiddenDeposie, 'N')) = 'N';
	
    IF OBJECT_ID('tempdb..#sExpTran') IS NOT NULL
        DROP TABLE #sExpTran;	

	IF OBJECT_ID('tempdb..#tmpCurrRate') IS NOT NULL
		DROP TABLE #tmpCurrRate
END
GO
