SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
Create PROCEDURE [spq].[GetSysTable_ByItemCode_Expense]
(
	/*
	版面:報表
	Remark:	根據wItemCode獲取 [dbo].[mSysTable]的wValue

	EXEC [spq].[GetSysTable_ByItemCode_Expense]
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
