CREATE PROCEDURE [dbo].[spqGetVwPartPeriod]
(
	@pCompNo int
)
AS
BEGIN
	SELECT wCompNo,wPeriodCodeIn,wStartDate,wEndDate,wYearMth,wYearMthStr FROM dbo.vwPartPeriod
	WHERE wCompNo = @pCompNo
END