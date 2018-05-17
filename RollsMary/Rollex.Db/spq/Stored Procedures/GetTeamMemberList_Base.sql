
CREATE PROCEDURE [spq].[GetTeamMemberList_Base] (@pTeamRid BIGINT)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	-- Insert statements for procedure here
	SELECT t.RowID,
		t.wTeamRID,
		t.wUsrRID,
		u.wName,
		u.wCName,
		u.wUsrId,
		u.wDept
	FROM dbo.eTeamMembers t
	RIGHT JOIN dbo.mUsr u
		ON t.wUsrRID = u.RowID
	WHERE (t.wTeamRID = @pTeamRid OR @pTeamRid = 0)
		AND t.wStatus = 'A'
		AND u.wStatus = 'ACTIVE'
		AND t.wYearMth = '';
END;