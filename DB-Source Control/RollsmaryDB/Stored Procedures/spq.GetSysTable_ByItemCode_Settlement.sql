SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSysTable_ByItemCode_Settlement]
(
	/*
	版面:月結
	Remark:	根據wItemCode獲取 [dbo].[mSysTable]的wValue

	EXEC [spq].[GetSysTable_ByItemCode_Settlement] 'SMS_ELITE_CHECKIN'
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
