SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [spq].[GetSMSBPlaySettleHoldStore]
(
	@pGuid		  AS varchar(30),
	@pAgentCodeIn AS varchar(14)
)
AS
BEGIN
	SET NOCOUNT ON;
    
	;WITH cteAllCapitalTran AS (
		SELECT RowID, wAgentCodeIn, wGuid, wAmount, wCurrCode, wTranType, wType FROM dbo.eCapitalTran AS ect WITH (nolock)
		UNION ALL
		SELECT RowID, wAgentCodeIn, wGuid, wAmount, wCurrCode, wTranType, wType FROM arch.vwCapitalTran AS vct WITH (nolock) 
	)
	SELECT ect.wAgentCodeIn, ect.wGuid,ect.wAmount, ect.wCurrCode FROM cteAllCapitalTran ect WHERE ect.wGuid = @pGuid AND ect.wAgentCodeIn = @pAgentCodeIn AND ect.wTranType = 'CR' AND ect.wType = 'H'
END

GO
