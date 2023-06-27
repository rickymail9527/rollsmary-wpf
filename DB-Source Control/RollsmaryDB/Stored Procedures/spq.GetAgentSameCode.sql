SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentSameCode]
	@pAgentCode nvarchar(20),
	@pAgentCodeOld nvarchar(20)
AS
BEGIN
	SELECT 
		[wAgentCodeIn],
		[wAgentCode],
		[wAgentCode_Old]
	  FROM [dbo].[mAgent]
	  WHERE wType IN ('AGENT','STORE','STOREC')
		AND wStatus IN ('A','I')
		AND (wAgentCode = @pAgentCode OR wAgentCode_Old = @pAgentCode OR wAgentCode_Src = @pAgentCode 
			OR (ISNULL(@pAgentCodeOld,'')<>'' AND (wAgentCode = @pAgentCodeOld OR wAgentCode_Old = @pAgentCodeOld OR wAgentCode_Src = @pAgentCodeOld )))
	UNION
	SELECT
		DISTINCT
		[wAgentCodeIn] = '',
		[wAgentCode] = '',
		[wAgentCode_Old] = wValue
	FROM
		dbo.mAgentCategory ac
	WHERE
		ac.wType = 'RESERVED_ACC_NO' 
	AND 
		ac.wValue = @pAgentCodeOld 
	AND
		ac.wValue <> ''
	AND 
		(ac.wYearMth = '' OR ac.wYearMth >= FORMAT(dbo.fnUTC8Now(), 'yyyyMM'))
END


GO
