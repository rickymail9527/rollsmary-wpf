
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
	SET NOCOUNT ON

	DECLARE @sDefaultMainCompNo INT, @sDefaultMainCageCodeIn varchar(14)

	SET @sDefaultMainCompNo = dbo.fnGetMainCompNo(NULL, @pLocationGrp)
	Select @sDefaultMainCageCodeIn = wCageCodeIn From mCage Where wCompNo = @sDefaultMainCageCodeIn And wCageCode ='001'

	DECLARE @sFrmDate AS DATETIME2
	DECLARE @sToDate AS DATETIME2

	SELECT TOP 1 @sFrmDate = msp.wStartDate,
		@sToDate = msp.wEndDate
	FROM mSettlePeriod msp  with (nolock)
	WHERE msp.wCompNo = @sDefaultMainCompNo
		AND msp.wCageCodeIn = @sDefaultMainCageCodeIn
		AND msp.wYear = @pYear
		AND msp.wMonth = @pMonth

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
		wExpDesc = CASE WHEN eet.wExpGroup = 'UO' THEN N'外' ELSE ISNULL(wExpDesc,'') END,
		wRemark = CASE WHEN eet.wExpGroup = 'UO' THEN eet.wShopName ELSE eet.wRemark END,
		mc.wLocationGrp,
		wAuthorizer_CRM = eet.wAuthorizer_CRM
	FROM mSettlePeriod msp with (nolock)
	INNER JOIN  eExpTran eet  with (nolock)
		ON msp.wPeriodCodeIn = eet.wPeriodCodeIn 
	LEFT JOIN mExpense me  with (nolock)
		ON me.wExpCode = eet.wExpTypeCode AND eet.wCompNo = me.wCompNo And me.wType = 'TYPE' 
	INNER JOIN mCompany mc  with (nolock)
		ON mc.wCompNo = eet.wCompNo 
	INNER JOIN mCage cg with (nolock)
		On cg.wCageCodeIn = eet.wCageCodeIn
	INNER JOIN mAgent ma  with (nolock)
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