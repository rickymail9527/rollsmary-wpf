SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetTeamListByUsrId] (
	@pUsrId VARCHAR(15) = ''
	)
AS
BEGIN
	SET NOCOUNT ON;

	SELECT mt.RowID
		,mt.wName
		,et.wTeamRID
		,CASE WHEN et.wYearMth = '' THEN FORMAT(dbo.fnUTC8Now(),'yyyyMM') ELSE et.wYearMth END AS wYearMth
		,et.wRole
		,mt.wGroupID
	FROM (
		SELECT wUsrRID
			,wTeamRID
			,wStatus
			,wYearMth
			,wRole
		FROM dbo.eTeamMembers
	
		UNION ALL
	
		SELECT wUsrRID
			,wTeamRID
			,wStatus
			,wYearMth
			,wRole
		FROM arch.vwTeamMembers
		) et
	INNER JOIN dbo.mTeam mt ON mt.wOrgRID = et.wTeamRID
		AND mt.wYearMth = et.wYearMth
	WHERE et.wUsrRID = @pUsrId
		AND et.wStatus = 'A'
		AND mt.wStatus = 'A'
END
GO
