SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetBFTran_ByRowID]
    /*
		版面:月結-->積分累數管理,消費-->欠前消費管理

		[spq].[GetBFTran_ByRowID] 1000020574

		2020-01-02 fixed修改了欠前消費和前累積分消費的時候wExpGroup和wSettleInstantTranNo變為null
	*/
    @pRowId BIGINT
AS
BEGIN

    WITH cteAllBFTran AS
    (
	   SELECT RowID, wCompNo, wCageCodeIn, wPeriodCodeIn, wPeriodCodeIn_Process, wDate, wShift, wCurDateTime, wTranNo, 
	   wAgentCodeIn, wFrAgentCodeIn, wCurrCode, wInAmt, wOutAmt, wExpirePeriod, wActionType, wItemGrp, wRemark, 
	   wTotSetAmt, wLastSettleDate, wSettleTranNo, wStatus, wUpdBy, wUpdDt, wFxRate, wInAmtHKD, wOutAmtHKD, wTotSetAmtHKD,wGuid,
	   wBFRID, wPointType, wMonthlyInterestRID, wIsTransfer, wExpGroup, wSettleInstantTranNo
	   FROM dbo.eBFTran AS ebt WITH (nolock)
	   UNION ALL
	   SELECT RowID, wCompNo, wCageCodeIn, wPeriodCodeIn, wPeriodCodeIn_Process, wDate, wShift, wCurDateTime, wTranNo, 
	   wAgentCodeIn, wFrAgentCodeIn, wCurrCode, wInAmt, wOutAmt, wExpirePeriod, wActionType, wItemGrp, wRemark, 
	   wTotSetAmt, wLastSettleDate, wSettleTranNo, wStatus, wUpdBy, wUpdDt, wFxRate, wInAmtHKD, wOutAmtHKD, wTotSetAmtHKD,wGuid,
	   wBFRID, wPointType, wMonthlyInterestRID, wIsTransfer, wExpGroup, wSettleInstantTranNo 
	   FROM arch.vwBFTran AS vbt WITH (nolock)
    ),
    cteAllBFTranSettle AS (
	   SELECT wBFRID, wAmount, wSettleRID, wSettleInstantTranNo FROM dbo.eBFTranSettle AS ebts WITH (nolock)
	   UNION ALL
	   SELECT wBFRID, wAmount, wSettleRID, wSettleInstantTranNo FROM arch.vwBFTranSettle AS vbts WITH (nolock)
    ),
	    cteVw AS
    (
	   Select b.RowID, c.wLocation as wCompLocation,c.wLocationGrp as wCompLocationGrp,b.wCompNo, b.wCageCodeIn, b.wPeriodCodeIn, 
	   b.wPeriodCodeIn_Process, b.wDate, b.wShift, b.wCurDateTime, b.wTranNo, b.wAgentCodeIn, 
			b.wFrAgentCodeIn, b.wCurrCode, b.wInAmt, b.wOutAmt, b.wExpirePeriod, b.wActionType, b.wItemGrp, b.wRemark, 
			b.wTotSetAmt, b.wLastSettleDate, b.wSettleTranNo, b.wStatus, b.wUpdBy, b.wUpdDt,
			(b.wInAmt - b.wTotSetAmt) as wOutstandAmt,
			b.wFxRate,b.wInAmtHKD,b.wOutAmtHKD,b.wTotSetAmtHKD,(b.wInAmtHKD - b.wTotSetAmtHKD) as wOutstandAmtHKD,b.wGuid,
			c.wCName as wCompCName, c.wEName as wCompEName, cg.wCName as wCageCName, cg.wEName As wCageEName, c.wSortSeq as wCompSeq,
			p.wCName as wUpdCName, p.wName as wUpdEName,		
			a.wAgentCode as wAgentCode, a.wCName as wAgentCName, a.wEName as wAgentEName, a.wAgentCode_Display, a.wLineGrp, a.wViewGrp,
			a1.wAgentCode as wFrAgentCode, a1.wCName as wFrAgentCName, a1.wEName as wFrAgentEName, a1.wLineGrp as wFrLineGrp,
			substring(b.wPeriodCodeIn, 4, 6) as wYearMth, 
			substring(b.wPeriodCodeIn_Process, 4, 6) as wYearMth_Process, 0 as wUpdExpItem,
			b.wBFRID, b1.wInAmt as wBF_Amt, (b1.wInAmt-b1.wTotSetAmt) as wBF_OutstandAmt, 
			(CASE WHEN b.wBFRID is null THEN null ELSE '*' END) as wBF_IndivdualSet,
			b.wPointType, b.wMonthlyInterestRID, b.wIsTransfer, b.wExpGroup, b.wSettleInstantTranNo
		From cteAllBFTran b
		Left Join cteAllBFTran b1 on b1.RowID = b.wBFRID
		Left Join cteAllBFTranSettle s on b.wActionType != '' And s.wSettleRID=b.RowID	
		Left Join dbo.mCompany c on c.wCompNo = b.wCompNo
		Left Join dbo.mCage cg on cg.wCageCode = b.wCageCodeIn
		Left Join dbo.mUsr p on p.RowID = b.wUpdBy	
		Left Join dbo.mAgent a on a.wAgentCodeIn = b.wAgentCodeIn And upper(a.wType)='AGENT'
		Left Join dbo.mAgent a1 on a1.wAgentCodeIn = b.wFrAgentCodeIn And upper(a1.wType)='AGENT'	
    )
    SELECT
	   cteVw.RowID,
	   cteVw.wCompLocation,
	   cteVw.wCompLocationGrp,
	   cteVw.wCompNo,
	   cteVw.wCageCodeIn,
	   cteVw.wPeriodCodeIn,
	   cteVw.wPeriodCodeIn_Process,
	   cteVw.wDate,
	   cteVw.wShift,
	   cteVw.wCurDateTime,
	   cteVw.wTranNo,
	   cteVw.wAgentCodeIn,
	   cteVw.wFrAgentCodeIn,
	   cteVw.wCurrCode,
	   cteVw.wInAmt,
	   cteVw.wOutAmt,
	   cteVw.wExpirePeriod,
	   cteVw.wActionType,
	   cteVw.wItemGrp,
	   cteVw.wRemark,
	   cteVw.wTotSetAmt,
	   cteVw.wLastSettleDate,
	   cteVw.wSettleTranNo,
	   cteVw.wStatus,
	   cteVw.wUpdBy,
	   cteVw.wUpdDt,
	   cteVw.wOutstandAmt,
	   cteVw.wFxRate,
	   cteVw.wInAmtHKD,
	   cteVw.wOutAmtHKD,
	   cteVw.wTotSetAmtHKD,
	   cteVw.wOutstandAmtHKD,
	   cteVw.wCompCName,
	   cteVw.wCompEName,
	   cteVw.wCageCName,
	   cteVw.wCageEName,
	   cteVw.wCompSeq,
	   cteVw.wUpdCName,
	   cteVw.wUpdEName,
	   cteVw.wAgentCode,
	   cteVw.wAgentCName,
	   cteVw.wAgentEName,
	   cteVw.wAgentCode_Display,
	   cteVw.wLineGrp,
	   cteVw.wViewGrp,
	   cteVw.wFrAgentCode,
	   cteVw.wFrAgentCName,
	   cteVw.wFrAgentEName,
	   cteVw.wFrLineGrp,
	   cteVw.wYearMth,
	   cteVw.wYearMth_Process,
	   cteVw.wUpdExpItem,
	   cteVw.wBFRID,
	   cteVw.wBF_Amt,
	   cteVw.wBF_OutstandAmt,
	   cteVw.wBF_IndivdualSet,
	   cteVw.wPointType,
	   cteVw.wMonthlyInterestRID,
	   cteVw.wIsTransfer,
	   cteVw.wExpGroup,
	   cteVw.wSettleInstantTranNo
    FROM cteVw
    WHERE cteVw.RowID = @pRowId
END;
GO
