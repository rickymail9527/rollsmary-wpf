SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetAgentRemarkHisForAgentSummay]
(
    @pUserRid BIGINT,
    @pAgentCodeIn VARCHAR(14),
    @pCompNo INT,
    @pForFunc VARCHAR(200),
    @pLocation NVARCHAR(200)
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @sLineGrp NVARCHAR(10),
            @sDept VARCHAR(15);

    SELECT TOP 1
           @sLineGrp = wLineGrp,
           @sDept = ISNULL(wDept, '')
    FROM dbo.mUsr mu
    WHERE RowID = @pUserRid;

    WITH cteUpLvAgent
    AS (SELECT mal.wLvlAgentCodeIn
        FROM dbo.mAgentLevel mal
        WHERE mal.wAgentCodeIn = @pAgentCodeIn
              AND mal.wExpireYearMth = ''
              AND wType = 'AGENT'
              AND mal.wAgentCodeIn != mal.wLvlAgentCodeIn),
         vwView
    AS (SELECT arh.RowID,
               arh.wCompNo,
               arh.wCageCodeIn,
               arh.wAgentCodeIn,
               arh.wCurDateTime,
               arh.wForCompNo,
               arh.wRemark,
               arh.wLocation,
               arh.wImportance,
               arh.wExpireDatetime,
               arh.wCrtBy,
               arh.wUserLineGrp,
               arh.wType,
               arh.wUpdBy,
               arh.wUpdDt,
               arh.wCrtDept,
               arh.wForFunction,
               c.wCName AS wForCompCName,
               a.wAgentCode,
               a.wCName AS wAgentCName,
               uc.wCName AS wCrtByCName,
               uu.wCName AS wUpdByCName,
               uc.wUsrId,
               md.wCName AS wDeptDesc,
               a.wLineGrp,
               a.wAgentCode_Display,
               arh.wIsIncludeSubLevel
        FROM dbo.mAgentRemarkHis AS arh
            LEFT JOIN mCompany AS c
                ON arh.wForCompNo = c.wCompNo
            LEFT JOIN mAgent AS a
                ON arh.wAgentCodeIn = a.wAgentCodeIn
            LEFT JOIN dbo.mUsr AS uc
                ON arh.wCrtBy = uc.RowID
            LEFT JOIN dbo.mUsr AS uu
                ON arh.wUpdBy = uu.RowID
            --LEFT JOIN mLookUp lu
            --	ON lu.wCode = uu.wDept
            --		AND lu.wUserLineGrp = uu.wLineGrp
            --		AND lu.wType = 'DEPT'
            LEFT JOIN dbo.mDepartment md
                ON md.wCode = uu.wDept
                   AND md.wUserLineGrp = uu.wLineGrp)
    SELECT COUNT(RowID) OVER () AS wCnt,
           vw.RowID,
           vw.wCompNo,
           vw.wCageCodeIn,
           vw.wAgentCodeIn,
           vw.wCurDateTime,
           vw.wForCompNo,
           vw.wRemark,
           vw.wLocation,
           vw.wImportance,
           vw.wExpireDatetime,
           vw.wCrtBy,
           vw.wUserLineGrp,
           vw.wType,
           vw.wUpdBy,
           vw.wUpdDt,
           vw.wCrtDept,
           vw.wForCompCName,
           vw.wAgentCode,
           vw.wAgentCName,
           vw.wCrtByCName,
           vw.wUpdByCName,
           vw.wUsrId,
           ISNULL(vw.wLineGrp, '') AS wLineGrp,
           vw.wAgentCode_Display,
           vw.wForFunction,
           vw.wDeptDesc,
           ISNULL(vw.wForCompCName, N'集團') AS wForCompCNameForDG,
		   CASE WHEN cte.wLvlAgentCodeIn IS NULL THEN 'Y' ELSE 'N' END AS wIsBaseAgent
    FROM vwView vw
        LEFT JOIN cteUpLvAgent cte
            ON vw.wAgentCodeIn = cte.wLvlAgentCodeIn
    WHERE (
              wExpireDatetime IS NULL
              OR wExpireDatetime >= GETDATE()
          )
          AND
          (
              wLocation = ''
              OR
              (
                  wLocation LIKE '%' + @sDept + '%'
                  AND
                  (
                      ISNULL(@pLocation, '') = ''
                      OR [dbo].[fnIsForLocationExist](@pLocation, wLocation) > 0
                  )
              )
          )
          --AND (
          --	wForCompNo IS NULL
          --	OR wForCompNo = @pCompNo
          --	)
          AND
          (
              (wAgentCodeIn = @pAgentCodeIn)
              OR
              (
                  cte.wLvlAgentCodeIn IS NOT NULL
                  AND vw.wIsIncludeSubLevel = 'Y'
              )
          )
          AND
          (
              ISNULL(@pForFunc, '') = ''
              OR [dbo].[fnIsForFuncExist](@pForFunc, wForFunction) > 0
          )
		  AND 
		  (
			  vw.wUserLineGrp <> N'外OW'
			  OR vw.wUserLineGrp = @sLineGrp
		  )
    ORDER BY wImportance DESC,
             wCurDateTime DESC;
END;
GO
