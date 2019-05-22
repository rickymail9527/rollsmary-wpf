SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetTeamList_Base] (
	@pTeamName NVARCHAR(30) = N'',
	@pDeptRID BIGINT = 0,
	@pDeptCode VARCHAR(20) = '',
	@pLineGrp NVARCHAR(10) = N'',
	@pStatus VARCHAR(1) = 'A'
	)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	;WITH cteTeamManager AS (
		SELECT etm.wTeamRID, MIN(etm.wUsrRID) AS wUsrRID 
		FROM dbo.eTeamMembers etm
		WHERE etm.wStatus = 'A' AND etm.wYearMth = ''
		AND etm.wRole = 'MANAGER'
		GROUP BY etm.wTeamRID, etm.wUsrRID
	), cteTeamManagerUsr AS (
		SELECT ctm.wTeamRID, ctm.wUsrRID, mu.wCName
		FROM cteTeamManager ctm
		INNER JOIN dbo.mUsr mu ON mu.RowID = ctm.wUsrRID
	)
	SELECT mt.RowID ,
           mt.wName ,
           mt.wStatus ,
           mt.wDeptRID ,
           md.wCode AS wDeptCode,
           md.wUserLineGrp,
		   ctmu.wUsrRID AS wManagerUsrRid,
		   ctmu.wCName AS wManagerCName
	FROM dbo.mTeam mt
	INNER JOIN dbo.mDepartment md
		ON mt.wDeptRID = md.RowID
		LEFT JOIN cteTeamManagerUsr ctmu ON mt.RowID = ctmu.wTeamRID
	WHERE (
			mt.wName LIKE N'%' + @pTeamName + N'%'
			OR @pTeamName = N''
			)
		AND (
			md.RowID = @pDeptRID
			OR @pDeptRID = 0
			)
		AND (
			md.wCode = @pDeptCode
			OR @pDeptCode = ''
			)
		AND (
			md.wUserLineGrp = @pLineGrp
			OR @pLineGrp = ''
			)
		AND (
			mt.wStatus = @pStatus
			OR @pStatus = ''
			)
		AND mt.wYearMth = ''
END;
GO
