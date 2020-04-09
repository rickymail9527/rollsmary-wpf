SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE View [dbo].[UOAPP_vwUsr]
AS

SELECT
	u.RowID, u.wUsrId, u.wCName, u.wDept, u.wStatus
FROM
	mUsr u
WHERE
	wDept IN ('ROOM','MEMBER','FRONT','CAGE')


GO
