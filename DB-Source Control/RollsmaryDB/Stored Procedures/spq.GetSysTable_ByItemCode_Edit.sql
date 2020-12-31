SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSysTable_ByItemCode_Edit]
(
	/*
	版面:
	Remark:	根據wItemCode獲取 [dbo].[mSysTable]的wValue

	EXEC [apiGet].[OP_GetSysTable_ByItemCode] 'SMS_ELITE_CHECKIN'
	*/
	@pItemCode	varchar(50)
)
AS
BEGIN
	SELECT RowID, wItemCode, wDesc, wValue, wType, wCompNo, wIsEditByUser, wLocationGrp
		FROM [dbo].[mSysTable]
		WHERE wItemCode = @pItemCode;

END
GO
