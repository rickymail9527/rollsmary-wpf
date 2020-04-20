SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [apiGet].[SC_GetAgentIVR] (
	@pAgentCodeIn VARCHAR(14)
	)
AS
BEGIN
	/*
		版面：RollsMary.WebAPI.SC > SetRequestID
	*/
	SET NOCOUNT ON;

	SELECT ma.wAgentCode, ma.wCName, ma.wIVRPwd
	FROM dbo.mAgent ma		
	WHERE ma.wAgentCodeIn = @pAgentCodeIn
		
END

GO
