SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetTranLogDetail] (
	@pAgentCodeIn	varchar(14),
	@pTranLogRowID	BIGINT
)
AS
BEGIN
	SELECT RowID,
			wAgentCodeIn,
			wType,
			wObjectParam,
			wObjectName,
			wAction,
			wOldValue,
			wNewValue,
			wStatus,
			wTranLogRowID,
			wCurDateTime,
			wUpdDT
	FROM dbo.eTranLogDetail
	WHERE wAgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn, '') = ''
	AND wTranLogRowID = @pTranLogRowID OR ISNULL(@pTranLogRowID, '') = ''
END
GO
