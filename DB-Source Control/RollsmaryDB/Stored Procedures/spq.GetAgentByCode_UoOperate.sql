SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentByCode_UoOperate]
	@pAgentCode		NVARCHAR(20)
AS
BEGIN
	SET NOCOUNT ON;
	PRINT @pAgentCode;
	SELECT [RowID],[wCompNo],[wCageCodeIn],[wAgentCode] ,[wSubCode] ,[wAgentCodeIn],[wCName],[wEName],[wStatus] 
			[wAgentCode_Old],[wAgentCode_Src],[wType], wLineGrp
	FROM [dbo].[mAgent] 
	WHERE (wAgentCode = @pAgentCode OR wAgentCode_Old = @pAgentCode) AND
		  (wType = 'AGENT') AND
		  (wStatus = 'A')
END
GO
