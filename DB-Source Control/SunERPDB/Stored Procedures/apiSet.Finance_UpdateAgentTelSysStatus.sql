SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiSet].[Finance_UpdateAgentTelSysStatus]
(
/*
	版面: 15.7 Update Agent Tel SysStatus [BO] 停用/啟用戶口電話號碼

	EXEC [apiSet].[Finance_UpdateAgentTelSysStatus] @pAgentCodeIn = '10000000015867', @pDialCode = '86', @pTel = '88660001234', @pSysStatus = 'T' @pUpdBy = 3300010001, @pErrCode OUTPUT = 0, @pErrMsg OUTPUT = ''
*/
	@pAgentCodeIn		VARCHAR(14),
	@pDialCode			VARCHAR(5),
	@pTel				VARCHAR(20),
	@pSysStatus			VARCHAR(1),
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
		IF ISNULL(@pAgentCodeIn,'') = '' OR ISNULL(@pDialCode,'') = '' OR ISNULL(@pTel,'') = '' BEGIN
			SET @pErrCode = 1000;
			SET @pErrMsg = 'ERR_REQUIRED_ATTR_MISSING';
			RAISERROR(@pErrMsg,16,1);
		END

		-- Agent checking AgentCodeIn exist
		IF (SELECT COUNT(ma.RowID) FROM Rollsmary.dbo.mAgent ma WHERE ma.wAgentCodeIn = @pAgentCodeIn) < 1
		BEGIN
			SET @pErrCode = 4004;
			SET @pErrMsg = 'ERR_AGENT_NOT_FOUND';
			RAISERROR(@pErrMsg,16,1);
		END	

		IF (SELECT COUNT(mu.RowID) FROM Rollsmary.dbo.mUsr mu WHERE mu.RowID = @pUpdBy) < 1
		BEGIN
			SET @pErrCode = 1001;
			SET @pErrMsg = 'ERR_INVALID_ACTION_CODE';
			RAISERROR(@pErrMsg,16,1);
		END	

		IF ISNULL(@pSysStatus, '') NOT IN ('A', 'T') BEGIN
			SET @pErrCode = 8022;
			SET @pErrMsg = 'ERR_PARAM_VALUE';
			RAISERROR(@pErrMsg,16,1);
		END

		IF @sBeginTranCount = 0
		BEGIN
			BEGIN TRAN;
		END;

		BEGIN
			IF @pSysStatus = 'T' BEGIN --Disable Agent Tel
				-- terminate appslogininfo
				UPDATE SUNERP.dbo.FinanceAppsLoginInfo SET 
					SysStatus = 'T',
					UpdBy = @pUpdBy,
					UpdDT = @sNow
				WHERE AgentCodeIn = @pAgentCodeIn
				AND DialCode = @pDialCode 
				AND Tel = @pTel
				AND SysStatus IN ('A', 'I')
				AND IsActive = 'Y'
				IF @@ROWCOUNT = 0 BEGIN
					SET @pErrCode = 8014
					SET @pErrMsg = 'ERR_AGENT_IS_TERMINATE'
					RAISERROR (@pErrMsg, 16, 1);
				END

				-- terminate current login
				UPDATE SUNERP.dbo.FinanceAppsRefreshToken SET 
					RecStatus  = 'T',
					UpdDT = @sNow
				WHERE AgentCodeIn = @pAgentCodeIn
				AND DialCode = @pDialCode 
				AND Tel = @pTel
				AND RecStatus = 'A'
				IF @@ROWCOUNT = 0 BEGIN
					SET @pErrCode = 1011
					SET @pErrMsg = 'ERR_INVALID_TEL'
					RAISERROR(@pErrMsg,16,1);
				END
			END
			ELSE BEGIN	--Re-enable Agent Tel
				-- activate appslogininfo
				UPDATE SUNERP.dbo.FinanceAppsLoginInfo SET 
					SysStatus = 'A',
					UpdBy = @pUpdBy,
					UpdDT = @sNow
				WHERE AgentCodeIn = @pAgentCodeIn
				AND DialCode = @pDialCode 
				AND Tel = @pTel
				AND SysStatus = 'T'
				AND IsActive = 'Y'
				IF @@ROWCOUNT = 0 BEGIN
					SET @pErrCode = 8020
					SET @pErrMsg = 'ERR_RECORDS_NOT_EXISTS'
					RAISERROR (@pErrMsg, 16, 1);
				END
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
            ELSE THROW;
	 END CATCH
END

GO
