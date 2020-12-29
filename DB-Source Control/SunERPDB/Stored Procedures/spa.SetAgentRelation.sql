SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetAgentRelation]
/*
	Description:
	************
	This SP is used to insert or update RollsMary.dbo.SetAgentRelation

	Remarks: 
	********
	list of wRelation for input: SELECT * FROM dbo.LookUpItem WHERE RecType = 'AGENT_RELATE'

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
	@sThisTableName			VARCHAR(50) = 'eAgentRelation', -- For RowID
	-- @sRowID					BIGINT = 0,
    @sLoopStart				INT = 1,
	@sUpdDt					DATETIME2(7) = dbo.fnUTC8Now(),
	@sTestMode		INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test  -- added on 28/08/2019
	@sNonceToken VARCHAR(64); -- added on 28/08/2019

	DECLARE @BaseJsonDataTable TABLE(
		TestMode INT, 
		NonceToken VARCHAR(64)
	);

	
	DECLARE @vDataSet_SetAgentRelation TABLE(
		wRowNum             BIGINT IDENTITY(1, 1) PRIMARY KEY,
		RowID				BIGINT, 
		wCurDateTime		DATETIME2(7),
		wCompNo				INT,
		wCageCodeIn			VARCHAR(14),
		wAgentCodeIn		VARCHAR(14),
		wRelateAgentCodeIn	VARCHAR(14),
		wRelation			VARCHAR(30),
		wUpdBy				BIGINT,
	    wUpdDt				DATETIME2(7),
		wStatus				CHAR(1),
		RecordState			VARCHAR(1) -- I/U/D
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



	INSERT INTO @vDataSet_SetAgentRelation
	(
	    RowID,
        wCurDateTime,
        wCompNo,
        wCageCodeIn,
        wAgentCodeIn,
        wRelateAgentCodeIn,
        wRelation,
        wUpdBy,
        wUpdDt,
        wStatus,
	    RecordState
	)
	SELECT
		RowID,
        wCurDateTime,
        wCompNo,
        wCageCodeIn,
        wAgentCodeIn,
        wRelateAgentCodeIn,
        wRelation,
        wUpdBy,
        wUpdDt,
        wStatus,
	    RecordState
	FROM OPENJSON(@pJson) WITH (
		RowID BIGINT '$.RowID', 
		wCurDateTime DATETIME2(7) '$.CurDateTime',
		wCompNo INT '$.CompNo', 
		wCageCodeIn VARCHAR(14) '$.CageCodeIn',
		wAgentCodeIn  VARCHAR(14) '$.AgentCodeIn',
		wRelateAgentCodeIn VARCHAR(14) '$.RelateAgentCodeIn',
        wRelation VARCHAR(30) '$.Relation',
        wUpdBy	BIGINT '$.UpdBy',
        wUpdDt	DATETIME2(7)	'$.UpdDt',
        wStatus	CHAR(1)	'$.Status',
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
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM @vDataSet_SetAgentRelation))
			BEGIN
				IF (SELECT RecordState FROM @vDataSet_SetAgentRelation WHERE wRowNum = @sLoopStart) = 'I' BEGIN
								
				
					
					INSERT INTO RollsMary.dbo.eAgentRelation
					(

						wCurDateTime,
						wCompNo,
						wCageCodeIn,
						wAgentCodeIn,
						wRelateAgentCodeIn,
						wRelation,
						wUpdBy,
						wUpdDt,
						wStatus
					)
					SELECT
						@sUpdDt AS wCurDateTime,
						wCompNo,
						wCageCodeIn,
						wAgentCodeIn,
						wRelateAgentCodeIn,
						wRelation,
						wUpdBy,
						@sUpdDt AS wUpdDt,
						wStatus

					FROM
						@vDataSet_SetAgentRelation
					WHERE 
						wRowNum = @sLoopStart

					

				END
				ELSE IF (SELECT RecordState FROM @vDataSet_SetAgentRelation where wRowNum = @sLoopStart) = 'U' BEGIN						

					UPDATE 
						ear
					SET

					wCompNo = tmp.wCompNo,
					wCageCodeIn = tmp.wCageCodeIn,
					wAgentCodeIn = tmp.wAgentCodeIn, 
					wRelateAgentCodeIn = tmp.wRelateAgentCodeIn,
					wRelation = tmp.wRelation,
					wUpdBy = tmp.wUpdBy,
					wUpdDt = @sUpdDt

					FROM RollsMary.dbo.eAgentRelation ear
					INNER JOIN @vDataSet_SetAgentRelation tmp 
						ON tmp.wRowNum = @sLoopStart 
						AND tmp.RowID = ear.RowID

				END
				ELSE IF (SELECT RecordState FROM @vDataSet_SetAgentRelation where wRowNum = @sLoopStart) = 'D' BEGIN
											
					UPDATE 
							ear
						SET
							wStatus = 'T',
							wUpdBy = tmp.wUpdBy, 
							wUpdDt = @sUpdDt						
						FROM
	            			RollsMary.dbo.eAgentRelation ear
						INNER JOIN @vDataSet_SetAgentRelation tmp 
							ON tmp.wRowNum = @sLoopStart 
							AND ear.RowID = tmp.RowID
				END

				Set @sLoopStart = @sLoopStart + 1

			END

		-- Return RowID affected
		IF (@pIsReturnRID = 'Y') BEGIN
			SELECT TOP (1)
        		RowID
			FROM RollsMary.dbo.eAgentRelation WHERE wCurDateTime = @sUpdDt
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
