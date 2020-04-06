SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO




CREATE VIEW [dbo].[vwBFExpRtn]
AS
	Select sd.RowID, sd.wCompNo, sd.wCageCodeIn, sd.wExpRID, sd.wSettleRID, sd.wAmount, sd.wType, sd.wUpdBy, sd.wUpdDt,
			s.wDate as wSettleDate, s.wShift as wSettleShift, s.wCurDateTime as wSettleDateTime,
			c.wCName as wCompCName, a.wCName as wAgentName, p.wCName as wUpdCName, 
			sp.wYear, sp.wMonth
	From eExpTranSettle sd
	Left Join eExpTran s on s.RowID = sd.wSettleRID
	Left Join eExpTran t on t.RowID = sd.wExpRID
	Left Join mAgent a on a.wAgentCodeIn = s.wAgentCodeIn
	Left Join mSettlePeriod sp on sp.wPeriodCodeIn = s.wPeriodCodeIn
	Left Join mCompany c on c.wCompNo = s.wCompNo
	Left Join mUsr p on p.RowId = s.wUpdBy 






GO
