SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
q => (q.wAgentCode == pAgentCode || q.wAgentCode_Old == pAgentCode || q.wAgentCode_Src == pAgentCode) &&
q.wType == "AGENT" && q.wStatus == "A" && (pLineGrp == "" || q.wLineGrp == pLineGrp));
*/

CREATE PROCEDURE [spq].[GetAgentByCode]
	/*
		版面：月結-->佣金設定表-->Lst中代理或者股東失去焦點時調用
		
		exec [spq].[GetAgentByCode] 'AA1',''
	*/
	@pAgentCode		NVARCHAR(20),	
	@pLineGrp		NVARCHAR(10)
AS
BEGIN
	SET NOCOUNT ON;

	SET @pLineGrp = ISNULL(@pLineGrp,'');
	SELECT [RowID],[wCompNo],[wCageCodeIn],[wAgentCode] ,[wSubCode] ,[wAgentCodeIn],[wCName],[wEName],[wStatus],
			[wAgentCode_Old],[wAgentCode_Src],[wType], [wLineGrp], [wAgentCode_Display], [wCreateDate]
	FROM 
    	[dbo].[mAgent] 
	WHERE 
	    wType = 'AGENT' AND wStatus = 'A' 
    AND
		(wAgentCode = @pAgentCode OR wAgentCode_Old = @pAgentCode OR wAgentCode_Src = @pAgentCode) 
    AND
		(@pLineGrp = '' OR @pLineGrp IN (wLineGrp, wViewGrp)) --2017-05-03  R#31024 加上wLineGrp處理

END
GO
