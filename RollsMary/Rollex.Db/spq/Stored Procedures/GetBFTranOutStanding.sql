CREATE PROCEDURE [spq].[GetBFTranOutStanding]
	@pCompNo int,
	@pYearMth varchar(6),
	@pAgentCodeIn varchar(14),
	@pItemGrp varchar(15),
	@pCurrCode varchar(3),
	@pPointType varchar(20)
AS
BEGIN
	SELECT SUM(wInAmt - wTotSetAmt) as wOutstandAmt, SUM(wInAmtHKD - wTotSetAmtHKD) as wOutstandAmtHKD FROM eBFTran
	WHERE (@pCompNo = 0 OR wCompNo = @pCompNo)
	AND	wAgentCodeIn = @pAgentCodeIn AND wItemGrp = @pItemGrp AND (wInAmt - wTotSetAmt) > 0
	AND SUBSTRING(wPeriodCodeIn_Process,4,6) <= @pYearMth
	AND (wExpirePeriod = '' OR wExpirePeriod >= @pYearMth)
	AND (@pCurrCode='' OR wCurrCode = @pCurrCode)
	AND (ISNULL(@pPointType,'') = '' OR wPointType = @pPointType)
END