SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetQueryNotificationLastRowID] @pQueryName VARCHAR(100),
	@pLastRowId BIGINT,
	@pErrMessage NVARCHAR(2000) OUTPUT
AS
BEGIN
	SET NOCOUNT ON
	SET XACT_ABORT ON

	DECLARE @rCurrRowId BIGINT

	BEGIN TRY
		DECLARE @wStampDate DATETIME = GETUTCDATE()
		DECLARE @wStampUser VARCHAR(50) = SUSER_SNAME()

		SELECT TOP 1 @rCurrRowId = wLastRowID
		FROM [dbo].[mQueryNotification]
		WHERE wQueryName = @pQueryName

		SET @pErrMessage = ''

		BEGIN TRANSACTION t1

		IF @pLastRowId > 0
		BEGIN
			UPDATE [dbo].[mQueryNotification]
			SET wLastRowId = @pLastRowId
			WHERE wQueryName = @pQueryName
		END

		COMMIT TRANSACTION t1

		SET @pErrMessage = ''

		RETURN @rCurrRowId
	END TRY

	BEGIN CATCH
		DECLARE @ErrorSeverity INT;
		DECLARE @ErrorState INT;

		SELECT @ErrorSeverity = ERROR_SEVERITY(),
			@ErrorState = ERROR_STATE()

		SET @pErrMessage = '<ERR PROC: ' + ERROR_PROCEDURE() + '>' + CHAR(13) + '<Code:' + CONVERT(NVARCHAR, 
				ERROR_NUMBER()) + '>' + CHAR(10) + '<LINE:' + CAST(ERROR_LINE() AS VARCHAR(10)) + '>' + CHAR(13) + 
			CHAR(10) + '<MSG:' + SUBSTRING(ERROR_MESSAGE(), 0, 1500) + '>' + CHAR(13) + CHAR(10) + '<pQueryName:' + 
			fns.ToString(@pQueryName) + '>' + '<pLastRowId:' + fns.ToString(@pLastRowId) + '>'

		RAISERROR (
				@pErrMessage,
				@ErrorSeverity,
				@ErrorState
				)

		RETURN - 1
	END CATCH
END


GO
