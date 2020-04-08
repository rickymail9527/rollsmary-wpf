SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO






CREATE VIEW [dbo].[vwOperateTranSettle]
AS
select	
	OTS.RowID,
	OTS.wOperateTranRID, OTS.wOperateCompRID, OTS.wOperateCompDtlRID, OTS.wAgentCodeIn, OTS.wShare, OTS.wCommRate, 
	OTS.wRatio, OTS.wCapitalCurrCode, OTS.wCapitalCommission, OTS.wCapitalRealWinLoss_Org, OTS.wCapitalRealWinLoss, OTS.wCustCurrCode, OTS.wCustCommission, 
	OTS.wCustRealWinLoss, OTS.wCommissionHKD, OTS.wRealWinLossHKD, OTS.wRealWinLossDiffHKD,(OTS.wRealWinLossHKD + OTS.wRealWinLossDiffHKD) as wRealWinLossHKD_Total,
	OTS.wCommissionDiffHKD, 
	OTS.wExchangeDiffHKD, OTS.wSettleDateTime, OTS.wType, OTS.wProfitRatio, OTS.wUpdBy, OTS.wUpdDt,
	(OPC.wCompCName) as wCName
	From 
		eOperateTranSettle as OTS
	Left join 
		vwOperateComp as OPC on OTS.wOperateCompRID=OPC.RowID










GO
