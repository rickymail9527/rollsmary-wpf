SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO










CREATE VIEW [dbo].[vwSettleItemSetOther]
AS
Select s.RowID, s.wCompNo, s.wCageCodeIn, s.wAgentCodeIn, s.wYearMth, s.wSetCode, lk.wTitle as wSetName, lk.wDescr as wSetDesc, s.wValue, s.wRemark, s.wUpdBy, s.wUpdDt,
		c.wCName as wCompCName, c.wEName as wCompEName, c.wSortSeq as wCompSeq,
		p.wCName as wUpdCName, p.wName as wUpdEName,s.wCurrCode,s.wFxRate,		
		a.wAgentCode as wAgentCode, a.wCName as wAgentCName, a.wEName as wAgentEName, a.wAgentCode_Display, a.wLineGrp, a.wSort1, a.wSort2, a.wSort3
	From eSettleItemSetOther s
	Left Join mCompany c on c.wCompNo = s.wCompNo	
	Left Join mUsr p on p.RowId = s.wUpdBy	
	Left Join mAgent a on a.wAgentCodeIn = s.wAgentCodeIn
	Left Join mLookUp lk on lk.wType ='SETTLE_OTHERSET' and lk.wCode=s.wSetCode











GO
