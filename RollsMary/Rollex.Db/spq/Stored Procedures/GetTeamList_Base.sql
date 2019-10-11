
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

	SELECT mt.RowID ,
           mt.wName ,
           mt.wStatus ,
           mt.wDeptRID ,
           md.wCode AS wDeptCode,
           md.wUserLineGrp 
	FROM dbo.mTeam mt
	INNER JOIN dbo.mDepartment md
		ON mt.wDeptRID = md.RowID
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