SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE VIEW [dbo].[vwIOUPenaltyRtn]
AS
	Select sd.RowID, sd.wCompNo, sd.wCageCodeIn, sd.wPenaltyRID, sd.wSettleRID, sd.wAmount, sd.wType, sd.wUpdBy, sd.wUpdDt,
			s.wDate as wSettleDate, s.wCurDateTime as wSettleDateTime, s.wRemark, t.wRefNo,	
			c.wCName as wCompCName, a.wCName as wAgentName, p.wCName as wUpdCName, 
			sp.wYear, sp.wMonth, (sp.wYear + sp.wMonth) as wSettleYearMth,
			(CASE WHEN  isnull(sd.wMType,'') = '' THEN 'IOU' ELSE sd.wMType END ) as wMType 
	From eIOUPenaltySettle sd
	Left Join eIOUPenalty t on t.RowID = sd.wPenaltyRID
	Left Join eIOUPenalty s on s.RowID = sd.wSettleRID
	Left Join mAgent a on a.wAgentCodeIn = s.wAgentCodeIn
	Left Join mSettlePeriod sp on sp.wPeriodCodeIn = s.wPeriodCodeIn
	Left Join mCompany c on c.wCompNo = s.wCompNo
	Left Join mUsr p on p.RowId = s.wUpdBy 





GO
