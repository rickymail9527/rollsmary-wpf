SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetFinAppTermsLog]
	@pBaseJson		NVARCHAR(MAX),
    @pJson			NVARCHAR(MAX),
	@pActionType	CHAR(1), -- I/U/D
	@pMainCompNo	INT,
	@pIsReturnRID	CHAR(1) = 'N',
    @pErrCode		INT = 0 OUTPUT ,
    @pErrMsg		NVARCHAR(200) OUTPUT
AS
BEGIN
	SET NOCOUNT ON;
	/*
		DECLARE @pErrCode INT,
				@pErrMsg NVARCHAR(200);
		EXEC spa.SetFinAppTermsLog @pBaseJson = N'{"TestMode":0,"NonceToken":""}',
								@pActionType = "I",
								@pJson = N'[{"TermsVer": 1,"LangCode": "zh-TW","MacAddress": "B770055E-5F09-4C15-97EA-F75699CDC2D1","IPAddress": "127.0.0.1","MachineName": "Testing iPad 1","NickName": "Nick","DialCode": "852","Tel": "88881014"}]',
								@pMainCompNo = 10,
								@pIsReturnRID = 'Y',
								@pErrCode = @pErrCode OUTPUT,
								@pErrMsg = @pErrMsg OUTPUT

		DECLARE @sResult TABLE(
			RowID BIGINT
		)
	*/

	DECLARE 
		@sBeginTranCount		INT = 0,
		@sUpdDt					DATETIME2(7) = dbo.fnUTC8Now(),
		@sTestMode				INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test  -- added on 28/08/2019
		@sNonceToken			VARCHAR(64); -- added on 28/08/2019

	DECLARE @BaseJsonDataTable TABLE(
		TestMode INT, 
		NonceToken VARCHAR(64)
	);
	
	DECLARE @vDataSet_SetFinAppTermsLog TABLE
	(
		wRowNum         BIGINT IDENTITY(1, 1) PRIMARY KEY,
		TermsVer		INT, 
		LangCode		VARCHAR(10),
		MacAddress		VARCHAR(100), 
		IPAddress		VARCHAR(100), 
		MachineName		NVARCHAR(100), 
		NickName		NVARCHAR(100), 
		DialCode		VARCHAR(5), 
		Tel				VARCHAR(20),
		AppID			VARCHAR(100),
		TermType		VARCHAR(30)
	); 
	

	-- insert baseJson and Json into temp tables 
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
		NonceToken	VARCHAR(64)	'$.NonceToken'			
	);

	IF EXISTS(SELECT 1 FROM @BaseJsonDataTable b)
	BEGIN
		SELECT TOP 1 
			@sTestMode = ISNULL(b.TestMode, 0),
			@sNonceToken = ISNULL(b.NonceToken, '')
		FROM @BaseJsonDataTable b
	END

	INSERT INTO @vDataSet_SetFinAppTermsLog
	(
	    TermsVer,
		LangCode,
	    MacAddress,
	    IPAddress,
	    MachineName,
	    NickName,
	    DialCode,
	    Tel,
		AppID,
		TermType
	)
	SELECT 
		TermsVer,
		LangCode,
        MacAddress,
        IPAddress,
        MachineName,
        NickName,
        DialCode,
        Tel,
		AppID,
		TermType
	FROM OPENJSON(@pJson) 		
	WITH (
		TermsVer		INT				'$.TermsVer', 
		LangCode		VARCHAR(10)		'$.LangCode', 
		MacAddress		VARCHAR(100)	'$.MacAddress', 
		IPAddress		VARCHAR(100)	'$.IPAddress', 
		MachineName		NVARCHAR(100)	'$.MachineName', 
		NickName		NVARCHAR(100)	'$.NickName', 
		DialCode		VARCHAR(5)		'$.DialCode', 
		Tel				VARCHAR(20)		'$.Tel',
		AppID			VARCHAR(100)	'$.AppID',
		TermType		VARCHAR(30)		'$.TermType'
	);
	

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END

		-- loop here
		IF @pActionType = 'I'
		BEGIN			
			INSERT INTO dbo.FinAppTermsLog
			(
				CrtTimestamp,
				TermsVer,
				LangCode,
				MacAddress,
				IPAddress,
				MachineName,
				NickName,
				DialCode,
				Tel,
				AppID,
				TermType
			)
			SELECT
				@sUpdDt AS CrtTimestamp,
                TermsVer,
				LangCode,
                MacAddress,
                IPAddress,
                MachineName,
                NickName,
                DialCode,
                Tel,
				AppID,
				ISNULL(TermType, 'APP_LOGIN_MAC')
			FROM
				@vDataSet_SetFinAppTermsLog

		END
		ELSE IF @pActionType = 'U' BEGIN						
			SET @pErrCode = 1;
			RAISERROR ('Update operation is not allowed', 16, 1);
		END
		ELSE IF @pActionType = 'D' BEGIN
			SET @pErrCode = 1;
			RAISERROR ('Deleted operation is not allowed', 16, 1);
		END

		-- Return RowID affected
		IF (@pIsReturnRID = 'Y') BEGIN
			SELECT
        		RowID
			FROM dbo.FinAppTermsLog
			WHERE CrtTimestamp = @sUpdDt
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
  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @sErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END
		ELSE
				THROW
    END CATCH
END









GO
