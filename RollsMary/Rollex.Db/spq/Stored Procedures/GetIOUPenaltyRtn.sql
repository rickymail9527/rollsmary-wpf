CREATE PROCEDURE [spq].[GetIOUPenaltyRtn]
	@pPenaltyRID BIGINT
AS
BEGIN
	Select DISTINCT sd.RowID, sd.wAmount,s.wRemark,
		s.wCurDateTime as wSettleDateTime, (sp.wYear + sp.wMonth) as wSettleYearMth
	From eIOUPenaltySettle sd
		Left Join eIOUPenalty s on s.RowID = sd.wSettleRID
		Left Join mSettlePeriod sp on sp.wPeriodCodeIn = s.wPeriodCodeIn
	WHERE sd.wPenaltyRID = @pPenaltyRID
	ORDER BY s.wCurDateTime DESC 
END
