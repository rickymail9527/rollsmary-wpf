SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetAgentFollow] (
	/*
		版面: 代理跟進管理, 代理跟進記錄

	*/
	
	@pAgentCodeIn VARCHAR(14),
	@pDeptRid BIGINT,
	@pLineGrp NVARCHAR(10),
	@pStatus CHAR(1),
	@pPageNum		AS int = 1,
	@pPageSize		AS int = 20

	/*
		exec [spq].[GetAgentFollow] '1000049270',10,'','A',1,20
		
	*/
	)

	
	
AS
BEGIN
	;WITH cteAgentFollow AS (
		SELECT DISTINCT maf.RowID,
			maf.wCurDateTime,
			maf.wAgentCodeIn,
			ma.wAgentCode_Display,
			maf.wDeptRid,
			md.wCode AS wDepartmentCode,
			maf.wTeamRid,
			mt.wName AS wTeamName,
			maf.wStatus,
			maf.wUpdBy,
			mu.wCName AS wUpdByCName,
			maf.wUpdDt
		FROM dbo.mAgentFollow maf
		INNER JOIN mAgentFollowDtl mafd
		ON maf.RowID = mafd.wAgentFollowRid AND mafd.wStatus = 'A' AND mafd.wYearMth = ''
		INNER JOIN dbo.mAgent ma
			ON ma.wAgentCodeIn = maf.wAgentCodeIn		
		LEFT JOIN dbo.mDepartment md
			ON md.RowID = maf.wDeptRid
		LEFT JOIN dbo.mTeam mt
			ON mt.RowID = maf.wTeamRid
			AND mt.wYearMth = ''
		LEFT JOIN dbo.mUsr mu
			ON maf.wUpdBy = mu.RowID
		WHERE (
				maf.wAgentCodeIn = @pAgentCodeIn
				OR @pAgentCodeIn = ''
				)
			AND (
				md.RowID = @pDeptRid
				OR @pDeptRid = 0
				)
			AND (
				md.wUserLineGrp = @pLineGrp
				OR @pLineGrp = ''
				)
			AND (
				maf.wStatus = @pStatus
				OR @pStatus IS NULL
				)
			AND maf.wYearMth = ''
	), tCount AS (
		SELECT COUNT(*) AS wRecordCount FROM cteAgentFollow
	)
	SELECT maf.RowID ,
           maf.wCurDateTime ,
           maf.wAgentCodeIn ,
           maf.wAgentCode_Display ,
           maf.wDeptRid ,
           maf.wDepartmentCode ,
           maf.wTeamRid ,
           maf.wTeamName ,
           maf.wStatus ,
           maf.wUpdBy ,
           maf.wUpdByCName ,
           maf.wUpdDt ,
           tCount.wRecordCount
	FROM cteAgentFollow AS maf,
		tCount
	ORDER BY RowID OFFSET(@pPageNum - 1) * @pPageSize ROWS
	FETCH NEXT @pPageSize ROWS ONLY;

END
GO
