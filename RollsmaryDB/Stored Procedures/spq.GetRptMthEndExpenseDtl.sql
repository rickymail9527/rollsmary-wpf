SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

/*
	戶口消費總結明細
*/
CREATE PROCEDURE [spq].[GetRptMthEndExpenseDtl] (
	/*
		exec spqGetRptMthEndExpenseDtl 'mac01','1000010180', '2014', '04'
		exec spqGetRptMthEndExpenseDtl 'mac01','2500029953', '2014', '05'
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
	Select @sDefaultMainCageCodeIn = wCageCodeIn from dbo.mCage where wCompNo = @sDefaultMainCompNo AND wCageCode ='001'

	DECLARE @sFrmDate AS DATETIME2
	DECLARE @sToDate AS DATETIME2

	SELECT TOP 1 @sFrmDate = msp.wStartDate,
		@sToDate = msp.wEndDate
	FROM dbo.mSettlePeriod msp  with (nolock)
	WHERE msp.wCompNo = @sDefaultMainCompNo
		AND msp.wCageCodeIn = @sDefaultMainCageCodeIn
		AND msp.wYear = @pYear
		AND msp.wMonth = @pMonth;

	DECLARE @sUseArch VARCHAR(1)
	SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYear, @pMonth, '01'))

     ;WITH cteAllExpTran AS (
		  SELECT eet.RowID, eet.wDate, eet.wCurDateTime, eet.wExpGroup, eet.wPrice, eet.wUnit, eet.wAmount, eet.wExpDesc, eet.wShopName, eet.wRemark, eet.wPeriodCodeIn, 
		  eet.wExpTypeCode, eet.wCompNo, eet.wCageCodeIn, eet.wAgentCodeIn FROM dbo.eExpTran AS eet with (nolock)
		  UNION ALL
		  SELECT vet.RowID, vet.wDate, vet.wCurDateTime, vet.wExpGroup, vet.wPrice, vet.wUnit, vet.wAmount, vet.wExpDesc, vet.wShopName, vet.wRemark, vet.wPeriodCodeIn, 
		  vet.wExpTypeCode, vet.wCompNo, vet.wCageCodeIn, vet.wAgentCodeIn FROM arch.vwExpTran AS vet with (nolock) WHERE @sUseArch = 'Y'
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
		wCompName = mc.wCName,
		wCageCName = cg.wCName,
		wPrice = eet.wPrice,
		wUnit = eet.wUnit,
		wAmount = eet.wAmount,
		wExpDesc = CASE WHEN eet.wExpGroup = 'UO' THEN N'外' ELSE ISNULL(eet.wExpDesc,'') END,
		wRemark = CASE WHEN eet.wExpGroup = 'UO' THEN eet.wShopName ELSE eet.wRemark END,
		mc.wLocationGrp  
	FROM dbo.mSettlePeriod msp with (nolock)
	INNER JOIN  cteAllExpTran eet 
		ON msp.wPeriodCodeIn = eet.wPeriodCodeIn 
	LEFT JOIN dbo.mExpense me  with (nolock)
		ON me.wExpCode = eet.wExpTypeCode AND eet.wCompNo = me.wCompNo 
		AND eet.wCageCodeIn = me.wCageCodeIn AND me.wType = 'TYPE' 
	INNER JOIN dbo.mCompany mc  with (nolock)
		ON mc.wCompNo = eet.wCompNo 
	INNER JOIN dbo.mCage cg with (nolock)
		ON cg.wCageCodeIn = eet.wCageCodeIn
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
