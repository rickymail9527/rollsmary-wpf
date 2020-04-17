SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptMDV4UnFinishedAdviceLst]
(@pAgentCodeIn AS VARCHAR(14))
AS
BEGIN;
	SET NOCOUNT ON;

    WITH cteData AS
    (
        SELECT ea.RowID,
               ea.wRefNo,
               ea.wCrtDt,
               recBy.wCName AS wReceivedByCName,
               recDept.wCName AS wReceivedDeptCdCName,
               mtype.wTitle AS wTypeCName,
               mstype.wTitle AS wSubTypeCName,
               mlust.wTitle AS wAdviceStatusCName,
               ea.wAim,
               ea.wContent
        FROM CRM.dbo.eAdvice AS ea
        LEFT JOIN CRM.dbo.mLookUp AS mlust
            ON mlust.wType = 'ADVICE_STATUS'
               AND mlust.wLangCd = 'zh-tw'
               AND mlust.wCode = ea.wAdviceStatus
        LEFT JOIN CRM.dbo.mLookUp AS mtype
            ON mtype.wType = 'ADVICE_TYPE'
               AND mtype.wLangCd = 'zh-tw'
               AND mtype.wCode = ea.wType
        LEFT JOIN CRM.dbo.mLookUp AS mstype
            ON mstype.wType = 'ADVICE_SUB_TYPE'
               AND mstype.wLangCd = 'zh-tw'
               AND mstype.wCode = ea.wSubType
        LEFT JOIN dbo.mUsr AS recBy
            ON recBy.RowID = ea.wReceivedBy
        LEFT JOIN dbo.mDepartment AS recDept
            ON recDept.wCode = ea.wReceivedDeptCd
               AND recDept.wUserLineGrp = ''
        WHERE ea.wAdviceStatus IN ( N'INPROGRESS', N'OPEN' )
              AND ea.wStatus = 'A'
              AND ea.wAgentCodeIn = @pAgentCodeIn
    ),
         cteCnt AS
    (
        SELECT d.wTypeCName,
               COUNT(1) AS wCnt
        FROM cteData AS d
        GROUP BY d.wTypeCName
    )
    SELECT d.RowID,
           d.wRefNo,
           d.wCrtDt,
           d.wReceivedByCName,
           d.wReceivedDeptCdCName,
           d.wTypeCName,
           d.wSubTypeCName,
           d.wAdviceStatusCName,
           d.wAim,
           d.wContent,
           c.wCnt
    FROM cteData AS d
    INNER JOIN cteCnt AS c
        ON c.wTypeCName = d.wTypeCName
    ORDER BY c.wTypeCName,
             d.wCrtDt;
END;

GO
