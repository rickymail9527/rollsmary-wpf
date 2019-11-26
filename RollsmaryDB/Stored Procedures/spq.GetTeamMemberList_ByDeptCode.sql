SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetTeamMemberList_ByDeptCode] (
	@pDeptCode VARCHAR(30),
	@pTeamRid BIGINT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	-- Insert statements for procedure here
	;
WITH cteAllTeamMembers AS (
		SELECT etm.RowID, etm.wTeamRID, mt.wDeptRID, etm.wUsrRID, etm.wStatus, etm.wYearMth, etm.wCreateDt ,md.wCode
		FROM dbo.eTeamMembers AS etm WITH (NOLOCK)
		INNER JOIN dbo.mTeam AS mt ON mt.RowID = etm.wTeamRID 
		INNER JOIN dbo.mDepartment AS md  ON mt.wDeptRID = md.RowID 
		UNION ALL
		SELECT vtm.RowID, vtm.wTeamRID, mt.wDeptRID, vtm.wUsrRID, vtm.wStatus, vtm.wYearMth, vtm.wCreateDt ,mt.wName
		FROM arch.vwTeamMembers AS vtm WITH (NOLOCK)
		INNER JOIN dbo.mTeam AS mt ON mt.RowID = vtm.wTeamRID 
		INNER JOIN dbo.mDepartment AS md  ON mt.wDeptRID = md.RowID 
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
		AND t.wCode = @pDeptCode
		--AND t.wTeamRID=@pTeamRid
END;
GO
