SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSMSMDAgentFollowMovementDtl] (@pRowID AS BIGINT)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
	   eafmd.RowID,
	   eafmd.wAgentFollowMovementRid,
	   eafmd.wAgentFollowDtlRid,
	   eafmd.wAgentCodeIn,
	   eafmd.wTeamRid,
	   eafmd.wUsrRid,
	   eafmd.wIsMainInCharge,
	   eafmd.wTeamRid_org,
	   eafmd.wUsrRid_org,
	   eafmd.wIsMainInCharge_org,
	   eafmd.wAction,
	   eafmd.wUpdDt,
	   eafmd.wUpdBy,
	   wTeamName = ISNULL(newt.wName, ''),
	   wUsrName = ISNULL(newu.wCName, ''),
	   wADAccount = ISNULL(newu.wADAccount, ''),
	   wTeamName_org = ISNULL(oldt.wName, ''),
	   wUsrName_org = ISNULL(oldu.wCName, ''),
	   wADAccount_org = ISNULL(oldu.wADAccount, '')
    FROM dbo.eAgentFollowMovementDtl AS eafmd WITH (NOLOCK)
    LEFT JOIN dbo.mTeam AS newt ON newt.RowID = eafmd.wTeamRid
							AND newt.wStatus = 'A'
    LEFT JOIN dbo.mUsr AS newu ON newu.RowID = eafmd.wUsrRid --AND newu.wDept!='HOUSEKEEPER'
    LEFT JOIN dbo.mTeam AS oldt ON oldt.RowID = eafmd.wTeamRid_org
							AND oldt.wStatus = 'A'
    LEFT JOIN dbo.mUsr AS oldu ON oldu.RowID = eafmd.wUsrRid_org --AND oldu.wDept!='HOUSEKEEPER'
    WHERE eafmd.RowID = @pRowID;
END;


GO
