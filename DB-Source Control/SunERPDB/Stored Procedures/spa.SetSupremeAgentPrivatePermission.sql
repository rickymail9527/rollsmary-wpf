SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetSupremeAgentPrivatePermission]
/*
	Description:
	************
	This SP is used to insert or update dbo.SupremeAgentPrivatePermission

	Remarks: 
	********
	

	*/
	@pBaseJson        nvarchar(max),
    @pJson            nvarchar(max),
    @pResultJson      nvarchar(max) OUTPUT,
    @pErrCode         int = 0 OUTPUT,
    @pErrMsg          nvarchar(200) OUTPUT
AS
BEGIN
	SET NOCOUNT ON
    SET XACT_ABORT ON
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED

	
	 DECLARE
        @sBeginTranCount int = 0,
		@sThisTableName      varchar(50) = 'SupremeAgentPrivatePermission',
		@sUpdDT					DATETIME2(7) = dbo.fnUTC8Now(),
        @sIsReturnResult char(1),
		@sMainCompNo		INT = 95,
		@sLoopStart				INT = 1,
        @sTestMode	     int = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
        @sNonceToken     varchar(64)

   

    DECLARE @BaseJsonDataTable TABLE(
		TestMode INT, 
		NonceToken VARCHAR(64),
		IsReturnResult CHAR(1)
	);

	DECLARE @vDataSet_SetSupremeAgentPrivatePermission TABLE(
		wRowNum             BIGINT IDENTITY(1, 1) PRIMARY KEY,
		DialCode			VARCHAR(5),
		Tel					VARCHAR(50),
		FunctionCode		VARCHAR(100),
		CrtTimestamp		DATETIME2(7),
		RecStatus			CHAR(1),
		UpdBy				BIGINT,
		RecordState			VARCHAR(1)
	);


	INSERT INTO @BaseJsonDataTable
	(
	    TestMode,
	    NonceToken,
		IsReturnResult
	)
	SELECT
	TestMode,
	NonceToken,
	IsReturnResult
	FROM OPENJSON(@pBaseJson) 
	WITH (			 	  
		TestMode INT '$.TestMode', 
		NonceToken VARCHAR(64) '$.NonceToken',
		IsReturnResult  CHAR(1)  '$.IsReturnResult'
	);

	IF EXISTS(SELECT 1 FROM @BaseJsonDataTable b)
	BEGIN
		SELECT TOP 1 
			@sTestMode = ISNULL(b.TestMode, 0),
			@sNonceToken = ISNULL(b.NonceToken, ''),
			@sIsReturnResult = ISNULL(b.IsReturnResult, 'N')
		FROM @BaseJsonDataTable b
	END



	INSERT INTO @vDataSet_SetSupremeAgentPrivatePermission
	(
	    DialCode,
		Tel,
		FunctionCode,
		CrtTimestamp,
		RecStatus,
		UpdBy,
	    RecordState
	)
	SELECT
	DialCode,
	Tel,
	FunctionCode,
	CrtTimestamp,
	RecStatus,
	UpdBy,
	RecordState
	FROM OPENJSON(@pJson) WITH (
		DialCode			VARCHAR(5) '$.DialCode',
		Tel					VARCHAR(50) '$.Tel',
		FunctionCode		VARCHAR(100) '$.FunctionCode',
		CrtTimestamp		DATETIME2(7) '$.CrtTimestamp',
		RecStatus			CHAR(1) '$.RecStatus',
		UpdBy				BIGINT	'$.UpdBy',
		RecordState			VARCHAR(1)	'$.RecordState'
	)

	
	SET @sBeginTranCount = @@TRANCOUNT
    SELECT @pErrCode = 0 , @pErrMsg = ''


	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END

		-- loop here
		SET @sLoopStart = 1
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM @vDataSet_SetSupremeAgentPrivatePermission))
			BEGIN
				IF (SELECT RecordState FROM @vDataSet_SetSupremeAgentPrivatePermission WHERE wRowNum = @sLoopStart) = 'I' BEGIN
								
					
					INSERT INTO dbo.SupremeAgentPrivatePermission
					(
					    DialCode,
						Tel,
						FunctionCode,
						CrtTimestamp,
						RecStatus,
						UpdBy,
						UpdDT
					)
					SELECT
						DialCode,
						Tel,
						FunctionCode,
					    @sUpdDT AS CrtTimestamp,
						RecStatus,
						UpdBy,
						@sUpdDT AS UpdDT

					FROM
						@vDataSet_SetSupremeAgentPrivatePermission
					WHERE 
						wRowNum = @sLoopStart


				END
				ELSE IF (SELECT RecordState FROM @vDataSet_SetSupremeAgentPrivatePermission where wRowNum = @sLoopStart) = 'U' BEGIN						

					UPDATE 
						tc
					SET
						
						RecStatus= tmp.RecStatus,
						UpdBy = tmp.UpdBy,
						UpdDT = @sUpdDT

					FROM dbo.SupremeAgentPrivatePermission tc
					INNER JOIN @vDataSet_SetSupremeAgentPrivatePermission tmp 
						ON tmp.DialCode = tc.DialCode
						AND tmp.Tel = tc.Tel
						AND tmp.FunctionCode = tc.FunctionCode
					WHERE tmp.wRowNum = @sLoopStart 

				END
				ELSE IF (SELECT RecordState FROM @vDataSet_SetSupremeAgentPrivatePermission where wRowNum = @sLoopStart) = 'D' BEGIN
											
					SET @pErrCode = 1;
					RAISERROR ('Deleted operation is not allowed', 16, 1);
				END

				Set @sLoopStart = @sLoopStart + 1

			END


		SET @pResultJson = (SELECT DialCode, Tel, FunctionCode FROM @vDataSet_SetSupremeAgentPrivatePermission FOR JSON PATH)
		-- Return RowID affected
		IF (@sIsReturnResult = 'Y') BEGIN
			SELECT
        		DialCode, 
				Tel, 
				FunctionCode
			FROM @vDataSet_SetSupremeAgentPrivatePermission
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
  		EXEC spa.WriteErrorLog @sMainCompNo, @sMainCompNo, 'DB', 'ERROR', @sProcedureName, @sErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END
		ELSE
				THROW
    END CATCH





END
GO
