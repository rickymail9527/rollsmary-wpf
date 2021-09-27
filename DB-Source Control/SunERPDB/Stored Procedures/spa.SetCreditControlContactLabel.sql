SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetCreditControlContactLabel]
	@pBaseJson		NVARCHAR(MAX),
	@pJson			NVARCHAR(MAX),
    @pMainCompNo	INT,
	@pIsReturnRID	CHAR(1) = 'Y',
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE
        @sThisTableName			VARCHAR(50) = 'CreditControlContactLabel', -- For RowID
    	@sBeginTranCount		INT = 0,
        @sRecCount				INT = 0,
        @sRuningIndex			INT = 1,
		@sUpdDt					DATETIME2(7) = dbo.fnUTC8Now(),
		@sLoopStart				INT = 1,
		@sTestMode		INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test  -- added on 28/08/2019
		@sNonceToken VARCHAR(64); -- added on 28/08/2019

	DECLARE @BaseJsonDataTable TABLE(
		TestMode INT, 
		NonceToken VARCHAR(64)
	);

	DECLARE @vDataSet_SetCreditControlContactLabel TABLE
	(
		wRowNum BIGINT IDENTITY(1, 1) PRIMARY KEY ,
		ContactRID		BIGINT,
		LabelCode		VARCHAR(20) ,
		LabelTotalCount INT ,
		ContinuousCount INT,
		RecordState		VARCHAR(1)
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
		TestMode INT '$.TestMode', 
		NonceToken VARCHAR(64) '$.NonceToken'			
	);

	IF EXISTS(SELECT 1 FROM @BaseJsonDataTable b)
	BEGIN
		SELECT TOP 1 
			@sTestMode = ISNULL(b.TestMode, 0),
			@sNonceToken = ISNULL(b.NonceToken, '')
		FROM @BaseJsonDataTable b
	END


	INSERT INTO @vDataSet_SetCreditControlContactLabel 
	( 
		  ContactRID,
		  LabelCode,
		  LabelTotalCount,
		  ContinuousCount,
		  RecordState
	)
	SELECT
		ContactRID,
		LabelCode,
		LabelTotalCount,
		ContinuousCount,
		RecordState
	FROM OPENJSON(@pJson) WITH (
		ContactRID BIGINT '$.ContactRID', 
		LabelCode VARCHAR(20) '$.LabelCode', 
		LabelTotalCount INT '$.LabelTotalCount', 
		ContinuousCount INT '$.ContinuousCount',
		RecordState	VARCHAR(1)	'$.RecordState'
	)


	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END
        
        SET @sLoopStart = 1
		WHILE (@sLoopStart <= (SELECT COUNT(*) FROM @vDataSet_SetCreditControlContactLabel))
		BEGIN

			IF (SELECT RecordState FROM @vDataSet_SetCreditControlContactLabel WHERE wRowNum = @sLoopStart) = 'I' BEGIN


			INSERT INTO dbo.CreditControlContactLabel 
			( ContactRID ,
			  LabelCode ,
			  LabelTotalCount ,
			  ContinuousCount )
			SELECT 
            ContactRID ,
            LabelCode ,
            LabelTotalCount ,
            ContinuousCount FROM @vDataSet_SetCreditControlContactLabel
			WHERE wRowNum = @sLoopStart

			
		END
        ELSE IF (SELECT RecordState FROM @vDataSet_SetCreditControlContactLabel where wRowNum = @sLoopStart) = 'U' BEGIN		

			UPDATE cccl
            SET cccl.LabelCode = vdscccl.LabelCode,
				cccl.LabelTotalCount = vdscccl.LabelTotalCount,
				cccl.ContinuousCount = vdscccl.ContinuousCount
				FROM dbo.CreditControlContactLabel cccl
				INNER JOIN @vDataSet_SetCreditControlContactLabel vdscccl ON vdscccl.ContactRID = cccl.ContactRID
			WHERE wRowNum = @sLoopStart
        END
        ELSE IF (SELECT RecordState FROM @vDataSet_SetCreditControlContactLabel where wRowNum = @sLoopStart) = 'D' BEGIN
        
        	 --Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
            SET @pErrCode = 1;
			RAISERROR ('Deleted operation is not allowed', 16, 1);

        END
		Set @sLoopStart = @sLoopStart + 1
		END

		-- Return RowID affected
		IF (@pIsReturnRID = 'Y') BEGIN
			SELECT ContactRID
			FROM @vDataSet_SetCreditControlContactLabel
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
