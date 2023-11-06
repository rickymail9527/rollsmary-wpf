SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[CheckUserActionCodeExpiryPeriod] (
	@pUsrId			VARCHAR(15) = ''
)
AS
BEGIN
	DECLARE
		@sUsrId			VARCHAR(15) = @pUsrId,
		@sCheckDate		DATE = dbo.fnUTC8Now(),
		@sExpiryDate	DATE,
		@sIsExpire		CHAR(1) = 'N',
		@sDayCount		INT = 999

	
	SELECT @sExpiryDate = DATEADD(DAY, -15, mu.wACExpiryDate)
	FROM Rollsmary.dbo.mUsr mu
	WHERE mu.wUsrId = @sUsrId

	SELECT @sDayCount = ISNULL(DATEDIFF(DAY, @sCheckDate, @sExpiryDate), 999)
	SET @sIsExpire = CASE WHEN @sDayCount <= 10 THEN 'Y' ELSE 'N' END

	SELECT 
		@sIsExpire AS IsExpire, 
		@sDayCount AS DayCount

END
GO
