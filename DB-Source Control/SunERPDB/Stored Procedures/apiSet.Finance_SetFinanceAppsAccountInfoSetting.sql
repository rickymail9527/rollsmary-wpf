SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiSet].[Finance_SetFinanceAppsAccountInfoSetting]
(
/*
	Finance App [BO]
	15.13 Set Account Info Setting [BO] 設置戶口查數易賬戶記錄

	EXEC [apiSet].[Finance_SetFinanceAppsAccountInfoSetting] '1000010856', N'["RESET_TRAN_PW", "APPS_LOGIN", "APPS_TRANSFER", "RESET_LOGIN_PW"]', 1000000124, 0, '' 
*/

	@pAgentCodeIn VARCHAR(14),
	@pActionTypes NVARCHAR(100),
	@pUpdBy       BIGINT,

    @pErrCode     INT = 0 OUTPUT ,
    @pErrMsg      NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	SET XACT_ABORT ON;
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;;
	
	DECLARE  @sBeginTranCount	INT = 0,
			 @sNow				DATETIME2(7) = dbo.fnUTC8Now(),
			 @sMainCompNo       INT = 0,
			 @sTestMode			INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
			 @sLastUpdDT		DATETIME2(7) = dbo.fnUTC8Now(),  -- For Checking Update is valid
			 @sUpdBy			BIGINT = 100000001; --Apps交易 经手人
		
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
			RAISERROR(@pErrMsg, 16, 1);
		END	

		SET @sUpdBy = @pUpdBy

		IF NOT EXISTS (SELECT 1 FROM Rollsmary.dbo.mAgent ma WHERE ma.wAgentCodeIn = @pAgentCodeIn AND ma.wAgentLevel >= 3) BEGIN
			SET @pErrCode = 4004;
			SET @pErrMsg = 'ERR_AGENT_NOT_FOUND';
			RAISERROR(@pErrMsg, 16, 1);
		END

		UPDATE [SUNERP].[dbo].[FinanceAppsAccountInfoSetting] SET
			ActionTypes = @pActionTypes,
			UpdBy = @sUpdBy,
			UpdDT = @sNow
		WHERE AgentCodeIn = @pAgentCodeIn
		IF @@rowcount = 0 BEGIN
			INSERT INTO [SUNERP].[dbo].[FinanceAppsAccountInfoSetting] (AgentCodeIn,   ActionTypes,   UpdBy,   UpdDT)
			VALUES                                                     (@pAgentCodeIn, @pActionTypes, @sUpdBy, @sNow)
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
                @sErrMessageLog NVARCHAR(4000);
        
            SET  @sErrorNum = ERROR_NUMBER();
            SET	 @sCatchErrorMessage = ERROR_MESSAGE();
			SET	 @xstate = XACT_STATE();
            SET  @sProcedureName = OBJECT_NAME(@@PROCID);
		
            IF ISNULL(@pErrCode, 0) = 0
                BEGIN
                    SET @pErrCode = 999;
                END;
            SET @pErrMsg = CONCAT('(', @sErrorNum, ') ', @sCatchErrorMessage);
		
            IF @sBeginTranCount = 0
                BEGIN
                    IF @xstate <> 0
                        ROLLBACK;
		
                    -- Write Log
                    EXEC spa.WriteErrorLog @sMainCompNo, @sMainCompNo, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
                END;
            ELSE
                THROW;;
	 END CATCH
END
GO
