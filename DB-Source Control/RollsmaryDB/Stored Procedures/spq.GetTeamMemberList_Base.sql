SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetTeamMemberList_Base] (@pTeamRid BIGINT)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	-- Insert statements for procedure here
	;WITH cteAllTeamMembers AS (
		SELECT RowID, wTeamRID, wUsrRID, wStatus, wYearMth FROM dbo.eTeamMembers AS etm WITH (nolock)
		UNION ALL
		SELECT RowID, wTeamRID, wUsrRID, wStatus, wYearMth FROM arch.vwTeamMembers AS vtm WITH (nolock)
		UNION ALL
		SELECT 0 AS RowID, 0 AS wTeamRID,mu.RowID AS wUsrRID, 'A' AS wStatus,'' AS wYearMth  FROM dbo.mUsr AS mu WHERE mu.wStatus = 'ACTIVE' AND mu.wDept = 'CENTRALCREDIT' AND 
		mu.wRoleCd IN ('CentralCredit','CentralCredit_2')
	)
	SELECT t.RowID,
		t.wTeamRID,
		t.wUsrRID,
		u.wName,
		u.wCName,
		u.wUsrId,
		u.wDept,
		u.wStatus,
		u.wADAccount
	FROM cteAllTeamMembers t
	RIGHT JOIN dbo.mUsr u
		ON t.wUsrRID = u.RowID
	WHERE (t.wTeamRID = @pTeamRid OR @pTeamRid = 0)
		AND t.wStatus = 'A'
		--AND u.wStatus = 'ACTIVE'
		AND t.wYearMth = '';
END;
GO
