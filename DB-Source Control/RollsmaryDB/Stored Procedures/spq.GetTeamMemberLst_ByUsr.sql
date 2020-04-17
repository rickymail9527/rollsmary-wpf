SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetTeamMemberLst_ByUsr] (
    @pUsrRID AS   BIGINT,
    @pDeptRID AS  BIGINT,
    @pPageNum AS  INT,
    @pPageSize AS INT
)
AS
BEGIN
    SET NOCOUNT ON;

    WITH cteData AS
    (
	   SELECT
		  mu.RowID AS wUsrRid,
		  mu.wCompNo,
		  mu.wCageCodeIn,
		  mu.wUsrId,
		  mu.wCName AS wUsrCName,
		  mu.wName AS wUsrEName,
		  etm.wRole,
		  mu.wDept,
		  md.RowID AS wDeptRid,
		  md.wCName AS wDeptCName,
		  COUNT(DISTINCT etm.RowID) AS wNumOfTeamIn
	   FROM dbo.mUsr AS mu
	   INNER JOIN dbo.mDepartment AS md ON md.wCode = mu.wDept
								    AND md.wUserLineGrp = mu.wLineGrp
	   LEFT JOIN dbo.eTeamMembers AS etm ON etm.wUsrRID = mu.RowID
	   WHERE mu.wStatus <> 'DELETED'
		    AND etm.wStatus = 'A'
		    AND etm.wYearMth = ''
		    AND etm.RowID IS NOT NULL
		    AND (	  mu.RowID = @pUsrRID
				  OR ISNULL(@pUsrRID, 0) = 0
			   )
		    AND (	  md.RowID = @pDeptRID
				  OR ISNULL(@pDeptRID, 0) = 0
			   )
	   GROUP BY mu.RowID,
			  mu.wCompNo,
			  mu.wCageCodeIn,
			  mu.wUsrId,
			  mu.wCName,
			  mu.wName,
			  etm.wRole,
			  mu.wDept,
			  md.RowID,
			  md.wCName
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
    ORDER BY d.wUsrId OFFSET @pPageSize * (@pPageNum - 1) ROWS FETCH NEXT @pPageSize ROWS ONLY
    OPTION (RECOMPILE);
END;


GO
