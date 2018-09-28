ALTER TABLE dbo.mTeam
ADD [wDeptCode] [VARCHAR](30) NOT NULL DEFAULT ('')

/* Cancel update this part
UPDATE dbo.mTeam
SET wDeptCode = dept.wCode
FROM dbo.mTeam team JOIN
(
    select wCode,RowID 
    from  dbo.mDepartment md 
) dept 
ON dept.RowID = team.wDeptRid 

ALTER TABLE dbo.mTeam
DROP COLUMN wDeptRid
*/