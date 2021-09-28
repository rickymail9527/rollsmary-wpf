SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSettlePeriod_ByCompAndDateTime]
(
	@pCompNo	AS int,
	@pCageCodeIn As varchar(14),
	@pDateTime	AS datetime2(7)
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	SELECT TOP 1 RowID, wCompNo, wCageCodeIn, wPeriodCodeIn, wYear, wMonth, wPeriod, wStartDate, wEndDate, wStartDateTime, wEndDateTime, wUpdBy, wUpdDt
		FROM dbo.mSettlePeriod 
		WHERE wCompNo = @pCompNo
		AND (wCageCodeIn = @pCageCodeIn OR ISNULL(@pCageCodeIn,'') ='')
		AND wStartDate <= @pDateTime AND @pDateTime <= wEndDate;
END
GO
