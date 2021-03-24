SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetTranLogDetail] (
	@pTranLogRowID	BIGINT
)
AS
BEGIN
	SELECT RowID,
			wType,
			wObjectName,
			wAction,
			wOldValue,
			wNewValue,
			wStatus,
			wTranLogRowID,
			wCurDateTime,
			wUpdDT
	FROM dbo.eTranLogDetail
	WHERE wTranLogRowID = @pTranLogRowID OR ISNULL(@pTranLogRowID, '') = ''
END
GO
