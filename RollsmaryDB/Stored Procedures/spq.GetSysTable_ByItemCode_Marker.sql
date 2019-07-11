SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetSysTable_ByItemCode_Marker]
(
	/*
	版面:
	Remark:	根據wItemCode獲取 [dbo].[mSysTable]的wValue

	EXEC [apiGet].[OP_GetSysTable_ByItemCode] 'SMS_ELITE_CHECKIN'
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
