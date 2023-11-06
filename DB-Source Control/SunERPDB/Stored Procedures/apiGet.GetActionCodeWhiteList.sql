SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[GetActionCodeWhiteList]
AS
BEGIN	
	-- get autocheck list
	SELECT 
		mu.RowID AS UsrRid,
		mu.wUsrId AS UsrId,
		mu.wADAccount AS ADAccount,
		mu.wCName AS UsrName
	FROM RollsMary.dbo.mUsr mu
	WHERE 
		mu.wAutoCheck_SUNPPL = 'Y' 
END
GO
