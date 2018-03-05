
CREATE PROCEDURE [spq].[GetTeamMemberList_Agent] (@pTeamRid BIGINT)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	-- Insert statements for procedure here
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
	FROM dbo.eTeamMembers t
	RIGHT JOIN dbo.mUsr u
		ON t.wUsrRID = u.RowID
	WHERE t.wTeamRID = @pTeamRid
		AND t.wStatus = 'A'
		AND u.wStatus = 'ACTIVE'
		AND t.wYearMth = '';
END;