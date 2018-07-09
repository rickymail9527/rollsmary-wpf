SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgent_CompStoreCard]
(
/*From Services\Wcf.Masters.cs -> GetMAgentCompanyStoreCard*/
	@pCompNo INT
)
AS
BEGIN
	SELECT RowID, wCompNo, wCageCodeIn, wAgentCode, wAgentCodeIn, wLine
		FROM [dbo].[mAgent]
		WHERE wType = 'STOREC' AND (@pCompNo = 0 OR wCompNo = @pCompNo);
END
GO
