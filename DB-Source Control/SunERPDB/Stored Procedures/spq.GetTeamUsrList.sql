SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetTeamUsrList]
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
SET NOCOUNT ON;


SELECT DISTINCT mu.RowID,
				mu.wUsrId AS UsrId,
				mu.wCName AS CName,
				mu.wUsrId+ ' - ' +mu.wCName AS DisplayName 
--FROM RollsMary.dbo.eTeamMembers etm 
--INNER JOIN  RollsMary.dbo.mTeam mt ON ETM.wTeamRID=MT.RowID 
--INNER JOIN RollsMary.dbo.mDepartment md ON md.RowID=mt.wDeptRID AND md.wCode='DEVELOP'
--INNER JOIN RollsMary.dbo.mUsr mu ON mu.RowID=etm.wUsrRID
FROM RollsMary.dbo.mUsr AS mu 
WHERE mu.wStatus = 'ACTIVE' AND mu.wDept = 'CENTRALCREDIT' --AND 
		--mu.wRoleCd IN ('CentralCredit','CentralCredit_2')
END


GO
