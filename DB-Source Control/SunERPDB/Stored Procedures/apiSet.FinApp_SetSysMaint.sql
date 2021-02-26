SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiSet].[FinApp_SetSysMaint]
	@pIsMaintenance BIT,
	@pDataJson      NVARCHAR(MAX),
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
AS
BEGIN TRY
	DECLARE @sBeginTranCount	INT = 0,
	        @sNow DATETIME2 = dbo.fnUTC8Now()

	DECLARE @sTestMode	INT = 0

	SET @sBeginTranCount = @@trancount;
	IF @sBeginTranCount = 0
		BEGIN
			BEGIN TRAN;
		END;
		
		UPDATE [dbo].[FinAppSysMaint] SET UpdDT = @sNow,
		IsMaintenance = @pIsMaintenance,
		DataJson = @pDataJson
		IF @@ROWCOUNT = 0 BEGIN
			INSERT INTO [dbo].[FinAppSysMaint]( IsMaintenance,   DataJson,   UpdDT)
			VALUES                            ( @pIsMaintenance, @pDataJson, @sNow)
		END

	IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	    IF @sTestMode = 1
			ROLLBACK;
		ELSE
			COMMIT;
	END

END TRY
BEGIN CATCH
		DECLARE @sErrorNum INT ,
            @sCatchErrorMessage NVARCHAR(4000) ,
            @xstate INT ,
            @sProcedureName VARCHAR(100) ,
            @sRtnCodeLog INT ,
            @sErrMessageLog NVARCHAR(4000),
			@sErrorMessage		NVARCHAR(4000);
        
		SET @sErrorNum = ERROR_NUMBER();
        SET @sCatchErrorMessage = ERROR_MESSAGE();
        SET @xstate = XACT_STATE();
        SET @sProcedureName = OBJECT_NAME(@@PROCID);
		
    IF ISNULL(@pErrCode, 0) = 0 BEGIN
        SET @pErrCode = 999;
    END
    SET @sErrorMessage = CONCAT(@pErrMsg, @sCatchErrorMessage);
    IF (@pErrMsg = '')
	SET @pErrMsg = CONCAT(@pErrMsg, @sCatchErrorMessage);
		
    IF @sBeginTranCount = 0 BEGIN
		IF @xstate <> 0
        ROLLBACK;
			        
    -- Write Log
  	EXEC SUNERP.spa.WriteErrorLog 10, 10, 'DB', 'ERROR', @sProcedureName, @sErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
	END
	ELSE
			THROW
END CATCH


GO
