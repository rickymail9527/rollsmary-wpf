SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- ApiSUNMD/v1/GetTeamList
CREATE PROC [apiGet].[SUNMD_GetTeamList]
-- Sample Call:
-- Exec Rollsmary.apiGet.SUNMD_GetTeamList
AS
    BEGIN
        SET NOCOUNT ON;
	    SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

        WITH tTeam AS (
            SELECT 
                wTeamRid = team.RowId, 
                wTeamName = team.wName, 
                wTeamGroupID = team.wGroupID,
                wDeptCd = IIF(NULLIF(dept.wDeptCode_CRM, '') IS NOT NULL, dept.wDeptCode_CRM, dept.wCode)
            FROM dbo.mTeam AS team
            INNER JOIN dbo.mDepartment AS dept ON dept.RowID = team.wDeptRID
            WHERE team.RowId > 0
                AND team.wStatus = 'A'
                AND NULLIF(team.wYearMth, '') IS NULL
        ),
        tTeamMember AS (
            SELECT
                wTeamRid = wTeamRID ,
                wNumOfMember = COUNT(1)
            FROM dbo.eTeamMembers
            WHERE wTeamRID > 0
                AND wStatus = 'A'
                AND NULLIF(wYearMth, '') IS NULL
            GROUP BY wTeamRID
        )

        SELECT
            team.wTeamRid,
            team.wTeamName,
            team.wDeptCd,
            team.wTeamGroupID,
            wNumOfMember = ISNULL(member.wNumOfMember, 0)
        FROM tTeam AS team
        LEFT JOIN tTeamMember AS member ON member.wTeamRid = team.wTeamRid
    END;
GO
