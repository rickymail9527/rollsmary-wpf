CREATE PROCEDURE [spq].[GetBFTran_ByRowID]
	/*
		版面:月結-->積分累數管理,消費-->欠前消費管理

		[spq].[GetBFTran_ByRowID] 1000020574
	*/
	@pRowId bigint
AS
BEGIN

	WITH cteVw AS(	
		Select b.RowID, c.wLocation as wCompLocation,c.wLocationGrp as wCompLocationGrp,b.wCompNo, b.wCageCodeIn, b.wPeriodCodeIn, b.wPeriodCodeIn_Process, b.wDate, b.wShift, b.wCurDateTime, b.wTranNo, b.wAgentCodeIn, 
			b.wFrAgentCodeIn, b.wCurrCode, b.wInAmt, b.wOutAmt, b.wExpirePeriod, b.wActionType, b.wItemGrp, b.wRemark, 
			b.wTotSetAmt, b.wLastSettleDate, b.wSettleTranNo, b.wStatus, b.wUpdBy, b.wUpdDt,
			(b.wInAmt - b.wTotSetAmt) as wOutstandAmt,
			b.wFxRate,b.wInAmtHKD,b.wOutAmtHKD,b.wTotSetAmtHKD,(b.wInAmtHKD - b.wTotSetAmtHKD) as wOutstandAmtHKD,b.wGuid,
			c.wCName as wCompCName, c.wEName as wCompEName, c.wSortSeq as wCompSeq,
			p.wCName as wUpdCName, p.wName as wUpdEName,		
			a.wAgentCode as wAgentCode, a.wCName as wAgentCName, a.wEName as wAgentEName, a.wAgentCode_Display, a.wLineGrp, a.wViewGrp,
			a1.wAgentCode as wFrAgentCode, a1.wCName as wFrAgentCName, a1.wEName as wFrAgentEName, a1.wLineGrp as wFrLineGrp,
			substring(b.wPeriodCodeIn, 4, 6) as wYearMth, 
			substring(b.wPeriodCodeIn_Process, 4, 6) as wYearMth_Process, 0 as wUpdExpItem,
			b.wBFRID, b1.wInAmt as wBF_Amt, (b1.wInAmt-b1.wTotSetAmt) as wBF_OutstandAmt, 
			(CASE WHEN b.wBFRID is null THEN null ELSE '*' END) as wBF_IndivdualSet,
			b.wPointType, b.wMonthlyInterestRID, b.wIsTransfer
		From eBFTran b
		Left Join eBFTran b1 on b1.RowID = b.wBFRID
		Left Join eBFTranSettle s on b.wActionType != '' And s.wSettleRID=b.RowID	
		Left Join mCompany c on c.wCompNo = b.wCompNo
		Left Join mUsr p on p.RowId = b.wUpdBy	
		Left Join mAgent a on a.wAgentCodeIn = b.wAgentCodeIn And upper(a.wType)='AGENT'
		Left Join mAgent a1 on a1.wAgentCodeIn = b.wFrAgentCodeIn And upper(a1.wType)='AGENT'	
	)
	SELECT  [RowID]
      ,[wCompLocation]
      ,[wCompLocationGrp]
      ,[wCompNo]
      ,[wCageCodeIn]
      ,[wPeriodCodeIn]
      ,[wPeriodCodeIn_Process]
      ,[wDate]
      ,[wShift]
      ,[wCurDateTime]
      ,[wTranNo]
      ,[wAgentCodeIn]
      ,[wFrAgentCodeIn]
      ,[wCurrCode]
      ,[wInAmt]
      ,[wOutAmt]
      ,[wExpirePeriod]
      ,[wActionType]
      ,[wItemGrp]
      ,[wRemark]
      ,[wTotSetAmt]
      ,[wLastSettleDate]
      ,[wSettleTranNo]
      ,[wStatus]
      ,[wUpdBy]
      ,[wUpdDt]
      ,[wOutstandAmt]
      ,[wFxRate]
      ,[wInAmtHKD]
      ,[wOutAmtHKD]
      ,[wTotSetAmtHKD]
      ,[wOutstandAmtHKD]
      ,[wCompCName]
      ,[wCompEName]
      ,[wCompSeq]
      ,[wUpdCName]
      ,[wUpdEName]
      ,[wAgentCode]
      ,[wAgentCName]
      ,[wAgentEName]
      ,[wAgentCode_Display]
      ,[wLineGrp]
      ,[wViewGrp]
      ,[wFrAgentCode]
      ,[wFrAgentCName]
      ,[wFrAgentEName]
      ,[wFrLineGrp]
      ,[wYearMth]
      ,[wYearMth_Process]
      ,[wUpdExpItem]
      ,[wBFRID]
      ,[wBF_Amt]
      ,[wBF_OutstandAmt]
      ,[wBF_IndivdualSet]
	  ,[wPointType]
	  ,[wMonthlyInterestRID]
	  ,[wIsTransfer]
  FROM cteVw WHERE RowID = ISNULL(@pRowId, RowID);
END