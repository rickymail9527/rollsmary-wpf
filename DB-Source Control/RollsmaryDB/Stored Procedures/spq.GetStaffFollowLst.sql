SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetStaffFollowLst]
/*跟進管理*/
	@pUsrRid bigint,
	@pDeptRid BIGINT,
	@pTeamRid BIGINT,
	@pLineGrp NVARCHAR(10),
	@pStatus varchar(1),
	@pUsrName NVARCHAR(30),
	@pPageSize INT = 20,
	@pPageNum INT = 1
AS
BEGIN
	SET NOCOUNT ON;

	WITH cteData
	AS (
		SELECT mafd.wUsrRid,
			mu.wCName,
			maf.wDeptRid,
			md.wCode AS wDepartmentCode,
			maf.wTeamRid,
			mt.wName AS wTeamName
		FROM dbo.mAgentFollowDtl mafd 
		INNER JOIN dbo.mUsr mu
			ON mu.RowID = mafd.wUsrRid
		INNER JOIN dbo.mAgentFollow maf
			ON mafd.wAgentFollowRid = maf.RowID
			AND maf.wYearMth = ''
		LEFT JOIN dbo.mDepartment md
			ON md.RowID = maf.wDeptRid
		LEFT JOIN dbo.mTeam mt
			ON mt.RowID = maf.wTeamRid
			AND mt.wYearMth = ''
		LEFT JOIN dbo.mUsr mud
			ON mafd.wUpdBy = mud.RowID
		WHERE 
			mafd.wYearMth = ''
		AND 
			(@pUsrRid = 0 OR @pUsrRid = mafd.wUsrRid)
		AND 
			(@pDeptRid = 0 OR md.RowID = @pDeptRid)
		AND
			(@pTeamRid = 0 OR @pTeamRid = maf.wTeamRid)
		AND
			(@pLineGrp = '' OR md.wUserLineGrp = @pLineGrp)
		AND
			(@pStatus = '' OR @pStatus = mafd.wStatus)
		AND
			(@pUsrName = '' OR mu.wCName LIKE '%'+@pUsrName+'%')
		GROUP BY mafd.wUsrRid, mu.wCName, maf.wDeptRid, md.wCode, maf.wTeamRid, mt.wName
		)
		,cteCnt
	AS (
		SELECT count(1) AS wRecordCount
		FROM cteData cd
		)
	SELECT cd.*, wRecordCount
	FROM cteData cd
		,cteCnt cc
	ORDER BY wUsrRid DESC,wCName --OFFSET @pPageSize * (@pPageNum - 1) ROWS

	--FETCH NEXT @pPageSize ROWS ONLY
	
END
GO
