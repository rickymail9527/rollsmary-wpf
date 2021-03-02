CREATE PROCEDURE  [spq].[GetSMSBPlaySettleHoldStore]
(
	@pGuid		  AS varchar(30),
	@pAgentCodeIn AS varchar(14)
)
AS
BEGIN
	SET NOCOUNT ON;
    
	SELECT ect.wAgentCodeIn, ect.wGuid,ect.wAmount, ect.wCurrCode FROM dbo.eCapitalTran ect WHERE ect.wGuid = @pGuid AND ect.wAgentCodeIn = @pAgentCodeIn AND ect.wTranType = 'CR' AND ect.wType = 'H'
END