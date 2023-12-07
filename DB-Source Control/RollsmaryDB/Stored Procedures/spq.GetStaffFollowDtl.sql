SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetStaffFollowDtl] (
	/*
		版面: 代理跟進管理, 代理跟進記錄
	*/
	@pUsrRid BIGINT,
	@pDeptRid BIGINT,
	@pTeamRid BIGINT,
	@pStatus CHAR = '',
	@pPageSize INT = 20,
	@pPageNum INT = 1
	/*
		exec [spq].[GetStaffFollowDtl] 0,0,0
	*/
	)
AS
BEGIN
	SET NOCOUNT ON;

	WITH cteData
	AS (
		SELECT maf.wAgentCodeIn,
			ma.wAgentCode_Display,
			ma.wCName,
			mu.wCName AS wUpdByCName,
			mafd.wUpdBy,
			mafd.wUpdDt,
			mafd.wStatus,
			mafd.RowID,
			mafd.wAgentFollowRid,
			mafd.wUsrRid,
			maf.wDeptRid,
			maf.wTeamRid,
			maf.wYearMth,
			mafd.wIsMainInCharge,
			mafd.wIsComm,
			'N' AS wIsNewComm
		FROM dbo.mAgentFollowDtl mafd 
		INNER JOIN dbo.mAgentFollow maf
			ON mafd.wAgentFollowRid = maf.RowID
			AND maf.wYearMth = ''
		INNER JOIN dbo.mAgent ma
			ON ma.wAgentCodeIn = maf.wAgentCodeIn
		LEFT JOIN dbo.mUsr mu
			ON maf.wUpdBy = mu.RowID
		WHERE 
			mafd.wYearMth = ''
		AND 
			(@pUsrRid = mafd.wUsrRid)
		AND 
			(@pDeptRid = 0 OR maf.wDeptRid = @pDeptRid)
		AND
			(@pTeamRid = 0 OR @pTeamRid = maf.wTeamRid)
		AND 
			(ISNULL(@pStatus, '') = '' OR @pStatus = mafd.wStatus)
		AND
			(mafd.wStatus = 'A' OR (mafd.wIsComm = 'Y' AND mafd.wStatus = 'T'))
		)
		,cteCnt
	AS (
		SELECT count(1) AS wRecordCount
		FROM cteData cd
		)
	SELECT cd.*, wRecordCount
	FROM cteData cd
		,cteCnt cc
	ORDER BY wAgentCodeIn OFFSET @pPageSize * (@pPageNum - 1) ROWS

	FETCH NEXT @pPageSize ROWS ONLY
END

GO
