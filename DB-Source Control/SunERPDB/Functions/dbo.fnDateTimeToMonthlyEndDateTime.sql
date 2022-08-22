SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date, ,>
-- Description:	<Description, ,>
-- =============================================
CREATE FUNCTION [dbo].[fnDateTimeToMonthlyEndDateTime]
(
    @pDateTime AS DATETIME2(7) = NULL
)
RETURNS DATETIME2
AS
BEGIN

	DECLARE @sMonthlyEndDateTime DATETIMEOFFSET(7),
			@sReturnDateTime DATETIMEOFFSET(7),
			@sMonthAddAdjustment INT = 0,
			@sEndDateTime DATETIMEOFFSET(7);
			
	SELECT @sEndDateTime = TODATETIMEOFFSET('07:59:59.9999999', DATEPART(TZOFFSET, SYSDATETIMEOFFSET()))
			
	-- Add the T-SQL statements to compute the return value here
	SELECT @sMonthlyEndDateTime =  DATEADD(day, DATEDIFF(day, 0, EOMONTH(@pDateTime)), '08:00:00')
	IF @sMonthlyEndDateTime IS NULL
	BEGIN
		RETURN NULL;
	END

	SET @sReturnDateTime = @pDateTime
	--RETURN @sReturnDateTime
	IF @sReturnDateTime >= @sMonthlyEndDateTime
	BEGIN
		SET @sMonthAddAdjustment = 1
	END
	
	SET @sReturnDateTime = DATEADD(DAY, DATEDIFF(day, 0, EOMONTH(DATEADD(MONTH, @sMonthAddAdjustment, @pDateTime))), @sEndDateTime)
	RETURN @sReturnDateTime
	
END
GO
