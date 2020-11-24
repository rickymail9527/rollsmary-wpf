SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiSet].[Finance_LogoutAndExpireCurrentJWTToken]
(
/*
	版面: 1.23 Logout and expire current JWT Token 登出電話戶口及取消JWT Token

	EXEC [apiSet].[Finance_LogoutAndExpireCurrentJWTToken] '86', '63636633', '1000031235', 'XXXXXXXX', 0,''
*/
    @pDialCode		VARCHAR(5),
	@pTel			VARCHAR(20),
	@pAgentCodeIn	VARCHAR(14),
	@pAppsId		VARCHAR(80),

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
	IF 1 = 1 BEGIN
		SELECT @pErrCode AS ErrCode
	END

	BEGIN TRY
	
		DECLARE @sReturnRID         BIGINT,
				@sJson              NVARCHAR(max)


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
				WHERE AgentCodeIn = @pAgentCodeIn
					AND DialCode = @pDialCode 
					AND Tel = @pTel
					AND AppsId = @pAppsId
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
			DECLARE @pRowID BIGINT;

			SET @pRowID = (SELECT TOP 1 faai.RowID 
							FROM dbo.FinanceAppsAccountInfo faai 
							WHERE faai.AgentCodeIn = @pAgentCodeIn 
								AND faai.DialCode = @pDialCode 
								AND faai.Tel = @pTel 
								AND faai.ActionType = 'APPS_LOGIN' 
								AND faai.ActionStatus = 'S'
							ORDER BY faai.RowID DESC)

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
