SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetIOUPenalty_ByRowID]
/*
	版面：罰息調整管理Dtl
	Exec [spq].[GetIOUPenalty_ByRowID] 1000557979
*/
	@pRowID Bigint
AS
BEGIN
	WITH cteAllIOUPenalty AS 
     (
	   SELECT RowID, wCompNo, wCageCodeIn, wDate, wShift, wCurDateTime, wPeriodCodeIn, wTranNo, wAgentCodeIn, wIOURid, wRefNo, 
	   wCreateDate, wAmount,wAmountHKD, wCreditDays, wPenaltyStartDate, wBFRemain,wBFRemainHKD, wCurrCode,wFxRate, wRtnAmt, wRtnAmtHKD, 
	   wRtnDate, wPenaltyDays, wPenaltyRate, wCurPenalty,wCurPenaltyHKD, wRemainAmt,wRemainAmtHKD, wDisable_Permanent, wDisable_Current, 
	   wDisable_Penalty, wInAmt,wInAmtHKD, wOutAmt, wOutAmtHKD,wSettleTranNo, wTotSettleAmt, wTotSettleAmtHKD, wItemType, wRemark, 
	   wUpdBy, wUpdDt, wStatus, wActionType, wLastSettleDate, wPenaltyRID, wSystem, wMType, wSettleType
	   FROM dbo.eIOUPenalty AS eip WITH (NOLOCK)
	   UNION ALL
	   SELECT RowID, wCompNo, wCageCodeIn, wDate, wShift, wCurDateTime, wPeriodCodeIn, wTranNo, wAgentCodeIn, wIOURid, wRefNo, 
	   wCreateDate, wAmount,wAmountHKD, wCreditDays, wPenaltyStartDate, wBFRemain,wBFRemainHKD, wCurrCode,wFxRate, wRtnAmt, wRtnAmtHKD, 
	   wRtnDate, wPenaltyDays, wPenaltyRate, wCurPenalty,wCurPenaltyHKD, wRemainAmt,wRemainAmtHKD, wDisable_Permanent, wDisable_Current, 
	   wDisable_Penalty, wInAmt,wInAmtHKD, wOutAmt, wOutAmtHKD,wSettleTranNo, wTotSettleAmt, wTotSettleAmtHKD, wItemType, wRemark, 
	   wUpdBy, wUpdDt, wStatus, wActionType, wLastSettleDate, wPenaltyRID, wSystem, wMType, wSettleType 
	   FROM arch.vwIOUPenalty AS vip WITH (NOLOCK)
     )
	Select  b.RowID, c.wLocation as wCompLocation,c.wLocationGrp as wCompLocationGrp,b.wCompNo, b.wCageCodeIn, b.wDate, b.wShift, b.wCurDateTime, b.wPeriodCodeIn, b.wTranNo, 
			b.wAgentCodeIn, b.wIOURid, b.wRefNo, b.wCreateDate, b.wAmount,b.wAmountHKD, b.wCreditDays, b.wPenaltyStartDate, b.wBFRemain,b.wBFRemainHKD,
			c.wCurrCode as wCompCurrCode,b.wCurrCode,b.wFxRate,
			b.wRtnAmt,b.wRtnAmtHKD, b.wRtnDate, b.wPenaltyDays, b.wPenaltyRate, b.wCurPenalty,b.wCurPenaltyHKD, b.wRemainAmt,b.wRemainAmtHKD, 
			b.wDisable_Permanent, b.wDisable_Current, b.wDisable_Penalty, b.wInAmt,b.wInAmtHKD, b.wOutAmt, b.wOutAmtHKD,b.wSettleTranNo, b.wTotSettleAmt, b.wTotSettleAmtHKD,
			b.wItemType, b.wRemark, b.wUpdBy, b.wUpdDt, b.wStatus, b.wActionType, b.wLastSettleDate, b.wPenaltyRID,
			b.wSystem, (b.wCurPenalty - b.wTotSettleAmt) as wOutstandAmt,(b.wCurPenaltyHKD - b.wTotSettleAmtHKD) as wOutstandAmtHKD,
			c.wCName as wCompCName, c.wEName as wCompEName, c.wSortSeq as wCompSeq,
			p.wCName as wUpdCName, p.wName as wUpdEName,		
			a.wAgentCode as wAgentCode, a.wCName as wAgentCName, a.wEName as wAgentEName, a.wLineGrp, a.wViewGrp, a.wAgentCode_Display,
			substring(b.wPeriodCodeIn, 4, 6) as wYearMth, 0 as wUpdExpItem,
			(CASE WHEN b.wDisable_Current =1 THEN '*' ELSE null END) as wDisable_CurrentSign,
			(CASE WHEN b.wDisable_Permanent =1 THEN '*' ELSE null END) as wDisable_PermanentSign,
			(CASE WHEN b.wDisable_Penalty =1 THEN '*' ELSE null END) as wDisable_PenaltySign,
			substring(bf.wPeriodCodeIn, 4, 6) as wPen_YearMth, bf.wRefNo as wPen_RefNo,		
			bf.wPenaltyDays as wPen_PenaltyDay, bf.wPenaltyRate as  wPen_PenaltyRate, 
			bf.wCurPenalty as wPen_CurPenalty, (bf.wCurPenalty-bf.wTotSettleAmt) as wPen_OutstandAmt,
			bf.wCurPenaltyHKD as wPen_CurPenaltHKDy, (bf.wCurPenaltyHKD-bf.wTotSettleAmtHKD) as wPen_OutstandAmtHKD,
			(CASE WHEN isnull(b.wMType,'') = '' THEN 'IOU' ELSE b.wMType END) as wMType,
			b.wSettleType
		From cteAllIOUPenalty b
		Left Join cteAllIOUPenalty bf on bf.RowID=b.wPenaltyRID
		Left Join mCompany c on c.wCompNo = b.wCompNo
		Left Join mUsr p on p.RowId = b.wUpdBy	
		Left Join mAgent a on a.wAgentCodeIn = b.wAgentCodeIn And upper(a.wType)='AGENT'
	WHERE b.RowID = @pRowID
END

GO
