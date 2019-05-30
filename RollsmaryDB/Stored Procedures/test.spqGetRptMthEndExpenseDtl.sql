SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

/*
	戶口消費總結明細
*/
CREATE PROCEDURE [test].[spqGetRptMthEndExpenseDtl] (
	/*
		exec test.spqGetRptMthEndExpenseDtl 'mac01','1000010180', '2014', '04'
		exec spqGetRptMthEndExpenseDtl 'mac01','2500029953', '2014', '05'
	*/
	@pLocationGrp NVARCHAR(15) = 'mac01',
	@pAgentCodeIn varchar(20),
	@pYear NVARCHAR(4),
	@pMonth NVARCHAR(2)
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
		* 
	FROM mSettlePeriod msp 
	INNER JOIN  eExpTran eet
		ON msp.wPeriodCodeIn = eet.wPeriodCodeIn 
	LEFT JOIN mExpense me
		ON me.wExpCode = eet.wExpTypeCode AND eet.wCompNo = me.wCompNo AND me.wType = 'TYPE'  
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
		mc.wLocationGrp = @pLocationGrp
	
		
and wExpGroup = 'UO'
					AND wExpType = 'E'
	ORDER BY  wDate
END

GO
