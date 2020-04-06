SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentSelfTotalAmtByAgentCodeIn](
	@pAgentCodeIn  			AS VARCHAR(14),
	@pAgentSelfTotalAmount  AS NUMERIC(18,4) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @sCount int;
	WITH cteAllIOUTran AS (
		  SELECT RowID, wAgentCodeIn FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT RowID, wAgentCodeIn FROM arch.vwIOUTran AS vit
	)
	SELECT @sCount = COUNT(RowID) FROM cteAllIOUTran WHERE wAgentCodeIn = @pAgentCodeIn;

	IF(@sCount > 0)
	   WITH cteAllIOUTran AS (
		  SELECT RowID, wTranType, wAmount, wAgentCodeIn FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT RowID, wTranType, wAmount, wAgentCodeIn FROM arch.vwIOUTran AS vit
	   )
	   SELECT @pAgentSelfTotalAmount = SUM(CASE WHEN (wTranType='IR' OR wTranType = 'SR' OR wTranType = 'CIR' OR wTranType = 'PR') THEN (-1*wAmount) ELSE wAmount END) 
	   FROM cteAllIOUTran
	   WHERE wAgentCodeIn = @pAgentCodeIn
	ELSE BEGIN
	   SET @pAgentSelfTotalAmount = 0;
	END
	RETURN 0
END 

GO
