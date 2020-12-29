CREATE PROCEDURE [spq].[GetIOUPenaltyOutstanding]
	@pCompNo INT,
	@pAgentCodeIn VARCHAR(14),  
	@pCurrCode VARCHAR(3),
	@oOutstandAmt DECIMAL(18,4) OUTPUT
AS
BEGIN
	SELECT @oOutstandAmt = SUM(wCurPenalty - wTotSettleAmt) 
	FROM eIOUPenalty
	WHERE (wCompNo = 0 OR wCompNo = @pCompNo)
		AND wAgentCodeIn = @pAgentCodeIn 
		AND wDisable_Current = 0 AND wDisable_Permanent = 0 --AND wCurPenalty - wTotSettleAmt > 0 
		AND wCurrCode = @pCurrCode
END
