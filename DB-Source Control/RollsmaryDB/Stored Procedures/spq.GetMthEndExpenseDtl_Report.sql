SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

/*
	戶口消費總結明細
*/
CREATE PROCEDURE [spq].[GetMthEndExpenseDtl_Report] (
	/*
		exec spqGetRptMthEndExpenseDtl 'mac01','1000010180', '2014', '04'
		exec [spq].[GetMthEndExpenseDtl_Report] 'mac01','2500029953', '2014', '05'
	*/
	@pLocationGrp varchar(15) = 'mac01',
	@pAgentCodeIn varchar(14),
	@pYear varchar(4),
	@pMonth varchar(2)
	)
AS
BEGIN
	SET NOCOUNT ON;

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYear, @pMonth, '01'))
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheExpTran VARCHAR(1);

	SET @sTable = 'eExpTran';
	SET @sDateTime = CONCAT(@pYear, @pMonth, '01');
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheExpTran OUTPUT;
	
	DECLARE @sDefaultMainCompNo INT, @sDefaultMainCageCodeIn varchar(14)

	SET @sDefaultMainCompNo = dbo.fnGetMainCompNo(NULL, @pLocationGrp)
	Select @sDefaultMainCageCodeIn = wCageCodeIn From dbo.mCage Where wCompNo = @sDefaultMainCageCodeIn And wCageCode ='001'

	DECLARE @sFrmDate AS DATETIME2
	DECLARE @sToDate AS DATETIME2

	SELECT TOP 1 @sFrmDate = msp.wStartDate,
		@sToDate = msp.wEndDate
	FROM dbo.mSettlePeriod msp  with (nolock)
	WHERE msp.wCompNo = @sDefaultMainCompNo
		AND msp.wCageCodeIn = @sDefaultMainCageCodeIn
		AND msp.wYear = @pYear
		AND msp.wMonth = @pMonth;

     WITH cteAllExpTran AS (
		  SELECT eet.RowID, eet.wDate, eet.wCurDateTime, eet.wExpGroup, eet.wCageCodeIn, eet.wPrice, eet.wUnit, eet.wAmount, eet.wSettleInstantTranNo, eet.wExpTypeCode,
		  eet.wExpDesc, eet.wShopName, eet.wRemark, eet.wAuthorizer_CRM, eet.wCustName, eet.wPeriodCodeIn, eet.wCompNo, eet.wAgentCodeIn FROM dbo.eExpTran AS eet with (nolock)
		  WHERE ISNULL(eet.wIsDeposit, 'N') = 'N'
			OR (
				eet.wIsDeposit = 'Y'
				AND (
					eet.wIsDepositExposed = 'Y'
					OR eet.wIsDepositDone = 'N'))
		  UNION ALL
		  SELECT vet.RowID, vet.wDate, vet.wCurDateTime, vet.wExpGroup, vet.wCageCodeIn, vet.wPrice, vet.wUnit, vet.wAmount, vet.wSettleInstantTranNo, vet.wExpTypeCode,
		  vet.wExpDesc, vet.wShopName, vet.wRemark, vet.wAuthorizer_CRM, vet.wCustName, vet.wPeriodCodeIn, vet.wCompNo, vet.wAgentCodeIn FROM arch.vwExpTran AS vet with (nolock) 
		  WHERE 
			@sUseArcheExpTran = 'Y'
			AND (ISNULL(vet.wIsDeposit, 'N') = 'N'
				OR (
					vet.wIsDeposit = 'Y'
					AND (
						vet.wIsDepositExposed = 'Y'
						OR vet.wIsDepositDone = 'N')))
	)
	SELECT 
		RowID = eet.RowID,
		wFrmDate = @sFrmDate,
		wToDate = @sToDate,
		wAgentCode = ma.wAgentCode,
		wAgentName = ma.wCName,
		wDate = eet.wDate,
		wCurDateTime = eet.wCurDateTime,
		wExpName = CASE WHEN eet.wExpGroup = 'UO' THEN N'卡消費' ELSE me.wCName END,
		wCompNo= mc.wCompNo,
		wCompName = mc.wCName,
		eet.wCageCodeIn,
		wCageCName = cg.wCName,
		wPrice = eet.wPrice,
		wUnit = eet.wUnit,
		wAmount = eet.wAmount,
		wTT_ExpTypeCode=cast((CASE WHEN eet.wExpGroup = 'UO' THEN 'CARDEXP'
							 WHEN isnull(eet.wSettleInstantTranNo,'') <>'' THEN 'INS_EXP' 
							else  eet.wExpTypeCode END) as varchar(30) ),
		wExpDesc = CASE WHEN eet.wExpGroup = 'UO' THEN N'外' ELSE ISNULL(eet.wExpDesc,'') END,
		wRemark = CASE WHEN eet.wExpGroup = 'UO' THEN eet.wShopName ELSE eet.wRemark END,
		mc.wLocationGrp,
		wAuthorizer_CRM = eet.wAuthorizer_CRM,
		eet.wCustName
	FROM dbo.mSettlePeriod msp with (nolock)
	INNER JOIN  cteAllExpTran eet 
		ON msp.wPeriodCodeIn = eet.wPeriodCodeIn 
	LEFT JOIN dbo.mExpense me  with (nolock)
		ON me.wExpCode = eet.wExpTypeCode AND eet.wCompNo = me.wCompNo AND me.wCageCodeIn = eet.wCageCodeIn And me.wType = 'TYPE' 
	INNER JOIN dbo.mCompany mc  with (nolock)
		ON mc.wCompNo = eet.wCompNo 
	INNER JOIN dbo.mCage cg with (nolock)
		On cg.wCageCodeIn = eet.wCageCodeIn
	INNER JOIN dbo.mAgent ma  with (nolock)
		ON eet.wAgentCodeIn = ma.wAgentCodeIn 
	WHERE 
		msp.wYear = @pYear
	AND 
		msp.wMonth = @pMonth
	AND 
		eet.wAgentCodeIn = @pAgentCodeIn
	AND 
		(mc.wLocationGrp = @pLocationGrp 
		or @pLocationGrp = '')
	
	ORDER BY  wDate
END

GO
