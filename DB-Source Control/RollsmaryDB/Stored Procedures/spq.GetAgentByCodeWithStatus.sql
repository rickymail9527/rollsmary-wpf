SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentByCodeWithStatus]
	/*
		版面：月結-->佣金設定表-->Lst中代理或者股東失去焦點時調用
		
		exec [spq].[GetAgentByCodeWithStatus] 'AA1','', ''
	*/
	@pAgentCode				NVARCHAR(20),	
	@pLineGrp				NVARCHAR(10),
	@pIncludeTerminate		VARCHAR(1)
AS
BEGIN
	SET NOCOUNT ON;

	SET @pLineGrp = ISNULL(@pLineGrp,'');
	SELECT [RowID],[wCompNo],[wCageCodeIn],[wAgentCode] ,[wSubCode] ,[wAgentCodeIn],[wCName],[wEName],[wStatus],
			[wAgentCode_Old],[wAgentCode_Src],[wType], [wLineGrp], [wAgentCode_Display]
	FROM 
    	[dbo].[mAgent] 
	WHERE 
	    wType = 'AGENT' 
		AND ((@pIncludeTerminate != '' AND wStatus = 'I') OR wStatus='A')
		AND (wAgentCode = @pAgentCode OR wAgentCode_Old = @pAgentCode OR wAgentCode_Src = @pAgentCode) 
		AND	(@pLineGrp = '' OR @pLineGrp IN (wLineGrp, wViewGrp)) --2017-05-03  R#31024 加上wLineGrp處理

END
GO
