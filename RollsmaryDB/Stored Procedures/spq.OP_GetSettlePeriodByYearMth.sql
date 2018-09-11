SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[OP_GetSettlePeriodByYearMth](
	/*
	版面:	股東個人交貨月報表, 股東個人交貨月報表(Summary)
	Remark:	營運報表從RollsMary取得Data

	EXEC [apiGet].[OP_GetSettlePeriodByYearMth] '201305'
	*/

    @pYearMth VARCHAR(6)
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	SELECT TOP 1  wStartDate, wEndDate
		FROM dbo.mSettlePeriod 
		 WHERE wCompNo = dbo.fnGetMainCompNo(NULL, '')
			AND wYear + wMonth = @pYearMth
              --AND dbo.fnGetPeriodCodeInYearMth(wPeriodCodeIn, 'N', 'N') = @pYearMth
END

GO
