SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetSunpplUsrRefreshToken]
/*
	Description:
	************
	This SP is used to insert or update dbo.SunpplUsrRefreshToken

	Remarks: 
	********
	*/
	@pBaseJson		NVARCHAR(MAX),
	@pJson			NVARCHAR(MAX),
	@pActionType	CHAR(1), -- I/U/D
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
AS
BEGIN

	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE 
	@sBeginTranCount		INT = 0,
	@sRecCount				INT = 0,
    -- @sLoopStart				INT = 1,
	@sUpdDt					DATETIME2(7) = dbo.fnUTC8Now(),
	@sTestMode				INT = 0	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test  -- added on 28/08/2019

	DECLARE @BaseJsonDataTable TABLE(
		TestMode INT, 
		NonceToken VARCHAR(64)
	);

	DECLARE @vDataSet_SetSunpplUsrRefreshToken TABLE(
		wRowNum             BIGINT IDENTITY(1, 1) PRIMARY KEY,
		UsrRID				BIGINT,
		Token				NVARCHAR(256),
		TokenType			VARCHAR(20),
		IsRuntime			CHAR(1)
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
			TestMode	INT			'$.TestMode', 
			NonceToken	VARCHAR(64) '$.NonceToken'			
		);

		IF EXISTS(SELECT 1 FROM @BaseJsonDataTable b)
		BEGIN
			SELECT TOP 1 
				@sTestMode = ISNULL(b.TestMode, 0)
			FROM @BaseJsonDataTable b
		END
	END


	INSERT INTO @vDataSet_SetSunpplUsrRefreshToken
	(
		UsrRID,
		Token,
		TokenType,
		IsRuntime
	)
	SELECT
		UsrRID,
		Token,
		TokenType,
		IsRuntime
	FROM OPENJSON(@pJson) WITH (
		UsrRID			BIGINT			'$.UsrRID',
		Token			NVARCHAR(256)	'$.Token',
		TokenType		VARCHAR(20)		'$.TokenType',
		IsRuntime		VARCHAR(1)		'$.IsRuntime'
	)

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking
		
        IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END

		IF @pActionType = 'I' BEGIN
			
			-- MAIN Logic here, example here is inserting dataset to eChipTran
			INSERT INTO dbo.SunpplUsrRefreshToken
				(
					--RowID,
					CrtTimestamp,
					UsrRID,
					Token,
					IsRunTime,
					UpdDT,
					TokenType
				)
				SELECT
					--RowID,
					@sUpdDt,
					UsrRID,
					Token,
					IsRunTime,
					@sUpdDt,
					ISNULL(TokenType, 'ACCESS')
				FROM
					@vDataSet_SetSunpplUsrRefreshToken
				
				
        END
        ELSE IF @pActionType = 'U' BEGIN
			SET @pErrCode = 1;
			RAISERROR ('Update operation is not allowed', 16, 1);
			
        END
        ELSE IF @pActionType = 'D' BEGIN

            SET @pErrCode = 2;
			RAISERROR ('Delete operation is not allowed', 16, 1);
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



END
GO
