--ALTER TABLE dbo.mTeam
--ADD wDeptRID BIGINT DEFAULT 0

SELECT *
--UPDATE team
--SET wDeptRID = dept.RowID
FROM dbo.mTeam team JOIN
(
	SELECT wCode,RowID FROM dbo.mDepartment md
) dept
ON dept.wCode = team.wDeptCode

--ALTER TABLE dbo.mTeam
--DROP COLUMN [wDeptCode]