
CREATE PROCEDURE [spq].[GetTeamTargetSet] (
	/*
		版面: 組別目標設定
	*/
	@pTeamName NVARCHAR(30) = N'',
	@pDeptRid BIGINT = 0,
	@pDeptCode VARCHAR(20) = '',
	@pLineGrp NVARCHAR(10) = N'',
	@pTeamRid BIGINT
	)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	SELECT ett.RowID,
		ett.wDeptRid,
		md.wCode AS wDeptCode,
        md.wUserLineGrp,
		md.wCName AS wDeptName,
		ett.wCurDateTime,
		ett.wTeamRid,
		mt.wName AS wTeamName,
		ett.wYearMth,
		ett.wType,
		ett.wTarget,
		ett.wStatus,
		ett.wUpdBy,
		mu.wCName as wUpdByCName,
		ett.wUpdDt
	FROM dbo.eTeamTarget ett
	INNER JOIN dbo.mDepartment md
		ON ett.wDeptRid = md.RowID
	INNER JOIN dbo.mTeam mt
		ON ett.wTeamRid = mt.RowID
		AND mt.wYearMth = ''
	LEFT OUTER JOIN mUsr mu
		ON ett.wUpdBy = mu.RowID
	WHERE (
			ett.wDeptRid = @pDeptRid
			OR @pDeptRid = 0
			)
		AND (
			ett.wTeamRID = @pTeamRid
			OR @pTeamRid = 0
			)
		AND (
			md.wCode = @pDeptCode
			OR @pDeptCode = ''
			)
		AND (
			mt.wName LIKE N'%' + @pTeamName + N'%'
			OR @pTeamName = N''
			)
		AND (
			md.wUserLineGrp = @pLineGrp
			OR @pLineGrp = ''
			)
		AND ett.wStatus = 'A'
END;