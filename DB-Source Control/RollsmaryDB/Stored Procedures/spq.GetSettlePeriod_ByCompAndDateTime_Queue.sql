SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSettlePeriod_ByCompAndDateTime_Queue]
(
/*Get所有Field, mSettlePeriod 
*/
	@pCompNo	AS int,
	@pCageCodeIn	AS varchar(14),
	@pDateTime	AS datetime2(7)
)
AS
BEGIN

	SET NOCOUNT ON;
	/*舊Code   mSettlePeriod _settlePeriod = pDb.mSettlePeriods.Where(c => c.wCompNo == pCompNo && c.wStartDate <= _compShift.wDate && c.wEndDate >= _compShift.wDate).FirstOrDefault();
	*/
	SELECT TOP 1 RowID, wCompNo, wCageCodeIn, wPeriodCodeIn, wYear, wMonth, wPeriod, wStartDate, wEndDate, wStartDateTime, wEndDateTime, wUpdBy, wUpdDt
		FROM dbo.mSettlePeriod 
		WHERE wCompNo = @pCompNo AND wCageCodeIn = @pCageCodeIn
		AND wStartDate <= @pDateTime AND @pDateTime <= wEndDate;
END
GO
