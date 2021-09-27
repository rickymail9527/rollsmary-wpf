
CREATE PROCEDURE [spq].[GetCreditTranCapitalAmt]
	@pAgentCodeIn VARCHAR(14),
	@pCurrCode CHAR(3),
	@pStatus CHAR(1)
AS
BEGIN
	SET NOCOUNT ON

	SELECT [wAgentCodeIn]
		  ,[wCapitalAmt]
		  ,[wCapitalAmtDiff]
		  ,[wCurrCode]
	  FROM [dbo].[eCreditTran]
	  WHERE wCurrCode = @pCurrCode
		AND wAgentCodeIn = @pAgentCodeIn
		AND wStatus = @pStatus
	  ORDER BY dbo.eCreditTran.wCurDateTime DESC
END