SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE VIEW
[scvfin].[vwRollTran]
AS
SELECT
RowID, wAgentCodeIn, wCompNo, wDate, wShift, wInDateTime, wOutDateTime, wCounter, wRollCount, wChipCode, wCurrCode, wCardCode, wRolling, wRollingKey, wCustWinLoss, wStatus, wStatus_Place, wStatus_SMS, wPeriodCodeIn, wUpdBy, wUpdDt, wAgentStaffName, wSettleInstantTranNo, wIsOperateTran, wIsGrpFirst, wIsCageFirst, wFxRate, wIsPotentialAgent, wPotentialFollowUpBy, wPotentialFollowUpDt, wTableType, wRefNoOperate, wRefNoForeign, wRefNoBPlay, wShowType, wCustType, wPlayType, wIsSCGunner, wPointSettleType, wTableCheckOutAmt, wTips, wWinLoss, wGuid, wArchive, wIsSkipNation, wSettleCurrCode
--*
FROM
eRollTran with (nolock)
GO
