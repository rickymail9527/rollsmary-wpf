DECLARE @sDate DATE
SET @sDate = GETDATE()

EXEC [spa].[SetQueProcsTelebetAgentDailySum] '', @sDate, 0, ''