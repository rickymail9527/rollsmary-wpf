SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetAgentCategory_ByRowID] (@pRowID BIGINT)
AS
SET NOCOUNT ON;

BEGIN
	SELECT mac.RowID,
		mac.wType,
		mac.wValue,
		mac.wYearMth,
		mac.wRemark
	FROM [dbo].[mAgentCategory] [mac]
	WHERE RowID = @pRowID;
END
GO
