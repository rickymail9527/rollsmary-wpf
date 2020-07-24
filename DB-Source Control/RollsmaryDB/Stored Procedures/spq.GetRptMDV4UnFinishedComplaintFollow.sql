SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptMDV4UnFinishedComplaintFollow]
(@pAgentCodeIn AS VARCHAR(14))
AS
BEGIN
    SET NOCOUNT ON;

    SELECT ROW_NUMBER() OVER (PARTITION BY ecf.wComplaintRid ORDER BY ecf.wTranDt) AS wSeqNo,
           ecf.RowID,
           ecf.wComplaintRid,
           ecf.wTranDt,
           mu.wCName AS wFollowByCName,
           md.wCName AS wFollowDeptCdCName,
           ecf.wSolveDt,
           ecf.wContent,
           ecf.wSolveContent,
           ecf.wPreventContent
    FROM CRM.dbo.eComplaintFollow AS ecf
    INNER JOIN CRM.dbo.eComplaint AS ec
        ON ec.RowID = ecf.wComplaintRid
    LEFT JOIN dbo.mUsr AS mu
        ON mu.RowID = ecf.wFollowBy
    LEFT JOIN dbo.mDepartment AS md
        ON md.wCode = ecf.wFollowDeptCd
           AND md.wUserLineGrp = ''
    WHERE ecf.wStatus = 'A'
          AND ec.wStatus = 'A'
          AND ec.wComplaintStatus IN ( N'PROGRESS', N'UNTREATED' )
          AND ec.wAgentCodeIn = @pAgentCodeIn
    ORDER BY ecf.wComplaintRid,
             ecf.wTranDt;
END;

GO
