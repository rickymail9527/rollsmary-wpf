SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE VIEW [dbo].[vwRollTran]
AS
WITH cteCustWinLossTran AS (SELECT        wRollTranNo, COUNT(*) AS wPlaceCount, SUM(wWinLoss) AS wPlaceWinLoss
                                                                    FROM            dbo.eCustWinLossTran
                                                                    GROUP BY wRollTranNo), cteHasOperate AS
    (SELECT        wTranNo, COUNT(*) AS wOpCnt
      FROM            dbo.eRollTranDtlOperate
      GROUP BY wTranNo)
    SELECT        rt.RowID, rt.wCompNo, rt.wCageCodeIn, rt.wTranNo, rt.wDate, rt.wShift, rt.wInDateTime, rt.wOutDateTime, rt.wCounter, rt.wRollCount, rt.wChipCode, rt.wAgentCodeIn, 
                              rt.wCurrCode, rt.wFxRate, rt.wCardCode, rt.wRolling, rt.wRollingKey, rt.wCustWinLoss, rt.wStatus, ISNULL(rt.wStatus_Place, N'O') AS wStatus_Place, 
                              rt.wStatus_SMS, rt.wPeriodCodeIn, rt.wUpdBy, rt.wUpdDt, rt.wAgentStaffName, rt.wIsOperateTran, a.wAgentCode, a.wAgentCode_Old, a.wCName, a.wLineGrp, a.wType AS wAgentType, 
                              a.wSort1, a.wSort2, a.wSort3, rt.wRollingKey AS wCapital, rt.wIsCageFirst, rt.wIsGrpFirst, rt.wRefNoOperate, rt.wRefNoForeign, rt.wRefNoBPlay, cwt.wPlaceCount, 
                              cwt.wPlaceWinLoss, a.wAgentCode_Display, otd.RowID AS wOperateTranDtlRID, otd.wStatusOperate AS wOpStatusOperate, otd.wStatusPlace AS wOpStatusPlace, 
                              otd.wAmount AS wOpAmount, otd.wRolling AS wOpRolling, otd.wWinLoss AS wOpWinLoss, otd.wCapitalTemp AS wOpCapitalTemp, hasOp.wOpCnt, 
                              mc.wCName AS wCageName, rt.wTelbSessionID AS wTelbSessionID, rt.wPlayType, rt.wShowType
     FROM            dbo.eRollTran AS rt LEFT OUTER JOIN
                              dbo.mAgent AS a WITH (NOLOCK) ON rt.wAgentCodeIn = a.wAgentCodeIn AND a.wStatus = 'A' LEFT OUTER JOIN
                              cteCustWinLossTran AS cwt ON cwt.wRollTranNo = rt.wTranNo LEFT OUTER JOIN
                              dbo.eOperateTranDtl AS otd ON otd.wRollTranNo = rt.wTranNo LEFT OUTER JOIN
                              cteHasOperate AS hasOp ON hasOp.wTranNo = rt.wTranNo LEFT OUTER JOIN
                              dbo.mCage AS mc ON mc.wCageCodeIn = rt.wCageCodeIn AND mc.wStatus = 'A'

GO
