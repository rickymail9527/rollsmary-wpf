SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetUoAgentCodeIn]
(
	@pAgentCodeOrCardNo	nvarchar(20),
	@pType				varchar(2),
	@pResult			varchar(200) output
)
AS
BEGIN
	SET @pResult = NULL;
	IF @pType = 'A' BEGIN 
		SELECT TOP 1 @pResult = wAgentCodeIn  FROM mAgent WHERE wAgentCode = @pAgentCodeOrCardNo AND wStatus = 'A' AND wType = 'AGENT'
	END
	ELSE IF @pType = 'C' BEGIN
		SELECT TOP 1 @pResult = a.wAgentCodeIn FROM mAgentCard c 
		INNER JOIN mAgent a ON c.wAgentCodeIn = a.wAgentCodeIn
		WHERE c.wStatus = 'A' AND a.wStatus = 'A' AND a.wType = 'AGENT'
	END
END
GO
