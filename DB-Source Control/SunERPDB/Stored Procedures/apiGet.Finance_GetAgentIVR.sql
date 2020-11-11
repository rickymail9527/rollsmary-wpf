SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[Finance_GetAgentIVR] (
	@pAgentCodeIn VARCHAR(14)
	)
AS
BEGIN
	/*
		版面: 獲取 IVR密碼 
	*/
	SET NOCOUNT ON;

	SELECT ma.wAgentCode, ma.wCName, ma.wIVRPwd
	FROM Rollsmary.dbo.mAgent ma		
	WHERE ma.wAgentCodeIn = @pAgentCodeIn
		
END
GO
