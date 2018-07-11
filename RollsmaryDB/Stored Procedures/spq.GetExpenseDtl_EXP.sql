SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetExpenseDtl_EXP]
	
	@pYearMth varchar(6),
	@pAgentCodeIn varchar(14),
	@pExpGroup nvarchar(10),
	@pDrinkGrp INT = 0, --通用 = 0, 不通用 = 1
	@pCurrCode varchar(3)='',
	@pLocationGrp nvarchar(15)=''

	
AS
BEGIN

	SET NOCOUNT ON;	

	DECLARE @sUseArch VARCHAR(1)
	SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))

	;WITH cteAllExpTran AS (
		  SELECT eet.wDate, eet.wCurDateTime, eet.wCustName, eet.wVoucherNo, eet.wRoomNo, eet.wExpTypeCode, eet.wExpDesc, eet.wUnit, eet.wCurCode, eet.wPrice, eet.wAmount, eet.wAmountActual_CRM,
		  eet.wRoomExpAmt, eet.wRoomBookDt, eet.wRoomCheckInDt, eet.wRoomDeptDt, eet.wRemark, eet.wRoomCfmCode, eet.wVoucherDt, eet.wCompNo, eet.wCageCodeIn, eet.wPeriodCodeIn, eet.wAgentCodeIn,
		  eet.wIsDeposit, eet.wIsDepositExposed, eet.wIsDepositDone, eet.wBookingRid, eet.wRefRid
		  FROM dbo.eExpTran AS eet
		  UNION ALL
		  SELECT vet.wDate, vet.wCurDateTime, vet.wCustName, vet.wVoucherNo, vet.wRoomNo, vet.wExpTypeCode, vet.wExpDesc, vet.wUnit, vet.wCurCode, vet.wPrice, vet.wAmount, vet.wAmountActual_CRM,
		  vet.wRoomExpAmt, vet.wRoomBookDt, vet.wRoomCheckInDt, vet.wRoomDeptDt, vet.wRemark, vet.wRoomCfmCode, vet.wVoucherDt, vet.wCompNo, vet.wCageCodeIn, vet.wPeriodCodeIn, vet.wAgentCodeIn,
		  vet.wIsDeposit, vet.wIsDepositExposed, vet.wIsDepositDone, vet.wBookingRid, vet.wRefRid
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
		ET.wRemark,
		ET.wRoomCfmCode,
		ET.wVoucherDt,
		ET.wBookingRid,
		ET.wRefRid,
		ET.wIsDeposit,
		ET.wIsDepositDone
	INTO #sExpTran
	FROM cteAllExpTran ET
	INNER JOIN dbo.mCompany CP
		ON ET.wCompNo = CP.wCompNo
	INNER JOIN dbo.mCage cg
		ON cg.wCageCodeIn = ET.wCageCodeIn
	INNER JOIN dbo.mSettlePeriod SP
		ON SP.wPeriodCodeIn = ET.wPeriodCodeIn
	WHERE ET.wAgentCodeIn = @pAgentCodeIn		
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

	;WITH cetSumDeposie AS (
        -- CRM 按金不是所有都匯出
		SELECT c.wBookingRid, c.wRefRid, c.wExpTypeCode, CASE WHEN ISNULL(SUM(ISNULL(c.wAmount, 0)), 0) = 0 THEN 'Y' ELSE 'N' END AS wIsHiddenDeposie 
		FROM #sExpTran AS c
		WHERE c.wIsDeposit = 'Y' AND c.wIsDepositDone = 'Y' AND c.wExpTypeCode = 'DEPOSIT'
		GROUP BY c.wBookingRid, c.wRefRid, c.wExpTypeCode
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
		d.wVoucherDt
	FROM #sExpTran AS d
	LEFT OUTER JOIN cetSumDeposie AS c
		ON d.wBookingRid = c.wBookingRid
			AND d.wRefRid = c.wRefRid
            AND d.wExpTypeCode = c.wExpTypeCode
	WHERE ISNULL(c.wIsHiddenDeposie, 'N') = 'N';
	
    IF OBJECT_ID('tempdb..#sExpTran') IS NOT NULL
        DROP TABLE #sExpTran;	
END
GO
