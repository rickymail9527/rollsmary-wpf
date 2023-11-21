SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetSupremeQueryNotification_LatestUpdateTime] @pQueryName VARCHAR(100),
	@pLatestUpdateTime DATETIME2,
	@pErrMessage NVARCHAR(2000) OUTPUT
AS
BEGIN
	SET NOCOUNT ON
	SET XACT_ABORT ON

	DECLARE @rCurrRowId BIGINT

	BEGIN TRY
		DECLARE @wStampDate DATETIME = dbo.fnUTC8Now()
		DECLARE @wStampUser VARCHAR(50) = SUSER_SNAME()

		SELECT TOP 1 @rCurrRowId = LastRowID
		FROM [dbo].[SupremeQueryNotification]
		WHERE QueryName = @pQueryName

		SET @pErrMessage = ''

		BEGIN TRANSACTION t1

		UPDATE [dbo].[SupremeQueryNotification]
		SET LastestUpdateTime = ISNULL(@pLatestUpdateTime, @wStampDate)
		WHERE QueryName = @pQueryName

		COMMIT TRANSACTION t1

		SET @pErrMessage = ''

		RETURN 0
	END TRY

	BEGIN CATCH
		DECLARE @ErrorSeverity INT;
		DECLARE @ErrorState INT;

		SELECT @ErrorSeverity = ERROR_SEVERITY(),
			@ErrorState = ERROR_STATE()

		SET @pErrMessage = '<ERR PROC: ' + ERROR_PROCEDURE() + '>' + CHAR(13) + '<Code:' + CONVERT(NVARCHAR, 
				ERROR_NUMBER()) + '>' + CHAR(10) + '<LINE:' + CAST(ERROR_LINE() AS VARCHAR(10)) + '>' + CHAR(13) + 
			CHAR(10) + '<MSG:' + SUBSTRING(ERROR_MESSAGE(), 0, 1500) + '>' + CHAR(13) + CHAR(10) + '<pQueryName:' + 
			RollsMary.fns.ToString(@pQueryName) + '>' + '<pLatestUpdateTime:' + RollsMary.fns.ToString(@pLatestUpdateTime) + '>'

		RAISERROR (
				@pErrMessage,
				@ErrorSeverity,
				@ErrorState
				)

		RETURN - 1
	END CATCH
END

GO
