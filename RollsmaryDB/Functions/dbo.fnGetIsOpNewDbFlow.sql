SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[fnGetIsOpNewDbFlow]
(
	  --取得營運是否用New Db Flow，用於Check RollsMary用到的Operate table是否用New Db
	  --Y 取得Operate table的值返回NULL，讓ViewModel層根據相關的Key從RollsMary_Operate db取得.
	  --N 直接Join Operate相關的table
)
RETURNS NVARCHAR(1)
AS
BEGIN
	DECLARE @sIsOpNewDbFlow nvarchar(1)

	SELECT @sIsOpNewDbFlow = wValue  
		FROM [dbo].[mSysTable] 
		WHERE wItemCode = 'IS_OPERATE_NEW_DB_FLOW';

	RETURN ISNULL(@sIsOpNewDbFlow,'');

END
GO
