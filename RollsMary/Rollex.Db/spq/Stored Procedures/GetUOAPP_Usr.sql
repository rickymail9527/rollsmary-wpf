CREATE PROCEDURE [spq].[GetUOAPP_Usr]
AS
	SELECT
		u.RowID, u.wUsrId, u.wCName, u.wDept, u.wStatus
	FROM
		mUsr u
	WHERE
		wDept IN ('ROOM','MEMBER','FRONT','CAGE')
	ORDER BY u.RowID
RETURN 0
