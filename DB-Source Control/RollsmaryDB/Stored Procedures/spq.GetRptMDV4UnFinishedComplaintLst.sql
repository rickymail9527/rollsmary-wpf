SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptMDV4UnFinishedComplaintLst]
(@pAgentCodeIn AS VARCHAR(14))
AS
BEGIN;
    SET NOCOUNT ON;

    WITH cteData AS
    (
        SELECT ec.RowID,
               ec.wTranDt,
               ec.wRefNo,
               ec.wComplainantName,
               cat.wTitle AS wTypeCName,
               cha.wTitle AS wChannelCName,
               recBy.wCName AS wReceivedByCName,
               recDept.wCName AS wReceivedDeptCdCName,
               ec.wReceivedLocation,
               compBy.wCName AS wComplainByCName,
               compDept.wCName AS wComplainDeptCdCName,
               ec.wComplainLocation,
               mc.wCName AS wComplainCompCName,
               mlust.wTitle AS wComplaintStatusCName,
               ec.wIntroduction,
               ec.wContent
        FROM CRM.dbo.eComplaint AS ec
        LEFT JOIN CRM.dbo.mLookUp AS cat
            ON cat.wType = 'COMPLAINT_CATEGORY'
               AND cat.wCode = ec.wType
               AND cat.wLangCd = 'zh-tw'
        LEFT JOIN CRM.dbo.mLookUp AS cha
            ON cha.wType = 'COMPLAINT_FROM'
               AND cha.wCode = ec.wChannel
               AND cha.wLangCd = 'zh-tw'
        LEFT JOIN dbo.mUsr AS recBy
            ON recBy.RowID = ec.wReceivedBy
        LEFT JOIN dbo.mDepartment AS recDept
            ON recDept.wCode = ec.wReceivedDeptCd
               AND recDept.wUserLineGrp = ''
        LEFT JOIN dbo.mUsr AS compBy
            ON compBy.RowID = ec.wComplainBy
        LEFT JOIN dbo.mDepartment AS compDept
            ON compDept.wCode = ec.wComplainDeptCd
               AND compDept.wUserLineGrp = ''
        LEFT JOIN dbo.mCompany AS mc
            ON mc.wCompNo = ec.wComplainCompNo
        LEFT JOIN CRM.dbo.mLookUp AS mlust
            ON mlust.wType = 'OTHER_COMPLAINT'
               AND mlust.wCode = ec.wComplaintStatus
               AND mlust.wLangCd = 'zh-tw'
        WHERE ec.wComplaintStatus IN ( N'PROGRESS', N'UNTREATED' )
              AND ec.wStatus = 'A'
              AND ec.wAgentCodeIn = @pAgentCodeIn
    ),
         cteCnt AS
    (
        SELECT COUNT(1) AS wCnt
        FROM cteData AS d
    )
    SELECT *
    FROM cteData AS d,
         cteCnt AS c
    ORDER BY d.wTranDt;
END;

GO
