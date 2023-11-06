SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetSupremeAgentConfigPermission]
/*
	Description:
	************
	This SP is used to insert or update dbo.SupremeAgentConfigPermission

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
        @sNow            datetime2 = [dbo].[fnUTC8Now](),
		@sThisTableName      varchar(50) = 'SupremeAgentConfigPermission',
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

	DECLARE @vDataSet_SetSupremeAgentConfigPermission TABLE(
		wRowNum             BIGINT IDENTITY(1, 1) PRIMARY KEY,
		DialCode			VARCHAR(5),
		Tel					VARCHAR(50),
		FunctionCode		VARCHAR(100),
		SeqNo				INT,
		RecStatus			CHAR(1),
		-- 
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



	INSERT INTO @vDataSet_SetSupremeAgentConfigPermission
	(
	    DialCode,
		Tel,
		FunctionCode,
		SeqNo,
		RecStatus,
	    RecordState
	)
	SELECT
	DialCode,
	Tel,
	FunctionCode,
	SeqNo,
	RecStatus,

	RecordState
	FROM OPENJSON(@pJson) WITH (
		DialCode			VARCHAR(5) '$.DialCode',
		Tel					VARCHAR(50) '$.Tel',
		FunctionCode		VARCHAR(100) '$.FunctionCode',
		SeqNo				INT	'$.SeqNo',
		RecStatus			CHAR(1) '$.RecStatus',
		RecordState	VARCHAR(1)	'$.RecordState'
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
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM @vDataSet_SetSupremeAgentConfigPermission))
			BEGIN
				IF (SELECT RecordState FROM @vDataSet_SetSupremeAgentConfigPermission WHERE wRowNum = @sLoopStart) = 'I' BEGIN
								
				
					INSERT INTO dbo.SupremeAgentConfigPermission
					(
						DialCode,
						Tel,
						FunctionCode,
						SeqNo,
						RecStatus,
						UpdDT
					)
					SELECT
						DialCode,
						Tel,
						FunctionCode,
						SeqNo,
						RecStatus,
						@sUpdDT AS UpdDT

					FROM
						@vDataSet_SetSupremeAgentConfigPermission
					WHERE 
						wRowNum = @sLoopStart

					
				END
				ELSE IF (SELECT RecordState FROM @vDataSet_SetSupremeAgentConfigPermission where wRowNum = @sLoopStart) = 'U' BEGIN						

					UPDATE 
						tc
					SET
						SeqNo = tmp.SeqNo,
						RecStatus = tmp.RecStatus,
						UpdDT = @sUpdDT

					FROM dbo.SupremeAgentConfigPermission tc
					INNER JOIN @vDataSet_SetSupremeAgentConfigPermission tmp 
						ON tmp.DialCode = tc.DialCode
						AND tmp.Tel = tc.Tel
						AND tmp.FunctionCode = tc.FunctionCode
					WHERE tmp.wRowNum = @sLoopStart 

				END
				ELSE IF (SELECT RecordState FROM @vDataSet_SetSupremeAgentConfigPermission where wRowNum = @sLoopStart) = 'D' BEGIN
											
					SET @pErrCode = 1;
					RAISERROR ('Deleted operation is not allowed', 16, 1);
				END

				Set @sLoopStart = @sLoopStart + 1

			END


		SET @pResultJson = (SELECT DialCode, Tel, FunctionCode FROM @vDataSet_SetSupremeAgentConfigPermission FOR JSON PATH)
		-- Return RowID affected
		IF (@sIsReturnResult = 'Y') BEGIN
			SELECT
        		DialCode, 
				Tel, 
				FunctionCode
			FROM @vDataSet_SetSupremeAgentConfigPermission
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
