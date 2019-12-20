SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetIOUPenaltyOutstanding]
	@pCompNo INT,
	--@pCageCodeIn VARCHAR(14),  
	@pAgentCodeIn VARCHAR(14),  
	@pCurrCode VARCHAR(3),
	@oOutstandAmt DECIMAL(18,4) OUTPUT
AS
BEGIN
     WITH cteAllIOUPenalty AS 
     (
	   SELECT RowID, wCurPenalty, wTotSettleAmt, wCompNo, wAgentCodeIn, wDisable_Current, wDisable_Permanent, wCurrCode 
	   FROM dbo.eIOUPenalty AS eip (NOLOCK)
	   UNION ALL
	   SELECT RowID, wCurPenalty, wTotSettleAmt, wCompNo, wAgentCodeIn, wDisable_Current, wDisable_Permanent, wCurrCode 
	   FROM arch.vwIOUPenalty AS vip (NOLOCK)
     )
	SELECT @oOutstandAmt = SUM(wCurPenalty - wTotSettleAmt) 
	FROM cteAllIOUPenalty
	WHERE (wCompNo = 0 OR wCompNo = @pCompNo)
		--AND (wCageCodeIn = '' OR wCageCodeIn = @pCageCodeIn)
		AND wAgentCodeIn = @pAgentCodeIn 
		AND wDisable_Current = 0 AND wDisable_Permanent = 0 --AND wCurPenalty - wTotSettleAmt > 0 
		AND wCurrCode = @pCurrCode
END


GO
