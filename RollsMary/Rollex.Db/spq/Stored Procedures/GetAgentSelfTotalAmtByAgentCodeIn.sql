CREATE PROCEDURE [spq].[GetAgentSelfTotalAmtByAgentCodeIn](
	@pAgentCodeIn  			AS VARCHAR(14),
	@pAgentSelfTotalAmount  AS NUMERIC(18,4) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @sCount int;
	SELECT @sCount = COUNT(RowID) FROM eIOUTran WHERE wAgentCodeIn = @pAgentCodeIn
	IF(@sCount > 0)
	   SELECT @pAgentSelfTotalAmount = SUM(CASE WHEN (wTranType='IR' OR wTranType = 'SR' OR wTranType = 'CIR') THEN (-1*wAmount) ELSE wAmount END) 
	   FROM eIOUTran
	   WHERE wAgentCodeIn = @pAgentCodeIn
	ELSE BEGIN
	   SET @pAgentSelfTotalAmount = 0;
	END
	RETURN 0
END 
