SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date, ,>
-- Description:	<Description, ,>
-- =============================================
CREATE FUNCTION [dbo].[fnDateTimeToYearlyEndDateTime]
(
    @pDateTime AS DATETIME2(7) = NULL
)
RETURNS DATETIME2
AS
BEGIN

	DECLARE @sYearlyEndDateTime DATETIMEOFFSET(7),
			@sReturnDateTime DATETIMEOFFSET(7),
			@sYearAddAdjustment INT = 0,
			@sEndDateTime DATETIMEOFFSET(7);
			
	SELECT @sEndDateTime = TODATETIMEOFFSET('07:59:59.9999999', DATEPART(TZOFFSET, SYSDATETIMEOFFSET()))
			
	-- Add the T-SQL statements to compute the return value here
	SELECT @sYearlyEndDateTime = DATEADD(day, DATEDIFF(day, 0, DATEFROMPARTS(YEAR(@pDateTime), 12, 31)), '08:00:00')
	IF @sYearlyEndDateTime IS NULL
	BEGIN
		RETURN NULL;
	END

	SET @sReturnDateTime = @pDateTime
	--RETURN @sReturnDateTime
	IF @sReturnDateTime >= @sYearlyEndDateTime
	BEGIN
		SET @sYearAddAdjustment = 1
	END
	
	SET @sReturnDateTime = DATEADD(DAY,  DATEDIFF(day, 0, DATEFROMPARTS(YEAR(@pDateTime) + @sYearAddAdjustment, 12, 31)), @sEndDateTime)
	RETURN @sReturnDateTime
	
END
GO
