SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spq].[GetAgentFollowMovementLst]
    @pDeptCode      VARCHAR(50),
    @pLangCd        VARCHAR(10)
AS
    BEGIN
        SET NOCOUNT ON;

        DECLARE @sDeptRid BIGINT;

        SET @pLangCd = ISNULL(NULLIF(@pLangCd, ''), 'zh-TW');
        SET @sDeptRid = (SELECT TOP(1) RowID FROM RollsMary.dbo.mDepartment WHERE NULLIF(wUserLineGrp, '') IS NULL AND wIsRealDept = 'Y' AND wCode = @pDeptCode);

        SELECT afm.RowID,
               CrtDate = afm.CrtDt,
               CrtByName = c_usr.wCName,
               RecStatus = CASE afm.RecStatus WHEN 'P' THEN N'等待確認' WHEN 'C' THEN N'完成' ELSE N'' END,
               ApproveStatus = CASE afm.ApproveStatus WHEN 'S' THEN N'批准' WHEN 'R' THEN N'拒絕' ELSE N'' END,
               UpdDate = afm.UpdDt,
               UpdByName = u_usr.wCName,
               afm.ExportPDFVersion,
               afm.ExportPDFDate,
               ExportPDFBy = pdf_usr.wCName
        FROM dbo.AgentFollowMovement afm
        LEFT JOIN RollsMary.dbo.mUsr c_usr ON c_usr.RowID = afm.CrtBy
        LEFT JOIN RollsMary.dbo.mUsr u_usr ON u_usr.RowID = afm.UpdBy
        LEFT JOIN RollsMary.dbo.mUsr pdf_usr ON pdf_usr.RowID = afm.ExportPDFBy
        WHERE afm.[Status] = 'A'
            AND afm.DeptRID = @sDeptRid;
    END;
GO
