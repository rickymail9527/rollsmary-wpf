SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[EasyBetDailySMSInfo] (
	@pDate DATE
	/*
		exec [util].[EasyBetDailySMSInfo] '2017-08-17'
	*/
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sCutOffDateTime TABLE (
		wZoneCD VARCHAR(5),
		wStartDateTime DATETIME2(7),
		wEndDateTime DATETIME2(7)
	)
	DECLARE @sStartDateTime DATETIME2(2)
	DECLARE @sEndDateTime DATETIME2(2)

	SELECT @sStartDateTime = ecs.wEndDateTime 
	FROM dbo.ePlaceShift ecs
	WHERE ecs.wCompNo = 30
	AND ecs.wDate = @pDate

	SELECT @sEndDateTime = ecs.wEndDateTime 
	FROM dbo.ePlaceShift ecs
	WHERE ecs.wCompNo = 30
	AND ecs.wDate = DATEADD(DAY, 1, @pDate)

	INSERT INTO @sCutOffDateTime
			( wZoneCD ,
			  wStartDateTime ,
			  wEndDateTime
			)
	SELECT 'C', @sStartDateTime, ISNULL(@sEndDateTime, dbo.fnUTC8Now())

	SELECT @sStartDateTime = ecs.wEndDateTime 
	FROM dbo.ePlaceShift ecs
	WHERE ecs.wCompNo = 34
	AND ecs.wDate = @pDate

	SELECT @sEndDateTime = ecs.wEndDateTime 
	FROM dbo.ePlaceShift ecs
	WHERE ecs.wCompNo = 34
	AND ecs.wDate = DATEADD(DAY, 1, @pDate)
	
	INSERT INTO @sCutOffDateTime
			( wZoneCD ,
			  wStartDateTime ,
			  wEndDateTime
			)
	SELECT 'D', @sStartDateTime, ISNULL(@sEndDateTime, dbo.fnUTC8Now())

	SELECT scodt.wZoneCD,
		scodt.wStartDateTime,
		scodt.wEndDateTime
	FROM @sCutOffDateTime scodt

END
GO
GRANT EXECUTE ON  [util].[EasyBetDailySMSInfo] TO [ITUserSU]
GO
