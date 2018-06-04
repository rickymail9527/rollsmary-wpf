SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO




CREATE VIEW [dbo].[vwBFTranRtn]
AS
	Select sd.RowID, sd.wCompNo, sd.wCageCodeIn, sd.wBFRID, sd.wSettleRID, sd.wAmount, sd.wUpdBy, sd.wUpdDt,
			s.wDate as wSettleDate, s.wShift as wSettleShift,  s.wCurDateTime as wSettleDateTime, s.wActionType, s.wRemark,
			c.wCName as wCompCName, a.wCName as wAgentName, p.wCName as wUpdCName, 
			(sp.wYear + sp.wMonth) as wYearMth,sd.wCurrCode
	From eBFTranSettle sd
	Left Join eBFTran s on s.RowID = sd.wSettleRID
	Left Join eBFTran t on t.RowID = sd.wBFRID
	Left Join mAgent a on a.wAgentCodeIn = s.wAgentCodeIn
	Left Join mSettlePeriod sp on sp.wPeriodCodeIn = s.wPeriodCodeIn
	Left Join mCompany c on c.wCompNo = s.wCompNo
	Left Join mUsr p on p.RowId = s.wUpdBy







GO
