SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetAgent_StoreCard]
(
/*From Services\Wcf.Masters.cs -> GetMAgentCompanyStoreCard*/
	@pCompNo INT

	/*
		版面：匯款記錄
	*/
)
AS
BEGIN
	SELECT RowID, wCompNo, wCageCodeIn, wAgentCode, wAgentCodeIn, wLineGrp
		FROM [dbo].[mAgent]
		WHERE wType = 'STORE' AND (@pCompNo = 0 OR wCompNo = @pCompNo);
END

GO
