CREATE PROCEDURE [spq].[GetEventCalendarSummary]
	@pStartDate DATE,
	@pEndDate DATE,
	@pType VARCHAR(10)
AS
BEGIN
	--DECLARE @bom DATE=GETDATE(),
	--@eom DATE=DATEADD(MONTH,1,GETDATE());
	DECLARE @date DATE = @pStartDate;
	DECLARE @dayInMonth TABLE
	(
		wDate DATE
	)

	WHILE @date <= @pEndDate
	BEGIN
		INSERT INTO @dayInMonth
		VALUES(@date);

		SET @date = DATEADD(DAY,1,@date);
	END

	SELECT wDate,ISNULL(wName,'') AS wEventName,ISNULL(wColorRGB,'') AS wColorRGB,ISNULL(wCode,'') AS wCode
	FROM @dayInMonth LEFT JOIN mEvent e ON wDate BETWEEN e.wStartDate AND e.wEndDate WHERE e.wStatus = 'A' AND (wType = @pType OR @pType IS NULL)
END