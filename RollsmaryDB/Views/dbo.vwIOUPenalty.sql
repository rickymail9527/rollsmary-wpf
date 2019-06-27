SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE VIEW [dbo].[vwIOUPenalty]
AS
SELECT  b.RowID, c.wLocation AS wCompLocation,c.wLocationGrp AS wCompLocationGrp,b.wCompNo, b.wCageCodeIn, b.wDate, b.wShift, b.wCurDateTime, b.wPeriodCodeIn, b.wTranNo, 
		b.wAgentCodeIn, b.wIOURid, b.wRefNo, b.wCreateDate, b.wAmount,b.wAmountHKD, b.wCreditDays, b.wPenaltyStartDate, b.wBFRemain,b.wBFRemainHKD,
		c.wCurrCode AS wCompCurrCode,b.wCurrCode,b.wFxRate,
		b.wRtnAmt,b.wRtnAmtHKD, b.wRtnDate, b.wPenaltyDays, b.wPenaltyRate, b.wCurPenalty,b.wCurPenaltyHKD, b.wRemainAmt,b.wRemainAmtHKD, 
		b.wDisable_Permanent, b.wDisable_Current, b.wInAmt,b.wInAmtHKD, b.wOutAmt, b.wOutAmtHKD,b.wSettleTranNo, b.wTotSettleAmt, b.wTotSettleAmtHKD,
		b.wItemType, b.wRemark, b.wUpdBy, b.wUpdDt, b.wStatus, b.wActionType, b.wLastSettleDate, b.wPenaltyRID,
		b.wSystem, (b.wCurPenalty - b.wTotSettleAmt) AS wOutstandAmt,(b.wCurPenaltyHKD - b.wTotSettleAmtHKD) AS wOutstandAmtHKD,
		c.wCName AS wCompCName, c.wEName AS wCompEName, c.wSortSeq AS wCompSeq,
		p.wCName AS wUpdCName, p.wName AS wUpdEName,		
		a.wAgentCode AS wAgentCode, a.wCName AS wAgentCName, a.wEName AS wAgentEName, a.wLineGrp, a.wViewGrp, a.wAgentCode_Display,
		SUBSTRING(b.wPeriodCodeIn, 4, 6) AS wYearMth, 0 AS wUpdExpItem,
		(CASE WHEN b.wDisable_Current =1 THEN '*' ELSE NULL END) AS wDisable_CurrentSign,
		(CASE WHEN b.wDisable_Permanent =1 THEN '*' ELSE NULL END) AS wDisable_PermanentSign,
		SUBSTRING(bf.wPeriodCodeIn, 4, 6) AS wPen_YearMth, bf.wRefNo AS wPen_RefNo,		
		bf.wPenaltyDays AS wPen_PenaltyDay, bf.wPenaltyRate AS  wPen_PenaltyRate, 
		bf.wCurPenalty AS wPen_CurPenalty, (bf.wCurPenalty-bf.wTotSettleAmt) AS wPen_OutstandAmt,
		bf.wCurPenaltyHKD AS wPen_CurPenaltHKDy, (bf.wCurPenaltyHKD-bf.wTotSettleAmtHKD) AS wPen_OutstandAmtHKD,
		(CASE WHEN ISNULL(b.wMType,'') = '' THEN 'IOU' ELSE b.wMType END) AS wMType,
		b.wSettleType,b.wGuid
	FROM eIOUPenalty b
	LEFT JOIN eIOUPenalty bf ON bf.RowID=b.wPenaltyRID
	LEFT JOIN mCompany c ON c.wCompNo = b.wCompNo
	LEFT JOIN mUsr p ON p.RowId = b.wUpdBy	
	LEFT JOIN mAgent a ON a.wAgentCodeIn = b.wAgentCodeIn AND UPPER(a.wType)='AGENT'	
	--Left Join mSettlePeriod sp on sp.wPeriodCodeIn = b.wPeriodCodeIn
	--Left Join mSettlePeriod spb on spb.wPeriodCodeIn = bf.wPeriodCodeIn	























GO
