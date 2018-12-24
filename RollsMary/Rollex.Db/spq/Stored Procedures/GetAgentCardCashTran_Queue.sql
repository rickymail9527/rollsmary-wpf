CREATE PROCEDURE [spq].[GetAgentCardCashTran_Queue]
	@pRowID BIGINT
AS
BEGIN
	SET NOCOUNT ON
	SET TRANSACTION ISOLATION LEVEL REPEATABLE READ;
	BEGIN TRANSACTION;

	SELECT [RowID]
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
  FROM [dbo].[eAgentCardCashTran]
  WHERE RowID = @pRowID;
  COMMIT;
END
