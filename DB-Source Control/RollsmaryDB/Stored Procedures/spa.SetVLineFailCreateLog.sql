SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

-- =============================================
CREATE PROCEDURE [spa].[SetVLineFailCreateLog](
    @pSrcPlatform	VARCHAR(15) = '', --'ROLLSMARY', 'ROLIPAD' 
	@pData			NVARCHAR(MAX) = N'',
	@pUpdBy			BIGINT = 0,
	@pAuthBy		BIGINT = 0,
	@pErrCode	INT OUTPUT,
	@pErrMsg	NVARCHAR(4000) OUTPUT
	
/*
*/
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @sBeginTranCount INT = 0

	SET @sBeginTranCount = @@trancount;

	SELECT @pErrCode = 0, @pErrMsg = '';

	BEGIN TRY
		IF (@pSrcPlatform NOT IN ('ROLLSMARY', 'ROLIPAD'))
		BEGIN
			SET @pErrCode = 9001
			SET @pErrMsg = N'ERR_SRC_PLATFORM'
			RETURN;
		END
		
		IF (@pData = '')
		BEGIN
			SET @pErrCode = 9002
			SET @pErrMsg = N'ERR_DATA'
			RETURN;
		END
		
		IF (@pUpdBy = 0 OR @pAuthBy = 0)
		BEGIN
			SET @pErrCode = 9003
			SET @pErrMsg = N'ERR_UPDBY_OR_AUTHBY'
			RETURN;
		END
		---------------------------------------------------------------------
		IF @sBeginTranCount = 0
		BEGIN
			BEGIN TRAN
		END

		INSERT INTO RollsMary_Sync.dbo.eVLineFailCreateLog
		(
		    wCurDateTime,
		    wSrcPlatform,
		    wData,
		    wUpdBy,
		    wAuthBy
		)
		VALUES
		(   dbo.fnUTC8Now(), -- wCurDateTime - datetime2(7)
		    @pSrcPlatform,            -- wSrcPlatform - varchar(15)
		    @pData,           -- wData - nvarchar(max)
		    @pUpdBy,             -- wUpdBy - bigint
		    @pAuthBy              -- wAuthBy - bigint
		    )
		
		IF @sBeginTranCount = 0
			AND @@trancount > 0
		BEGIN
			COMMIT
		END
	END TRY
	BEGIN CATCH
		DECLARE @sErrorNum INT,
			@sCatchErrorMessage NVARCHAR(4000),
			@xstate INT,
			@sProcedureName VARCHAR(100),
			@sRtnCodeLog INT,
			@sErrMessageLog NVARCHAR(4000)

		SELECT @sErrorNum = ERROR_NUMBER(),
			@sCatchErrorMessage = ERROR_MESSAGE(),
			@xstate = XACT_STATE(),
			@sProcedureName = OBJECT_NAME(@@PROCID)

		IF ISNULL(@pErrCode, 0) = 0
		BEGIN
			SET @pErrCode = 999;
		END

		SET @pErrMsg = CONCAT (
				@pErrMsg,
				CHAR(10),
				'(',
				@sErrorNum,
				') ',
				@sCatchErrorMessage
				);

		IF @sBeginTranCount = 0
			AND (
				@xstate = 1
				OR @xstate = - 1
				)
		BEGIN
			-- transaction created within this sp
			ROLLBACK;
		END

		-- Write Log
		EXEC spa.WriteErrorLog 10,
			10,
			@sProcedureName,
			@pErrMsg,
			@sRtnCodeLog OUTPUT,
			@sErrMessageLog OUTPUT
	END CATCH

END
GO
