SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRoleTargetLst_ByHeader] (
    @pDeptRid BIGINT,
    @pRole    VARCHAR(30),
    @pYearMth VARCHAR(6),
    @pGroupID VARCHAR(10),
    @pPageNum INT = 1 ,
    @pPageSize INT = 20
)
AS
BEGIN
    SET NOCOUNT ON;

    WITH cteLastUpdate AS
    (
	   SELECT
		  ert.wDeptRid,
		  ert.wRole,
		  ert.wYearMth,
		  ert.wGroupID,
		  MAX(ert.wUpdDt) AS wUpdDt
	   FROM dbo.eRoleTarget AS ert
	   GROUP BY ert.wDeptRid,
			  ert.wRole,
			  ert.wYearMth,
			  ert.wGroupID
    ),
	    cteData AS
    (
	   SELECT DISTINCT
		  md.wCName AS wDeptCName,
		  ert.wDeptRid,
		  ert.wRole,
		  ert.wYearMth,
		  ert.wGroupID,
		  mu.wCName AS wUpdBy,
		  clu.wUpdDt
	   FROM dbo.eRoleTarget AS ert
	   INNER JOIN cteLastUpdate AS clu ON clu.wDeptRid = ert.wDeptRid
								   AND clu.wGroupID = ert.wGroupID
								   AND clu.wRole = ert.wRole
								   AND clu.wYearMth = ert.wYearMth
								   AND ert.wUpdDt = clu.wUpdDt
	   INNER JOIN dbo.mDepartment AS md ON md.RowID = ert.wDeptRid
	   INNER JOIN dbo.mUsr AS mu ON mu.RowID = ert.wUpdBy
	   WHERE ert.wUpdDt = clu.wUpdDt
		    AND ert.wStatus = 'A'
		    AND (	  ISNULL(@pDeptRid, 0) = 0
				  OR @pDeptRid = ert.wDeptRid
			   )
		    AND (	  ISNULL(@pRole, '') = ''
				  OR @pRole = ert.wRole
			   )
		    AND (	  ISNULL(@pYearMth, '') = ''
				  OR @pYearMth = ert.wYearMth
			   )
		    AND (	  ISNULL(@pGroupID, '') = ''
				  OR @pGroupID = ert.wGroupID
			   )
    ),
	    cteCount AS
    (
	   SELECT wRecordCount = COUNT(*)FROM cteData
    )
    SELECT
	   d.*,
	   c.wRecordCount
    FROM cteData d,
	    cteCount c
    ORDER BY d.wYearMth DESC,
		   d.wGroupID,
		   d.wRole OFFSET @pPageSize * (@pPageNum - 1) ROWS FETCH NEXT @pPageSize ROWS ONLY
    OPTION (RECOMPILE);
END;

GO
