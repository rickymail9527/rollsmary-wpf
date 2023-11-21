SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE VIEW [arch].[vwRollTran]
--2020-02-05 OP#36675,加wProgramCentreRID字段
AS
SELECT 
	arc.RowID ,
	arc.wCompNo ,
	arc.wCageCodeIn ,
	arc.wTranNo ,
	arc.wDate ,
	arc.wShift ,
	arc.wInDateTime ,
	arc.wOutDateTime ,
	arc.wCounter ,
	arc.wRollCount ,
	arc.wChipCode ,
	arc.wAgentCodeIn ,
	arc.wCurrCode ,
	arc.wCardCode ,
	arc.wRolling ,
	arc.wRollingKey ,
	arc.wCustWinLoss ,
	arc.wStatus ,
	arc.wStatus_Place ,
	arc.wStatus_SMS ,
	arc.wPeriodCodeIn ,
	arc.wUpdBy ,
	arc.wUpdDt ,
	arc.wAgentStaffName ,
	arc.wSettleInstantTranNo ,
	arc.wIsOperateTran ,
	arc.wIsGrpFirst ,
	arc.wIsCageFirst ,
	arc.wFxRate ,
	arc.wIsPotentialAgent ,
	arc.wPotentialFollowUpBy ,
	arc.wPotentialFollowUpDt ,
	arc.wTableType ,
	arc.wRefNoOperate ,
	arc.wRefNoForeign ,
	arc.wRefNoBPlay ,
	arc.wShowType ,
	arc.wTelbSessionID ,
	arc.wCustType ,
	arc.wPlayType ,
	arc.wIsSCGunner ,
	arc.wPointSettleType ,
	arc.wTableCheckOutAmt ,
	arc.wTips ,
	arc.wWinLoss ,
	arc.wGuid ,
	arc.wArchive ,
	arc.wIsSkipNation ,
	arc.wSettleCurrCode,
	arc.wProgramCentreRID,
	arc.wIsCheckOutSettle,
	arc.wIsHiddenPlay
FROM [RollsMary].[dbo].eRollTran AS arc
WHERE 1 = 0;

GO
