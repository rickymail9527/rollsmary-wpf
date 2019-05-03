create PROCEDURE [spq].[GetAgentCardCashTran_ByRowID]
	@pRowID Bigint
AS
BEGIN
	SET NOCOUNT ON;


	SELECT
		[RowID]
      ,[wCompNo]
      ,[wCageCodeIn]
      ,[wCardCodeIn]
      ,[wCurDateTime]
      ,[wCashInAmt]
      ,[wBal]
      ,[wRemark]
      ,[wTxNo]
      ,[wUpdBy]
      ,[wUpdDt]
	FROM
		eAgentCardCashTran ac		
	WHERE 
		ac.RowID = @pRowID

	
END