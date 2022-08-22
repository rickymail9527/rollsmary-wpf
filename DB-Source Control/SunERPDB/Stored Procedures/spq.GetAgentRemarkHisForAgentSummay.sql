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

    DECLARE 
	@sLineGrp NVARCHAR(10),
    @sDept VARCHAR(15),
	@sUserRid BIGINT = @pUserRid,
	@sAgentCodeIn VARCHAR(14) = @pAgentCodeIn,
	@sCompNo INT = @pCompNo,
	@sForFunc VARCHAR(200) = @pForFunc,
	@sLocation NVARCHAR(200) = @pLocation;

    SELECT TOP 1
           @sLineGrp = wLineGrp,
           @sDept = ISNULL(wDept, '')
    FROM RollsMary.dbo.mUsr mu
    WHERE RowID = @sUserRid;

    WITH cteUpLvAgent
    AS (SELECT mal.wLvlAgentCodeIn
        FROM RollsMary.dbo.mAgentLevel mal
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
        FROM RollsMary.dbo.mAgentRemarkHis AS arh
            LEFT JOIN RollsMary.dbo.mCompany AS c
                ON arh.wForCompNo = c.wCompNo
            LEFT JOIN RollsMary.dbo.mAgent AS a
                ON arh.wAgentCodeIn = a.wAgentCodeIn
            LEFT JOIN RollsMary.dbo.mUsr AS uc
                ON arh.wCrtBy = uc.RowID
            LEFT JOIN RollsMary.dbo.mUsr AS uu
                ON arh.wUpdBy = uu.RowID
            LEFT JOIN RollsMary.dbo.mDepartment md
                ON md.wCode = uu.wDept
                   AND md.wUserLineGrp = uu.wLineGrp)
    SELECT COUNT(RowID) OVER () AS Cnt,
           vw.RowID,
           vw.wCompNo AS CompNo,
           vw.wCageCodeIn AS CageCodeIn,
           vw.wAgentCodeIn AS AgentCodeIn,
           vw.wCurDateTime AS CurDateTime,
           vw.wForCompNo AS ForCompNo,
           vw.wRemark AS Remark,
           vw.wLocation AS RemarkLocation, -- result col name changed to avoid reserved words  
           vw.wImportance AS Importance,
           vw.wExpireDatetime AS ExpireDatetime,
           vw.wCrtBy AS CrtBy,
           vw.wUserLineGrp AS UserLineGrp,
           vw.wType AS RemarkType, -- result col name changed to avoid reserved words  
           vw.wUpdBy AS UpdBy,
           vw.wUpdDt AS UpdDt,
           vw.wCrtDept AS CrtDept,
           vw.wForCompCName AS ForCompCName,
           vw.wAgentCode AS AgentCode,
           vw.wAgentCName AS AgentCName,
           vw.wCrtByCName AS CrtByCName,
           vw.wUpdByCName AS UpdByCName,
           vw.wUsrId AS UsrId,
           vw.wLineGrp AS LineGrp,
           vw.wAgentCode_Display AS AgentCode_Display,
           vw.wForFunction AS ForFunction,
           vw.wDeptDesc AS DeptDesc,
           ISNULL(vw.wForCompCName, N'集團') AS ForCompCNameForDG,
		   CASE WHEN cte.wLvlAgentCodeIn IS NULL THEN 'Y' ELSE 'N' END AS IsBaseAgent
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
                      ISNULL(@sLocation, '') = ''
                      OR RollsMary.[dbo].[fnIsForLocationExist](@sLocation, wLocation) > 0
                  )
              )
          )
          --AND (
          --	wForCompNo IS NULL
          --	OR wForCompNo = @sCompNo
          --	)
          AND
          (
              (wAgentCodeIn = @sAgentCodeIn)
              OR
              (
                  cte.wLvlAgentCodeIn IS NOT NULL
                  AND vw.wIsIncludeSubLevel = 'Y'
              )
          )
          AND
          (
              ISNULL(@sForFunc, '') = ''
              OR RollsMary.[dbo].[fnIsForFuncExist](@sForFunc, wForFunction) > 0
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
