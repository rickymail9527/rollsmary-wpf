SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[fnFormatDateTime]
(
	@pDateTime DATETIME
)
RETURNS VARCHAR(50) 
AS
BEGIN
	DECLARE @sDateTimeStr VARCHAR(50);

	IF @pDateTime IS NULL
		RETURN NULL;

	SET @sDateTimeStr = FORMAT(@pDateTime,'yyyy-mm-dd hh:mm:ss');
	RETURN @sDateTimeStr;
END
GO
