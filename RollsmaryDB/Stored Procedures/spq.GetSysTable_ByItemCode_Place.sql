SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSysTable_ByItemCode_Place]
(
	/*
	版面:場面
	Remark:	根據wItemCode獲取 [dbo].[mSysTable]的wValue

	EXEC [spq].[GetSysTable_ByItemCode_Place] 'SMS_ELITE_CHECKIN'
	*/
	@pItemCode	VARCHAR(50)
)
AS
BEGIN
	SELECT RowID, wItemCode, wDesc, wValue,wType,wCompNo,wIsEditByUser,wLocationGrp
		FROM [dbo].[mSysTable]
		WHERE wItemCode = @pItemCode;

END

GO
