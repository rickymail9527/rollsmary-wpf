SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentAccountTypeTran_ByRowID]
	@pRowId	BIGINT
AS
BEGIN
	SET NOCOUNT ON
	SET TRANSACTION ISOLATION LEVEL REPEATABLE READ;
	BEGIN TRANSACTION;

	WITH cteData AS (
	   SELECT vaatt.RowID,
			vaatt.wBatchNo,
			vaatt.wDate,
			vaatt.wAgentCodeIn,
			vaatt.wAccountTypeFm,
			vaatt.wAccountTypeFmNum,
			vaatt.wAccountTypeTo,
			vaatt.wAccountTypeToNum,
			vaatt.wStatus,
			vaatt.wUpdBy,
			vaatt.wUpdDt,
			vaatt.wValidDate,
			vaatt.wRolling,
			vaatt.wCompNo FROM arch.vwAgentAccountTypeTran AS vaatt
	   UNION ALL
	   SELECT eaatt.RowID,
			eaatt.wBatchNo,
			eaatt.wDate,
			eaatt.wAgentCodeIn,
			eaatt.wAccountTypeFm,
			eaatt.wAccountTypeFmNum,
			eaatt.wAccountTypeTo,
			eaatt.wAccountTypeToNum,
			eaatt.wStatus,
			eaatt.wUpdBy,
			eaatt.wUpdDt,
			eaatt.wValidDate,
			eaatt.wRolling,
			eaatt.wCompNo FROM dbo.eAgentAccountTypeTran AS eaatt
	)
	SELECT 
		cd.RowID,
		cd.wBatchNo,
		cd.wDate,
		cd.wAgentCodeIn,
		cd.wAccountTypeFm,
		cd.wAccountTypeFmNum,
		cd.wAccountTypeTo,
		cd.wAccountTypeToNum,
		cd.wStatus,
		cd.wUpdBy,
		cd.wUpdDt,
		cd.wValidDate,
		cd.wRolling,
		cd.wCompNo
	FROM cteData cd

	COMMIT
END
GO
