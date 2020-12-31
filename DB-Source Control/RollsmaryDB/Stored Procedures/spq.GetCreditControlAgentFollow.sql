SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCreditControlAgentFollow] (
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
			maf.CurDateTime AS wCurDateTime,
			maf.AgentCodeIn AS wAgentCodeIn,
			ma.wAgentCode_Display,
			maf.DeptRid AS wDeptRid,
			md.wCode AS wDepartmentCode,
			maf.TeamRid AS wTeamRid,
			mt.wName AS wTeamName,
			maf.Status AS wStatus,
			maf.UpdBy AS wUpdBy,
			mu.wCName AS wUpdByCName,
			maf.UpdDt AS wUpdDt
		FROM SUNERP.dbo.AgentFollow maf
		INNER JOIN  SUNERP.dbo.AgentFollowDtl mafd
		ON maf.RowID = mafd.AgentFollowRid AND mafd.Status = 'A' AND mafd.YearMth = ''
		INNER JOIN dbo.mAgent ma
			ON ma.wAgentCodeIn = maf.AgentCodeIn		
		LEFT JOIN dbo.mDepartment md ON md.RowID = maf.DeptRid AND md.wCode='CENTRALCREDIT'
		LEFT JOIN dbo.mTeam mt
			ON mt.RowID = maf.TeamRid
			AND mt.wYearMth = ''
		LEFT JOIN dbo.mUsr mu
			ON maf.UpdBy = mu.RowID
		WHERE (
				maf.AgentCodeIn = @pAgentCodeIn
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
				maf.Status = @pStatus
				OR @pStatus IS NULL
				)
			AND maf.YearMth = ''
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
