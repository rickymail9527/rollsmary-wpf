SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[GetUsrInfo_SUNPPL](
	@pUsrRid	BIGINT	
)
AS
BEGIN	
	SELECT 
		mu.rowId AS UsrRid,
		mu.wUsrId AS UsrId,
		mu.wADAccount AS ADAccount,
		mu.wCName AS UsrName,
		mu.wRoleCd AS RoleCd,
		mu.wDept AS Dept,
		mu.wAutoCheck_SUNPPL AS AutoCheck,
		mu.wStatus AS RecStatus
	FROM RollsMary.dbo.mUsr mu
	WHERE 
		mu.RowID = @pUsrRid
END
GO
