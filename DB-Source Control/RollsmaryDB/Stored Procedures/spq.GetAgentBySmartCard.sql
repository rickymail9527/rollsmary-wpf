SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentBySmartCard]
(
	@pCardNo  varchar(50)
)
AS
BEGIN
	SELECT a.RowID, a.wCompNo, a.wCageCodeIn, a.wAgentCode, a.wAgentCodeIn
		FROM dbo.mAgentCard AS ac
		     INNER JOIN dbo.mAgent AS a ON ac.wAgentCodeIn = a.wAgentCodeIn
		WHERE ac.wStatus = 'A' AND a.wStatus = 'A' AND a.wType = 'AGENT' AND ac.wCardNo = @pCardNo;
END
GO
