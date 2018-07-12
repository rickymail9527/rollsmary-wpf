SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetIOUTran_Count_WithSameRefNo](
	@pRowID			BIGINT,
	@pRefNo			VARCHAR(15),
	@pRecordCount	INT				OUTPUT,
	@pMsg			NVARCHAR(100)	OUTPUT
)
AS
BEGIN TRY
	SET @pRowID = ISNULL(@pRowID,0);
	SET @pMsg = 'OK';

	WITH cteAllIOUTran AS (
		  SELECT RowID, wRefNo FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT RowID, wRefNo FROM arch.vwIOUTran AS vit
	)
	SELECT @pRecordCount = COUNT(*) 
		FROM cteAllIOUTran
		WHERE (RowID <> @pRowID OR @pRowID = 0) AND wRefNo = @pRefNo;

END TRY
BEGIN CATCH	
	SET @pMsg = 'SYSTEM_ERROR';	
	-- Raise an error with the details of the exception
	DECLARE @ErrMsg AS nvarchar(4000), @ErrSeverity AS int, @dRtnCode AS int;
	SELECT @ErrMsg = ERROR_MESSAGE(), @ErrSeverity = ERROR_SEVERITY();	
	RAISERROR(@ErrMsg, @ErrSeverity, 1);
END CATCH

GO
