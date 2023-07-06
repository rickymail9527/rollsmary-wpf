SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[fnGetAgentParent] (@pAgentCodeIn VARCHAR(14))
RETURNS @result TABLE
    (
      wAgentLevel INT, 
	  wAgentCodeIn VARCHAR(14),
	  wUpLvlAgentCodeIn VARCHAR(14), 
	  wAgentCode NVARCHAR(20)
    )
AS
BEGIN
	DECLARE @lUpLvlAgentCodeIn VARCHAR(14)

	INSERT INTO @result 
	SELECT wAgentLevel, wAgentCodeIn, wUpLvlAgentCodeIn, wAgentCode
	FROM mAgent a
	WHERE wAgentCodeIn = @pAgentCodeIn

	SELECT @lUpLvlAgentCodeIn = wUpLvlAgentCodeIn FROM @result

	IF @@ROWCOUNT > 0 AND ISNULL(TRIM(@lUpLvlAgentCodeIn), '') != ''
	BEGIN 
	INSERT INTO @result 
	SELECT wAgentLevel, wAgentCodeIn, wUpLvlAgentCodeIn, wAgentCode FROM [fnGetAgentParent] ( @lUpLvlAgentCodeIn ) 
	END
  RETURN
END
GO
