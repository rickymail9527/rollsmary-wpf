SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetTeamMemberList_CreditControl] (@pTeamRid BIGINT)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	-- Insert statements for procedure here
	;WITH cteAllTeamMembers AS (	
		SELECT 0 AS RowID, 0 AS wTeamRID,mu.RowID AS wUsrRID, 'A' AS wStatus,'' AS wYearMth  FROM dbo.mUsr AS mu WHERE mu.wStatus = 'ACTIVE' AND mu.wDept = 'CENTRALCREDIT' 
		AND mu.wRoleCd IN ('CentralCredit_2','CentralCredit(N','CentralCredit_4')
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
