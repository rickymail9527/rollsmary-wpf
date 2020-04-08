SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[OP_GetSysTable_ByItemCode]
(
	/*
	版面:	''
	Remark:	暫時沒有用到，因為已經將營運用到的[dbo].[mSysTable] copy到RollsMary_Operate db

	EXEC [apiGet].[OP_GetSysTable_ByItemCode] 'SMS_ELITE_CHECKIN'
	*/
	@pItemCode	varchar(50)
)
AS
BEGIN
	SELECT RowID, wItemCode, wDesc, wValue
		FROM [dbo].[mSysTable]
		WHERE wItemCode = @pItemCode;

END
GO
