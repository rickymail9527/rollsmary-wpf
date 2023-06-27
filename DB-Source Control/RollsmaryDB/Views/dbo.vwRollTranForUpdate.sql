SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE VIEW [dbo].[vwRollTranForUpdate]
AS
SELECT        rt.RowID, rt.wCompNo, rt.wCageCodeIn, rt.wTranNo, rt.wDate, rt.wShift, rt.wInDateTime, rt.wOutDateTime, rt.wCounter, rt.wRollCount, rt.wChipCode, rt.wAgentCodeIn, 
                         rt.wCurrCode, rt.wCardCode, rt.wRolling, rt.wRollingKey, rt.wCustWinLoss, rt.wStatus, rt.wStatus_Place, rt.wStatus_SMS, rt.wPeriodCodeIn, rt.wUpdBy, rt.wUpdDt, 
                         rt.wAgentStaffName, a.wAgentCode, a.wCName, a.wLineGrp, a.wViewGrp, a.wType AS wAgentType, a.wAgentCode_Display, rt.wRollingKey AS wCapital, 
                         CASE WHEN iouB.wRollTranNo IS NULL THEN 0 ELSE 1 END AS wIsIOUBonusI,
						 (CASE WHEN ISNULL(rt.wRefNoOperate, '') = '' THEN '' ELSE rt.wRefNoOperate + ',' END + 
        				 CASE WHEN ISNULL(rt.wRefNoForeign, '') = '' THEN '' ELSE rt.wRefNoForeign + ',' END + 
						 ISNULL(rt.wRefNoBPlay, '')) as wRefNo, isnull(rt.wShowType,'') as wShowType
FROM            dbo.eRollTran AS rt LEFT OUTER JOIN
                         dbo.mAgent AS a WITH (NOLOCK) ON rt.wAgentCodeIn = a.wAgentCodeIn AND a.wStatus = 'A' LEFT OUTER JOIN
                             (SELECT        wRollTranNo
                               FROM            dbo.eIOUBonus
                               WHERE        (wStatus = 'I') AND (wPartialPercentage > 0)) AS iouB ON rt.RowID = iouB.wRollTranNo
GO
