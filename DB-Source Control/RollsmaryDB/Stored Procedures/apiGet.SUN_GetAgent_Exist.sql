SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[SUN_GetAgent_Exist] (
	@pAgentCode AS NVARCHAR(20)
	)
AS
BEGIN
	SET NOCOUNT ON

	DECLARE @sAgentCodeIn VARCHAR(14) = '', @sAgentType VARCHAR(10) = ''

	SET @pAgentCode = ISNULL(@pAgentCode, '')
	
	IF NOT ISNULL(@pAgentCode, '') = ''
	BEGIN
  		SELECT @sAgentCodeIn = wAgentCodeIn
		, @sAgentType = wType
		FROM mAgent
		WHERE wStatus IN ('A', 'I')
			AND (
				wAgentCode = @pAgentCode
				OR wAgentCode_Old = @pAgentCode
				OR wAgentCode_Src = @pAgentCode
				)
			AND (wType IN ('AGENT', 'STORE'))
	END

	SELECT @sAgentCodeIn AS wAgentCodeIn, @sAgentType AS wType 

END
GO
