SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE VIEW [dbo].[vwBonusPointsLog]
AS
SELECT        bpl.RowID, bpl.wBatchNo, bpl.wYearMth, bpl.wCurDateTime, bpl.wCompNo, bpl.wLineGrp, bpl.wAgentCodeIn, bpl.wLineRolling, bpl.wPoints, bpl.wReceive, 
                         bpl.wSubReceive, bpl.wExpired, DATEADD(DAY, - 1, DATEADD(MONTH, bpl.wExpired, CONVERT(date, bpl.wYearMth + '01', 102))) AS wExpireDate, bpl.wUpdBy, 
                         bpl.wUpdDt, bpl.wStatus, UpdUsr.wCName AS wUpdByCName, bpl.wApproveBy, bpl.wApproveDt, CASE WHEN bpl.wApproveBy IS NOT NULL 
                         THEN 'A' ELSE 'N' END AS wStatusA, AppUsr.wCName AS wAppByCName, bpl.wIsVoid, bpl.wRemark, ag.wAgentCode, ag.wCName, bpl.wSMSStatus, 
                         ag.wWrittenLang, ag.wTitle, ag.wAgentCode_Old, ISNULL(bpl.wRealReceive, bpl.wReceive) AS wRealReceive, ISNULL(bpl.wRolling, 0) AS wRolling, 
                         ag.wAccountType, ml.wTitle AS wAccountTypeTitle
FROM            dbo.eBonusPointsLog AS bpl INNER JOIN
                         dbo.mAgent AS ag ON ag.wAgentCodeIn = bpl.wAgentCodeIn LEFT OUTER JOIN
                         dbo.mUsr AS UpdUsr ON bpl.wUpdBy = UpdUsr.RowID LEFT OUTER JOIN
                         dbo.mUsr AS AppUsr ON bpl.wApproveBy = AppUsr.RowID LEFT OUTER JOIN
                         dbo.mAgentLevel AS al ON al.wLvlAgentCodeIn = ag.wAgentCodeIn AND al.wAgentCodeIn = ag.wAgentCodeIn LEFT OUTER JOIN
                         dbo.mLookUp AS ml ON ml.wType = 'AGENT_ACCT_TYPE' AND ag.wAccountType = ml.wCode
WHERE        (bpl.wIsVoid = 'N') AND (al.wAgentLevel >= 3) AND (ag.wIsShareGrp <> 'Y')

GO
