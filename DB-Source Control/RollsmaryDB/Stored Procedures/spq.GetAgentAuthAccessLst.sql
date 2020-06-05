SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentAuthAccessLst]
(
	/*
		版面：戶口-->戶口列表-->新增授權人

		exec [spq].[GetAgentAuthAccessLst] '1000010180'
	*/
	@pAgentCodeIn VARCHAR(14)
)
AS
BEGIN
	SET NOCOUNT ON;

	SELECT maaa.RowID, maaa.wAgentCodeIn, maaa.wAuTypeCode, maaa.wValue, maaa.wUpdBy, maaa.wUpdDt
	FROM dbo.mAgentAuthAccess maaa 
	WHERE (@pAgentCodeIn = '' OR maaa.wAgentCodeIn = @pAgentCodeIn)
END
GO
