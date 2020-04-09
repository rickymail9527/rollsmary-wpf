SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetLookUpItemByRowID]
(
	@pRowID		BIGINT
)
AS
BEGIN
	SELECT 
		lui.RowID,
		lui.RecType,
		lui.RecCode,
		lui.SeqNo,
		lui.Title,
		lui.RecDesc,
		lui.RecStatus,
		lui.UpdBy,
		lui.UpdDT,
		lui.UserLineGrp,
		lui.ParentCode,
		lui.CanEdit,
		lui.CanSelect
	FROM 
		dbo.LookUpItem lui
	WHERE
		lui.RowID = @pRowID
END

GO
