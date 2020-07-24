SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSysTable_ByItemCode_SMS]
(
    /*
	版面: SMS
	Remark:	根據wItemCode獲取 [dbo].[mSysTable]的wValue

	EXEC [spq].[GetSysTable_ByItemCode_SMS] 'SMS_ELITE_CHECKIN'
	*/
    @pItemCode VARCHAR(50)
)
AS
BEGIN
    SELECT RowID,
           wItemCode AS ItemCode,
           wDesc AS Description,
           wValue AS Value
    FROM RollsMary.dbo.mSysTable
    WHERE wItemCode = @pItemCode;

END;
GO
