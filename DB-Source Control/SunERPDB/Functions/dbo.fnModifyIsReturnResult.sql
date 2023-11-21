SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO





CREATE FUNCTION [dbo].[fnModifyIsReturnResult] (
	@pBaseJson NVARCHAR(MAX),
	@pIsReturnResult CHAR(1)
)
RETURNS NVARCHAR(MAX)
AS
BEGIN
	RETURN JSON_MODIFY(@pBaseJson, '$.IsReturnResult', @pIsReturnResult)
END
GO
