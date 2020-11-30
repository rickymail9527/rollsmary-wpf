SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiSet].[Finance_LogoutAgentTel]
(
/*
	版面: 15.8 Logout Agent Tel [BO] 停用戶口電話號碼

	EXEC [apiSet].[Finance_LogoutAgentTel] @pRowID = 1, @pUpdBy = 3300010001, @pErrCode = 0, @pErrMsg = ''
*/
	@pRowID             BIGINT,
	@pUpdBy				BIGINT,

	@pErrCode			INT				OUTPUT,
    @pErrMsg			NVARCHAR(200)	OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sBeginTranCount	INT = 0,
			@sNow				DATETIME2 = dbo.fnUTC8Now(),
			@sTestMode			INT = 0

	SET @sBeginTranCount = @@trancount;
	SET @pErrCode = 0;
	SET @pErrMsg = '';

	--DBML
	IF 1 = 0 BEGIN
		SELECT @pErrCode AS ErrCode
	END

	BEGIN TRY
		IF (SELECT COUNT(mu.RowID) FROM Rollsmary.dbo.mUsr mu WHERE mu.RowID = @pUpdBy) < 1
		BEGIN
			SET @pErrCode = 1001;
			SET @pErrMsg = 'ERR_INVALID_ACTION_CODE';
			RAISERROR(@pErrMsg,16,1);
		END	
		
		DECLARE @sAgentCodeIn       VARCHAR(14),
	            @sDialCode			VARCHAR(5),
	            @sTel				VARCHAR(20),
				@sReturnRID         BIGINT,
				@sJson              NVARCHAR(max)

		SELECT @sAgentCodeIn = AgentCodeIn,
		       @sDialCode = DialCode,
			   @sTel = Tel
		FROM [dbo].[FinanceAppsAccountInfo]
		WHERE RowID = @pRowID
		AND ActionType = 'APPS_LOGIN'
		AND ActionStatus = 'S'
		IF  @@ROWCOUNT = 0 BEGIN
			SET @pErrCode = 1011
			SET @pErrMsg = 'ERR_INVALID_TEL'
			RAISERROR(@pErrMsg, 16, 1);
		END

		IF @sBeginTranCount = 0
		BEGIN
			BEGIN TRAN;
		END;

		BEGIN

			SET @sJson = (
				SELECT 
					RowID,
					CrtTimestamp,
					AppsId,
					AgentCodeIn,
					DialCode,
					Tel,
					TokenUID,
					'T' AS RecStatus,   --Terminate
					@sNow AS UpdDt, 
					'U' AS RecordState  --Update		
				FROM [dbo].[FinanceAppsRefreshToken]
				WHERE AgentCodeIn = @sAgentCodeIn
					AND DialCode = @sDialCode 
					AND Tel = @sTel
					AND RecStatus = 'A'
				FOR JSON PATH)
			-- terminate current login session
			EXEC [spa].[SetFinanceAppsRefreshToken] @pBaseJson = '', 
			                                        @pJson = @sJson, 
			                                        @pIsReturnRID = 'N',
			                                        @pErrCode = @pErrCode OUTPUT, 
			                                        @pErrMsg = @pErrMsg OUTPUT
			IF @pErrCode > 0 BEGIN
				RAISERROR(@pErrMsg, 16, 1);
			END

			-- update account info logoutTimestamp
			DECLARE @sJsonData NVARCHAR(max) = (
				SELECT @pRowID AS wRowID,
				       @sNow AS wLogoutTimestamp
				FOR JSON PATH
			)
			EXEC [spa].[SetFinanceAppsAccountInfo] 	@pActionType = 'U',              
		                                            @pJsonData = @sJsonData,         
		                                            @pErrCode = @pErrCode OUTPUT,    
		                                            @pErrMsg = @pErrMsg OUTPUT,      
		                                            @pReturnRID = @sReturnRID OUTPUT
			IF @pErrCode > 0 BEGIN
				RAISERROR(@pErrMsg, 16, 1);
			END
		END

		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        IF @sTestMode = 1
				ROLLBACK;
			ELSE
				COMMIT;
	    END
	END TRY
	BEGIN CATCH
			DECLARE @sErrorNum			INT,
					@sCatchErrorMessage NVARCHAR(4000),
					@xstate				INT,
					@sProcedureName		VARCHAR(100),
					@sRtnCodeLog		INT,
					@sErrMessageLog		NVARCHAR(4000);
        
            SET  @sErrorNum = ERROR_NUMBER();
            SET	 @sCatchErrorMessage = ERROR_MESSAGE();
			SET	 @xstate = XACT_STATE();
            SET  @sProcedureName = OBJECT_NAME(@@PROCID);
		
            IF ISNULL(@pErrCode, 0) = 0
                BEGIN
                    SET @pErrCode = 999;
                END;
            SET @pErrMsg = CONCAT('(', @sErrorNum, ') ', @sCatchErrorMessage);
		
            IF @sBeginTranCount = 0 BEGIN
                IF @xstate <> 0 ROLLBACK;
		
                -- Write Log
                EXEC spa.WriteErrorLog 0, 0, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
            END;
            ELSE THROW;;
	 END CATCH
END
GO
