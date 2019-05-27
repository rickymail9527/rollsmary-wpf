CREATE PROCEDURE [dbo].[spaUpdateApiLog]
(
	@pApiRowId		BIGINT = 0,
    @pResponse		NVARCHAR(MAX),
    @pFailCnt		INT,
    @pStatus		VARCHAR(50),
	@pPostData		NVARCHAR(MAX)
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @sStatus   VARCHAR(50),
			@sRowID	   BIGINT,
			@sError	   NVARCHAR(100);

	SET TRANSACTION ISOLATION LEVEL REPEATABLE READ;
	BEGIN TRANSACTION;
	SELECT @sRowID = RowID, @sStatus = wStatus FROM [dbo].[eApiLog] WHERE RowID = @pApiRowId;

	IF (@sRowID IS NULL)
	BEGIN
		SET @sError = ' [dbo].[spaUpdateApiLog] Error,Record Not Exist In [eApiLog], RowId='+ CAST(@pApiRowId AS varchar(15)) ;
		RAISERROR(@sError, 16 , 1)
	END
	ELSE IF(@sStatus = 'C')
	BEGIN
		SET @sError = '[dbo].[spaUpdateApiLog] Error, Update Done Record In [eApiLog].eApiLog Status=C, RowId='+ CAST(@pApiRowId AS varchar(15));
		RAISERROR(@sError, 16 , 1)
	END

	UPDATE dbo.eApiLog SET wResponse = @pResponse, wFailCnt = @pFailCnt, wStatus = @pStatus, wUpdDt = GETDATE(),wPostData = @pPostData 
	WHERE RowID = @pApiRowId

	COMMIT
END