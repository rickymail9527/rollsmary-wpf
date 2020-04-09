SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentByCodeNullable]
	@pAgentCode		NVARCHAR(20),	
	@pLineGrp		VARCHAR(10)
AS
BEGIN
	SET NOCOUNT ON;

	SET @pLineGrp = ISNULL(@pLineGrp,'');
	SET @pAgentCode = ISNULL(@pAgentCode,'');
	SELECT [RowID],[wCompNo],[wCageCodeIn],
			--[wAgentCode] ,
			wAgentCode_Old as wAgentCode,
			[wSubCode] ,[wAgentCodeIn],[wCName],[wEName],[wStatus] 
			[wAgentCode_Old],[wAgentCode_Src],[wType]
	FROM [dbo].[mAgent] 
	WHERE (@pAgentCode='' OR wAgentCode = @pAgentCode OR wAgentCode_Old = @pAgentCode OR wAgentCode_Src = @pAgentCode) AND
		  (wType = 'AGENT') AND
		  (wStatus = 'A') AND
		  (@pLineGrp = '' OR wLineGrp = @pLineGrp)

END
GO
