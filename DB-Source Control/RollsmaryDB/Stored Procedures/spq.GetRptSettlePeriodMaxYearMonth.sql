SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptSettlePeriodMaxYearMonth]
	@pDate			DATE,
	@pYearMth		VARCHAR(6) OUTPUT

AS
BEGIN
	SET NOCOUNT ON;
	SELECT @pYearMth = MAX(CONCAT(wYear,wMonth)) 
	FROM [dbo].[mSettlePeriod]
	WHERE (@pDate IS NULL OR wStartDate < @pDate) AND
		  (@pDate IS NULL OR wEndDate > @pDate)
END
GO
