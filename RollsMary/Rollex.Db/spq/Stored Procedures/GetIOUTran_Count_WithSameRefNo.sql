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

	SELECT @pRecordCount = COUNT(*) 
		FROM [dbo].[eIOUTran]
		WHERE (RowID <> @pRowID OR @pRowID = 0) AND wRefNo = @pRefNo;

END TRY
BEGIN CATCH	
	SET @pMsg = 'SYSTEM_ERROR';	
	-- Raise an error with the details of the exception
	DECLARE @ErrMsg AS nvarchar(4000), @ErrSeverity AS int, @dRtnCode AS int;
	SELECT @ErrMsg = ERROR_MESSAGE(), @ErrSeverity = ERROR_SEVERITY();	
	RAISERROR(@ErrMsg, @ErrSeverity, 1);
END CATCH
