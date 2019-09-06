SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetTeamLst_ByUsr] (
    @pUsrRID AS  BIGINT,
    @pDeptRID AS BIGINT,
    @pInTeam AS  CHAR(1)
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @sNow DATETIME2 = dbo.fnUTC8Now();

    SELECT
	   ISNULL(etm.RowID, 0) AS RowID,
	   ISNULL(etm.wUsrRID, 0) AS wUsrRID,
	   ISNULL(etm.wRole, '') AS wRole,
	   ISNULL(etm.wCreateDt, @sNow) AS wCreateDt,
	   mt.RowID AS wTeamRid,
	   mt.wName AS wTeamName,
	   mt.wDeptRID,
	   mt.wGroupID,
	   mt.wLocation,
	   IIF(etm.RowID IS NULL, 'N', 'Y') AS wInTeam
    FROM dbo.mTeam AS mt
    LEFT JOIN dbo.eTeamMembers AS etm ON etm.wTeamRID = mt.RowID
								 AND etm.wUsrRID = @pUsrRID
								 AND etm.wStatus = 'A'
								 AND etm.wYearMth = ''
    WHERE mt.wStatus = 'A'
		AND mt.wYearMth = ''
		AND (   mt.wDeptRID = @pDeptRID
			   OR ISNULL(@pDeptRID, 0) = 0
		    )
		AND (   ISNULL(@pInTeam, '') = ''
			   OR IIF(etm.RowID IS NULL, 'N', 'Y') = @pInTeam
		    )
    ORDER BY CASE WHEN etm.RowID IS NULL THEN 'N' ELSE 'Y' END DESC,
		   etm.wCreateDt,
		   wTeamName;
END;


GO
