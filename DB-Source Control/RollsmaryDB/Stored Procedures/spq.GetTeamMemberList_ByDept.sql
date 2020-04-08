SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetTeamMemberList_ByDept] (
	@pDeptRid BIGINT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	-- Insert statements for procedure here
	;WITH cteAllTeamMembers AS (
		SELECT etm.RowID, etm.wTeamRID, mt.wDeptRID, etm.wUsrRID, etm.wStatus, etm.wYearMth, etm.wCreateDt 
		FROM dbo.eTeamMembers AS etm WITH (nolock)
		INNER JOIN dbo.mTeam AS mt ON mt.RowID = etm.wTeamRID AND (mt.wDeptRID = @pDeptRid OR @pDeptRid = 0)
		UNION ALL
		SELECT vtm.RowID, vtm.wTeamRID, mt.wDeptRID, vtm.wUsrRID, vtm.wStatus, vtm.wYearMth, vtm.wCreateDt 
		FROM arch.vwTeamMembers AS vtm WITH (nolock)
		INNER JOIN dbo.mTeam AS mt ON mt.RowID = vtm.wTeamRID AND (mt.wDeptRID = @pDeptRid OR @pDeptRid = 0)
	)
	SELECT t.RowID,
		t.wTeamRID,
		t.wUsrRID,
		t.wCreateDt,
		u.wName,
		u.wCName,
		u.wUsrId,
		u.wSMSOption,
		u.wSMSTel,
		u.wPrivateTel,
		u.wDept
	FROM cteAllTeamMembers t
	RIGHT JOIN dbo.mUsr u
		ON t.wUsrRID = u.RowID
	WHERE t.wStatus = 'A'
		AND u.wStatus = 'ACTIVE'
		AND t.wYearMth = ''
		AND (t.wDeptRID = @pDeptRid OR @pDeptRid = 0)
END;
GO
