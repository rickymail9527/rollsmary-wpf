SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetCreditControlSolutionRefIOU]
/*
	Description:
	************
	This SP is used to insert or update dbo.CreditControlSolutionRefIOU

	Remarks: 
	********
	

	*/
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
	@sBeginTranCount		INT = 0,
	@sThisTableName			VARCHAR(50) = 'CreditControlSolutionRefIOU', -- For RowID
	@sRowID					BIGINT = 0,
    @sLoopStart				INT = 1,
	@sUpdDt					DATETIME2(7) = dbo.fnUTC8Now(),
	@sTestMode		INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test  -- added on 28/08/2019
	@sNonceToken VARCHAR(64); -- added on 28/08/2019

	DECLARE @BaseJsonDataTable TABLE(
		TestMode INT, 
		NonceToken VARCHAR(64)
	);
	
	DECLARE @vDataSet_SetCreditControlSolutionRefIOU TABLE(
		wRowNum             BIGINT IDENTITY(1, 1) PRIMARY KEY,
		RowID				BIGINT, 
		SolutionRID			BIGINT,
		IOURefNo			VARCHAR(15),
		RecordState			VARCHAR(1)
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



	INSERT INTO @vDataSet_SetCreditControlSolutionRefIOU
	(
		RowID,
		SolutionRID,
		IOURefNo,
		RecordState
	)
	SELECT
		RowID, 
		SolutionRID,
		IOURefNo,
		RecordState
	FROM OPENJSON(@pJson) WITH (
		RowID				BIGINT			'$.RowID',
		SolutionRID			BIGINT			'$.SolutionRID',
		IOURefNo			VARCHAR(15)		'$.IOURefNo',
		RecordState			VARCHAR(1)		'$.RecordState'
	)


	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';
	

	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END

		-- loop here
		SET @sLoopStart = 1
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM @vDataSet_SetCreditControlSolutionRefIOU))
			BEGIN
				IF (SELECT RecordState FROM @vDataSet_SetCreditControlSolutionRefIOU WHERE wRowNum = @sLoopStart) = 'I' BEGIN
								
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					
					INSERT INTO dbo.CreditControlSolutionRefIOU
					(
					    RowID, 
						SolutionRID,
						IOURefNo
					)
					SELECT
						@sRowID,
						SolutionRID,
						IOURefNo

					FROM
						@vDataSet_SetCreditControlSolutionRefIOU
					WHERE 
						wRowNum = @sLoopStart

					UPDATE @vDataSet_SetCreditControlSolutionRefIOU SET RowID = @sRowID WHERE wRowNum = @sLoopStart

				END
				ELSE IF (SELECT RecordState FROM @vDataSet_SetCreditControlSolutionRefIOU where wRowNum = @sLoopStart) = 'U' BEGIN						

					UPDATE 
						ccsri
					SET
					    IOURefNo = tmp.IOURefNo

					FROM dbo.CreditControlSolutionRefIOU ccsri
					INNER JOIN @vDataSet_SetCreditControlSolutionRefIOU tmp 
						ON tmp.wRowNum = @sLoopStart 
						AND tmp.RowID = ccsri.RowID

				END
				ELSE IF (SELECT RecordState FROM @vDataSet_SetCreditControlSolutionRefIOU where wRowNum = @sLoopStart) = 'D' BEGIN
							
					DELETE ccsri
					FROM dbo.CreditControlSolutionRefIOU ccsri
						INNER JOIN @vDataSet_SetCreditControlSolutionRefIOU tmp 
						ON tmp.wRowNum = @sLoopStart 
						AND tmp.RowID = ccsri.RowID
		
				END

				Set @sLoopStart = @sLoopStart + 1

			END

		-- Return RowID affected
		IF (@pIsReturnRID = 'Y') BEGIN
			SELECT
        		RowID
			FROM @vDataSet_SetCreditControlSolutionRefIOU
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
