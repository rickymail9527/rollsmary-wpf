SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiSet].[FinApp_AutoExpireToken](
	@pBaseJson		NVARCHAR(MAX),
	@pJson			NVARCHAR(MAX),
	@pAppType		VARCHAR(20) = 'MACAU', --2021 Add AppType
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
)
AS
BEGIN

	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	--/*
	DECLARE 
		@sBeginTranCount		INT = 0,
		@sTestMode				INT = 0	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test  -- added on 28/08/2019
	DECLARE 
		@sJson NVARCHAR(max), 
		@sBaseJson NVARCHAR(max)

	DECLARE @BaseJsonDataTable TABLE(
		TestMode INT, 
		NonceToken VARCHAR(64)
	);

	DECLARE @vDataSet_SetFinAppAutoExpireToken TABLE(
		AppsId				VARCHAR(80),
		DialCode			VARCHAR(5),
		Tel					VARCHAR(20),
		TokenUID			NVARCHAR(256)
	);

	-- insert baseJson and Json into temp tables 
	IF @pBaseJson <> '' BEGIN
		INSERT INTO @BaseJsonDataTable
		(
		    TestMode,
		    NonceToken
		)
		SELECT
			TestMode,
			NonceToken
		FROM OPENJSON(@pBaseJson) 
		WITH (			 	  
			TestMode   INT         '$.TestMode', 
			NonceToken VARCHAR(64) '$.NonceToken'			
		);

		IF EXISTS(SELECT 1 FROM @BaseJsonDataTable b)
		BEGIN
			SELECT TOP 1 
				@sTestMode = ISNULL(b.TestMode, 0)
			FROM @BaseJsonDataTable b
		END
	END

	INSERT INTO @vDataSet_SetFinAppAutoExpireToken
	(
		AppsId, 
	    DialCode,
	    Tel,
	    TokenUID
	)
	SELECT
		AppsId,
	    DialCode,
	    Tel,
	    TokenUID
	FROM OPENJSON(@pJson) WITH (
		AppsId			VARCHAR(80)   '$.AppsId',
		DialCode		VARCHAR(5)    '$.DialCode',
		Tel				VARCHAR(20)   '$.Tel',
		TokenUID		NVARCHAR(256) '$.TokenUID'
	)

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

	BEGIN TRY

	    -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END

		IF EXISTS (SELECT 1 FROM @vDataSet_SetFinAppAutoExpireToken s 
		                    INNER JOIN dbo.FinAppRefreshToken spurt 
							ON s.TokenUID = spurt.TokenUID AND s.DialCode = spurt.DialCode AND s.Tel = spurt.Tel AND spurt.RecStatus = 'A'
							AND spurt.AppType = @pAppType --2021 Add AppType
							)
		BEGIN
			SET @sBaseJson = (
				SELECT *
				FROM @BaseJsonDataTable
				FOR JSON PATH
			)

			SET @sJson = (
				SELECT  
					   RowID          = spurt.RowID,
					   CrtTimestamp   = dbo.fnUTC8Now(),
					   AppsId         = s.AppsId,
					   DialCode       = s.DialCode,
					   Tel            = s.Tel,
					   TokenUID       = spurt.TokenUID,
					   UpdDt          = dbo.fnUTC8Now(),
					   RecStatus      = 'T',
					   spurt.AppType,
					   RecordState    = 'U',
					   HashKey        = spurt.HashKey,
					   DeviceType     = spurt.DeviceType,
					   DeviceName     = spurt.DeviceName,
                       IsPrivateMode  = spurt.IsPrivateMode,
                       ExpireDateTime = spurt.ExpireDateTime,
                       ExpireReasonCd = '1014'
				FROM @vDataSet_SetFinAppAutoExpireToken s
				INNER JOIN dbo.FinAppRefreshToken spurt 
					ON  s.TokenUID = spurt.TokenUID
					AND s.DialCode = spurt.DialCode
					AND s.Tel = spurt.Tel
					AND spurt.RecStatus = 'A'
					AND spurt.AppType = @pAppType --2021 Add AppType
				FOR JSON PATH
			)

			--Update dbo.FinAppRefreshToken
			EXEC spa.SetFinAppRefreshToken @pBaseJson = @sBaseJson,      -- nvarchar(max)
										   @pJson = @sJson,              -- nvarchar(max)
										   @pIsReturnRID = 'N',          -- char(1)
										   @pErrCode = @pErrCode OUTPUT, -- int
										   @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
		END
		ELSE BEGIN
			SET @pErrCode = 1007
			SET @pErrMsg = 'ERR_JWT_INVALID_TOKEN'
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


	--*/
END






GO
