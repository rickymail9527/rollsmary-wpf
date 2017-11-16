CREATE PROCEDURE [spq].[GetBFTranRtn_ByBFRID]
	@pBFRID bigint
AS
BEGIN
	--RowID,wYearMth,wSettleDateTime,wCurrCode,wAmount,wType,wRemark
	Select  DISTINCT(sd.RowID), sd.wBFRID, sd.wSettleRID, sd.wAmount, sd.wUpdBy, sd.wUpdDt,(sp.wYear + sp.wMonth) as wYearMth,
			sd.wCurrCode,s.wCurDateTime as wSettleDateTime,s.wRemark			
	From eBFTranSettle sd
	Left Join eBFTran s on s.RowID = sd.wSettleRID
	Left Join mSettlePeriod sp on sp.wPeriodCodeIn = s.wPeriodCodeIn
	WHERE sd.wBFRID = ISNULL(@pBFRID, sd.wBFRID) 
		  ORDER BY wSettleDateTime DESC;
END