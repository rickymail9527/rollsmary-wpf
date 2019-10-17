SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
--exec  [spq].[GetKPITeamTargetLst] '201510', 22,1,20

CREATE PROCEDURE [spq].[GetKPITeamTargetLst]
(
    @pYearMth  VARCHAR(6) = NULL,
    @pDeptRID  BIGINT = 0,
    @pPageNum  INT = 1,
    @pPageSize INT = 20
)
AS
BEGIN;
    WITH cteData AS
    (
        SELECT DISTINCT
               tt.wDeptRid,
               dp.wCName AS wDeptCName,
               tt.wYearMth,
               (
                   SELECT DISTINCT TOP 1
                          us.wCName
                   FROM dbo.eTeamTarget AS ett
                   INNER JOIN dbo.mUsr AS us
                       ON us.RowID = ett.wUpdBy
                   WHERE ett.wUpdDt = MAX(tt.wUpdDt)
               ) AS wUpdtName,
               MAX(tt.wUpdDt) AS wUpdDt
        FROM dbo.eTeamTarget AS tt
        INNER JOIN dbo.mDepartment AS dp
            ON dp.RowID = tt.wDeptRid
        WHERE tt.wKPIType = 'RollComm_MD'
              AND tt.wStatus = 'A'
              AND
              (
                  tt.wYearMth = @pYearMth
                  OR ISNULL(@pYearMth, '') = ''
              )
              AND
              (
                  tt.wDeptRid = @pDeptRID
                  OR ISNULL(@pDeptRID, 0) = 0
              )
        GROUP BY tt.wDeptRid,
                 dp.wCName,
                 tt.wYearMth
    ),
         cteCount AS
    (
        SELECT COUNT(*) AS wRecordCount
        FROM cteData
    )
    SELECT d.*,
           c.wRecordCount
    FROM cteData AS d,
         cteCount AS c
    ORDER BY d.wYearMth DESC,
             d.wDeptRid OFFSET @pPageSize * (@pPageNum - 1) ROWS FETCH NEXT @pPageSize ROWS ONLY
    OPTION (RECOMPILE);

END;
GO
