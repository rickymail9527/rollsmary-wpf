SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiSet].[FinApp_LogoutAndExpireCurrentJWTToken]
(
/*
	版面: 1.23 Logout and expire current JWT Token 登出電話戶口及取消JWT Token

	EXEC [apiSet].[FinApp_LogoutAndExpireCurrentJWTToken] '86', '63636633',  'XXXXXXXX', 0, ''
*/
    @pDialCode		VARCHAR(5),
	@pTel			VARCHAR(20),
	@pAppsId		VARCHAR(80),
	@pAppType       VARCHAR(20),  --2021 Add AppType -kim 
	@pErrCode		INT				OUTPUT,
    @pErrMsg		NVARCHAR(200)	OUTPUT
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
					DialCode,
					Tel,
					DeviceType, 
					DeviceName,
					TokenUID,
					HashKey,
					'T' AS RecStatus,   --Terminate
					@sNow AS UpdDt, 
					IsPrivateMode,
					'1016' AS ExpireReasonCd,
					ExpireDateTime,
					AppType,
					'U' AS RecordState  --Update		
				FROM [dbo].[FinAppRefreshToken]
				WHERE DialCode = @pDialCode 
					AND Tel = @pTel
					AND AppsId = @pAppsId
					AND RecStatus = 'A'
					AND AppType = @pAppType
				FOR JSON PATH)
			-- terminate current login session
			EXEC [spa].[SetFinAppRefreshToken] @pBaseJson = '', 
			                                        @pJson = @sJson, 
			                                        @pIsReturnRID = 'N',
	    	                                        @pErrCode = @pErrCode OUTPUT, 
			                                        @pErrMsg = @pErrMsg OUTPUT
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
