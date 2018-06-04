SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
q => (q.wAgentCode == pAgentCode || q.wAgentCode_Old == pAgentCode || q.wAgentCode_Src == pAgentCode) &&
q.wType == "AGENT" && q.wStatus == "A" && (pLineGrp == "" || q.wLineGrp == pLineGrp));
*/

CREATE PROCEDURE [dbo].[GetMAgentByCode]
	@pAgentCode		NVARCHAR(20),	
	@pLineGrp		NVARCHAR(10)
AS
BEGIN
	SET NOCOUNT ON;

	SET @pLineGrp = ISNULL(@pLineGrp,'');
	SELECT [RowID],[wCompNo],[wCageCodeIn],[wAgentCode] ,[wSubCode] ,[wAgentCodeIn],[wCName],[wEName],[wStatus] 
			[wAgentCode_Old],[wAgentCode_Src],[wType]
	FROM [dbo].[mAgent] 
	WHERE (wAgentCode = @pAgentCode OR wAgentCode_Old = @pAgentCode OR wAgentCode_Src = @pAgentCode) AND
		  (wType = 'AGENT') AND
		  (wStatus = 'A') AND
		  (@pLineGrp = '' OR wLineGrp = @pLineGrp)

END


GO
