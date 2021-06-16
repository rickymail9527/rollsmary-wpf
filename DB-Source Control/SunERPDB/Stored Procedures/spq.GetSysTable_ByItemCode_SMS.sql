SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSysTable_ByItemCode_SMS]
(
    /*
	版面: SMS
	Remark:	根據wItemCode獲取 [dbo].[mSysTable]的wValue

	EXEC [spq].[GetSysTable_ByItemCode_SMS] 'IVR_PWD_MAX_RETRY'
	*/
    @pItemCode VARCHAR(50)
)
AS
BEGIN
	IF (SELECT Count(RowID) FROM RollsMary.dbo.mSysTable WHERE wItemCode = @pItemCode) < 1
	BEGIN
		SELECT st.RowID,
			   st.ItemCode  AS ItemCode,
			   st.ItemDesc AS Description,
			   st.ItemValue AS Value
		FROM dbo.SysTable st
		WHERE ItemCode = @pItemCode;
	END
	ELSE
	BEGIN
		SELECT RowID,
			   wItemCode AS ItemCode,
			   wDesc AS Description,
			   wValue AS Value
		FROM RollsMary.dbo.mSysTable
		WHERE wItemCode = @pItemCode;
	END;
END;
GO
