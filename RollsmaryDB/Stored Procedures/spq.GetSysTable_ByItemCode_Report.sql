SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSysTable_ByItemCode_Report]
(
	/*
	版面:報表
	Remark:	根據wItemCode獲取 [dbo].[mSysTable]的wValue

	EXEC [spq].[GetSysTable_ByItemCode_Report]
	*/
	@pItemCode	VARCHAR(50)
)
AS
BEGIN
	SELECT RowID, wItemCode, wDesc, wValue
		FROM [dbo].[mSysTable]
		WHERE wItemCode = @pItemCode;

END
GO
