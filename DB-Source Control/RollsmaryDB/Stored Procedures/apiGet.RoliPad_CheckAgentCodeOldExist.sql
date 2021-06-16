SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- Stored Procedure

CREATE PROCEDURE [apiGet].[RoliPad_CheckAgentCodeOldExist]
(
	@pAgentCode NVARCHAR(20)
)
AS
BEGIN
	SET NOCOUNT ON;	
	
	SELECT ma.wAgentCodeIn, ma.wAgentCode_Old, ma.wCName FROM dbo.mAgent ma
	WHERE 
		ma.wType IN ('AGENT', 'STORE', 'STOREC')
		AND ma.wStatus IN ('A', 'I')
		AND 
			(ma.wAgentCode = @pAgentCode
			OR ma.wAgentCode_Old = @pAgentCode
			OR ma.wAgentCode_Src = @pAgentCode)
END
GO
