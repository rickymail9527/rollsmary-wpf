SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO













CREATE VIEW [dbo].[vwBFTran]
AS
SELECT b.RowID, c.wLocation AS wCompLocation,c.wLocationGrp AS wCompLocationGrp,b.wCompNo, b.wCageCodeIn, b.wPeriodCodeIn, b.wPeriodCodeIn_Process, b.wDate, b.wShift, b.wCurDateTime, b.wTranNo, b.wAgentCodeIn, 
		b.wFrAgentCodeIn, b.wCurrCode, b.wInAmt, b.wOutAmt, b.wExpirePeriod, b.wActionType, b.wItemGrp, b.wRemark, 
		b.wTotSetAmt, b.wLastSettleDate, b.wSettleTranNo, b.wStatus, b.wUpdBy, b.wUpdDt,
		(b.wInAmt - b.wTotSetAmt) AS wOutstandAmt,
		b.wFxRate,b.wInAmtHKD,b.wOutAmtHKD,b.wTotSetAmtHKD,(b.wInAmtHKD - b.wTotSetAmtHKD) AS wOutstandAmtHKD,
		c.wCName AS wCompCName, c.wEName AS wCompEName, c.wSortSeq AS wCompSeq,
		p.wCName AS wUpdCName, p.wName AS wUpdEName,		
		a.wAgentCode AS wAgentCode, a.wCName AS wAgentCName, a.wEName AS wAgentEName, a.wAgentCode_Display, a.wLineGrp, a.wViewGrp,
		a1.wAgentCode AS wFrAgentCode, a1.wCName AS wFrAgentCName, a1.wEName AS wFrAgentEName, a1.wLineGrp AS wFrLineGrp,
		SUBSTRING(b.wPeriodCodeIn, 4, 6) AS wYearMth, 
		SUBSTRING(b.wPeriodCodeIn_Process, 4, 6) AS wYearMth_Process, 0 AS wUpdExpItem,
	    b.wBFRID, b1.wInAmt AS wBF_Amt, (b1.wInAmt-b1.wTotSetAmt) AS wBF_OutstandAmt, 
	    (CASE WHEN b.wBFRID IS NULL THEN NULL ELSE '*' END) AS wBF_IndivdualSet
	FROM eBFTran b
	LEFT JOIN eBFTran b1 ON b1.RowID = b.wBFRID
	LEFT JOIN eBFTranSettle s ON b.wActionType != '' AND s.wSettleRID=b.RowID	
	LEFT JOIN mCompany c ON c.wCompNo = b.wCompNo
	LEFT JOIN mUsr p ON p.RowId = b.wUpdBy	
	LEFT JOIN mAgent a ON a.wAgentCodeIn = b.wAgentCodeIn AND UPPER(a.wType)='AGENT'
	LEFT JOIN mAgent a1 ON a1.wAgentCodeIn = b.wFrAgentCodeIn AND UPPER(a1.wType)='AGENT'	
	--Left Join mSettlePeriod sp on sp.wPeriodCodeIn = b.wPeriodCodeIn
	--Left Join mSettlePeriod sp1 on sp1.wPeriodCodeIn = b.wPeriodCodeIn_Process

















GO
