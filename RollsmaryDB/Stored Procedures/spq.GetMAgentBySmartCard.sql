SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetMAgentBySmartCard]
(
	@pCardNo	varchar(50)
)
AS
BEGIN
	SELECT a.* FROM mAgent a
	INNER JOIN mAgentCard ac 
		ON ac.wAgentCodeIn = a.wAgentCodeIn 
		AND ac.wStatus = a.wStatus 
		AND a.wStatus = 'A'
		AND A.wType = 'AGENT'
		AND AC.wCardNo = @pCardNo
END
GO
