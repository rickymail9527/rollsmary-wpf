SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

/*
	戶口消費總結明細
*/
CREATE PROCEDURE [dbo].[spqGetRptMthEndExpenseDtl] (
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

	DECLARE @sDefaultMainCompNo INT

	SET @sDefaultMainCompNo = dbo.fnGetMainCompNo(NULL, @pLocationGrp)

	DECLARE @sFrmDate AS DATETIME2
	DECLARE @sToDate AS DATETIME2

	SELECT TOP 1 @sFrmDate = msp.wStartDate,
		@sToDate = msp.wEndDate
	FROM mSettlePeriod msp
	WHERE msp.wCompNo = @sDefaultMainCompNo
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
		wCompName = mc.wCName,
		wPrice = eet.wPrice,
		wUnit = eet.wUnit,
		wAmount = eet.wAmount,
		--R#54985  糧單戶口消費總結Display問題卡消費(內) 會變成(外)  2019-01-29
		wExpDesc = CASE WHEN eet.wExpGroup = 'UO' THEN (CASE WHEN eet.wExpType = 'I' THEN N'内' ELSE N'外' END) ELSE ISNULL(wExpDesc,'') END,
		--wExpDesc = CASE WHEN eet.wExpGroup = 'UO' THEN N'外' ELSE ISNULL(wExpDesc,'') END,
		wRemark = CASE WHEN eet.wExpGroup = 'UO' THEN eet.wShopName ELSE eet.wRemark END,
		mc.wLocationGrp 
	FROM mSettlePeriod msp 
	INNER JOIN  eExpTran eet
		ON msp.wPeriodCodeIn = eet.wPeriodCodeIn 
	LEFT JOIN mExpense me
		ON me.wExpCode = eet.wExpTypeCode AND eet.wCompNo = me.wCompNo And me.wType = 'TYPE' 
	INNER JOIN mCompany mc
		ON mc.wCompNo = eet.wCompNo 
	INNER JOIN mAgent ma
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

	SET ANSI_NULLS ON




GO
