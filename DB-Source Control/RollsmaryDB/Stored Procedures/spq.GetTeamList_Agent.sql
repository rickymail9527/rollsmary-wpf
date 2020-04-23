SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetTeamList_Agent] (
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
           mt.wCreateDt ,
           mt.wDeptRID ,
           md.wCode AS wDeptCode,
           md.wCName AS wDeptCName,
           md.wEName AS wDeptEName ,
           md.wDescr ,
           md.wCreateDate ,
           md.wActive ,
           md.wUserLineGrp ,
           md.wSeqNo,
           mt.wUpdDt ,
           mt.wUpdBy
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



	--dbml
	--   DECLARE @RtnResult TABLE
	--       (
	--         RowId BIGINT NOT NULL ,
	--         wCName NVARCHAR(30) NOT NULL ,
	--         wName NVARCHAR(40) NOT NULL ,
	--         wCountryCode CHAR(3) NOT NULL ,
	--         wStatus CHAR(1) NOT NULL ,
	--         wDept BIGINT NOT NULL ,
	--         wCreateDt DATETIME2(7) NOT NULL ,
	--         wDeptCName NVARCHAR(30) NOT NULL ,
	--         wDeptName NVARCHAR(40) NOT NULL ,
	--         wDeptCode NVARCHAR(20) NOT NULL ,
	--         wCountryCName NVARCHAR(30) NOT NULL ,
	--         wCountryEName NVARCHAR(40) NOT NULL,
	--wDeptTeamCName NVARCHAR(83) NULL
	--       );
	--   SELECT  *
	--   FROM    @RtnResult;
	--   RETURN;
	-- Insert statements for procedure here
	/*
	SELECT t.RowId,
		t.wCName,
		t.wName,
		t.wStatus,
		t.wDeptRID AS wDept,
		(
			SELECT md.wCName
			FROM dbo.mDepartment md
			WHERE md.RowID = t.wDeptRID
				AND md.wActive = 'A'
			) AS wDeptCName,
		(
			SELECT md.wEName
			FROM dbo.mDepartment md
			WHERE md.RowID = t.wDeptRID
				AND md.wActive = 'A'
			) AS wDeptName,
		(
			SELECT md.wCode
			FROM dbo.mDepartment md
			WHERE md.RowID = t.wDeptRID
				AND md.wActive = 'A'
			) AS wDeptCode,
		t.wCreateDt,
		(
			(
				SELECT md.wCName
				FROM dbo.mDepartment md
				WHERE md.RowID = t.wDeptRID
					AND md.wActive = 'A'
				) + ' - ' + t.wCName
			) AS wDeptTeamCName
	FROM dbo.mTeam t
	WHERE (
			t.wCName LIKE '%' + ISNULL(@pTeamName, '') + '%'
			OR t.wName LIKE '%' + ISNULL(@pTeamName, '') + '%'
			)
		AND (
			@pLineGrp IS NULL
			OR t.RowId IN (
				SELECT DISTINCT mt.RowId
				FROM dbo.mTeam mt
				LEFT JOIN dbo.eTeamMembers etm
					ON mt.RowId = etm.wTeamRID
						AND etm.wStatus = 'A'
				LEFT JOIN dbo.mUsr mu
					ON etm.wUsrRID = mu.RowID
						AND mu.wStatus = 'ACTIVE'
				WHERE mu.wLineGrp = @pLineGrp
				)
			OR t.RowId NOT IN (
				SELECT DISTINCT etm2.wTeamRID
				FROM dbo.eTeamMembers etm2
				WHERE etm2.wStatus = 'A'
				)
			OR t.RowId = 0
			)
		AND (
			@pDeptRID IS NULL
			OR @pDeptRID = 0
			OR @pDeptRID = t.wDeptRID
			)
		AND (
			@pStatus = ''
			OR @pStatus = t.wStatus
			);
			*/
END;
GO
