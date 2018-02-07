CREATE PROCEDURE [spq].[GetAgentAccountTypeTran_ByRowID]
	@pRowId	BIGINT
AS
BEGIN
	SET NOCOUNT ON
	SET TRANSACTION ISOLATION LEVEL REPEATABLE READ;
	BEGIN TRANSACTION;

	SELECT 
		[RowID]
      ,[wBatchNo]
      ,[wDate]
      ,[wAgentCodeIn]
      ,[wAccountTypeFm]
      ,[wAccountTypeFmNum]
      ,[wAccountTypeTo]
      ,[wAccountTypeToNum]
      ,[wStatus]
      ,[wUpdBy]
      ,[wUpdDt]
      ,[wValidDate]
      ,[wRolling]
      ,[wCompNo]
	FROM [dbo].[eAgentAccountTypeTran]

	COMMIT
END
