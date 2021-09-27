SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetCreditControlAssess]
/*
	Description:
	************
	This SP is used to insert or update dbo.CreditControlAssess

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
	@sThisTableName			VARCHAR(50) = 'CreditControlAssess', -- For RowID
	@sRowID					BIGINT = 0,
    @sLoopStart				INT = 1,
	@sUpdDt					DATETIME2(7) = dbo.fnUTC8Now(),
	@sTestMode		INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test  -- added on 28/08/2019
	@sNonceToken VARCHAR(64); -- added on 28/08/2019

	DECLARE @BaseJsonDataTable TABLE(
		TestMode INT, 
		NonceToken VARCHAR(64)
	);
	
	DECLARE @vDataSet_SetCreditControlAssess TABLE(
		wRowNum             BIGINT IDENTITY(1, 1) PRIMARY KEY,
		RowID				BIGINT, 
		CompNo				INT,
		CageCodeIn			VARCHAR(14),
		CrtTimestamp		DATETIME2(7),
		AgentCodeIn			VARCHAR(14),
		Dept				VARCHAR(15),
		AssessDate			DATE,
		Assessors			NVARCHAR(20),
		AssessLocation		NVARCHAR(30),
		AssessRemark		NVARCHAR(2000),
		RecStatus			CHAR(1),
		UpdBy				BIGINT,
	    UpdDT				DATETIME2(7),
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



	INSERT INTO @vDataSet_SetCreditControlAssess
	(
	    RowID,
	    CompNo,
	    CageCodeIn,
	    CrtTimestamp,
	    AgentCodeIn,
	    Dept,
	    AssessDate,
	    Assessors,
	    AssessLocation,
	    AssessRemark,
	    RecStatus,
	    UpdBy,
	    UpdDT,
	    RecordState
	)
	SELECT
		RowID,
		CompNo,
		CageCodeIn,
		CrtTimestamp,
		AgentCodeIn,
		Dept,
		AssessDate,
		Assessors,
		AssessLocation,
		AssessRemark,
		RecStatus,
		UpdBy,
		UpdDT,
		RecordState
	FROM OPENJSON(@pJson) WITH (
		RowID BIGINT '$.RowID', 
		CompNo INT '$.CompNo', 
		CageCodeIn VARCHAR(14) '$.CageCodeIn', 
		CrtTimestamp DATETIME2(7) '$.CrtTimestamp',
		AgentCodeIn VARCHAR(14) '$.AgentCodeIn', 
		Dept	VARCHAR(15)		'$.Dept',
		AssessDate	DATE		'$.AssessDate',
		Assessors	NVARCHAR(20)	'$.Assessors',
		AssessLocation	NVARCHAR(30)	'$.AssessLocation',
		AssessRemark	NVARCHAR(2000)	'$.AssessRemark',
		RecStatus	CHAR(1)		'$.RecStatus',
		UpdBy	BIGINT	'$.UpdBy',
		UpdDt	DATETIME2(7)	'$.UpdDt',
		RecordState	VARCHAR(1)	'$.RecordState'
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
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM @vDataSet_SetCreditControlAssess))
			BEGIN
				IF (SELECT RecordState FROM @vDataSet_SetCreditControlAssess WHERE wRowNum = @sLoopStart) = 'I' BEGIN
								
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					
					INSERT INTO dbo.CreditControlAssess
					(
					    RowID,
					    CompNo,
					    CageCodeIn,
					    CrtTimestamp,
					    AgentCodeIn,
					    Dept,
					    AssessDate,
					    Assessors,
					    AssessLocation,
					    AssessRemark,
					    RecStatus,
					    UpdBy,
					    UpdDT
					)
					SELECT
						@sRowID,
						CompNo,
						CageCodeIn,
					    @sUpdDt AS CrtTimestamp,
					    AgentCodeIn,
					    Dept,
					    AssessDate,
					    Assessors,
					    AssessLocation,
					    AssessRemark,
					    RecStatus,
						UpdBy,
						@sUpdDt AS UpdDT

					FROM
						@vDataSet_SetCreditControlAssess 
					WHERE 
						wRowNum = @sLoopStart

					UPDATE @vDataSet_SetCreditControlAssess SET RowID = @sRowID WHERE wRowNum = @sLoopStart

				END
				ELSE IF (SELECT RecordState FROM @vDataSet_SetCreditControlAssess where wRowNum = @sLoopStart) = 'U' BEGIN						

					UPDATE 
						cca
					SET
					    Dept = tmp.Dept,
					    AssessDate = tmp.AssessDate,
					    Assessors = tmp.Assessors,
					    AssessLocation = tmp.AssessLocation,
					    AssessRemark = tmp.AssessRemark,
					    RecStatus = tmp.RecStatus,
						UpdBy = tmp.UpdBy,
						UpdDt = @sUpdDt

					FROM dbo.CreditControlAssess cca
					INNER JOIN @vDataSet_SetCreditControlAssess tmp 
						ON tmp.wRowNum = @sLoopStart 
						AND tmp.RowID = cca.RowID

				END
				ELSE IF (SELECT RecordState FROM @vDataSet_SetCreditControlAssess where wRowNum = @sLoopStart) = 'D' BEGIN
											
					UPDATE 
							cca
						SET
							RecStatus = 'T',
							UpdBy = tmp.UpdBy,
							UpdDt = @sUpdDt						
					FROM dbo.CreditControlAssess cca
						INNER JOIN @vDataSet_SetCreditControlAssess tmp 
						ON tmp.wRowNum = @sLoopStart 
						AND tmp.RowID = cca.RowID
				END

				Set @sLoopStart = @sLoopStart + 1

			END

		-- Return RowID affected
		IF (@pIsReturnRID = 'Y') BEGIN
			SELECT
        		RowID
			FROM @vDataSet_SetCreditControlAssess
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
