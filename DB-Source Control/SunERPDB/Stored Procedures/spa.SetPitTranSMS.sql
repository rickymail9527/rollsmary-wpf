SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetPitTranSMS]
	@pXML			XML,
    @pMainCompNo	INT,
	@pTestMode INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pNonceToken	VARCHAR(64), 
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE
        @sThisTableName			VARCHAR(50) = 'PitTranSMS', -- For RowID
    	@sBeginTranCount		INT = 0,
		@sRowID					BIGINT = 0,
        @sLoopStart				INT = 1,
		@sUpdDt					DATETIME2 = dbo.fnUTC8Now()

	DECLARE @vDataSet_SetPitTranSMS TABLE(
		wRowNum             BIGINT IDENTITY(1, 1) PRIMARY KEY,
        RowID				BIGINT, 
		PitTranRID			BIGINT, 		
		InputType			VARCHAR(10), 
		CheckInSMS			CHAR(1), 
		CheckOutSMS			CHAR(1), 
		EditSMS				CHAR(1), 
		AddCapitalSMS		CHAR(1), 
		PotentialSMS		CHAR(1), 
		FollowSMS			CHAR(1), 
		RecStatus			CHAR(1), 
		UUID				VARCHAR(30), 
		MacAddress			VARCHAR(100),
		UpdBy				BIGINT, 
		UpdDT				DATETIME2(7),
		RecordState			VARCHAR(1)
    );

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';


	INSERT INTO @vDataSet_SetPitTranSMS
	(
	    RowID,
	    PitTranRID,
	    InputType,
	    CheckInSMS,
	    CheckOutSMS,
	    EditSMS,
	    AddCapitalSMS,
	    PotentialSMS,
	    FollowSMS,
	    RecStatus,
	    UUID,
		MacAddress,
	    UpdBy,
	    UpdDT,
	    RecordState
	)
	SELECT
		RowID			= T.tmp.value('@RowID',				'BIGINT'), 
		PitTranRID		= T.tmp.value('@PitTranRID',		'BIGINT'), 
		InputType		= T.tmp.value('@InputType',			'VARCHAR(10)'), 
		CheckInSMS		= T.tmp.value('@CheckInSMS',		'CHAR(1)'), 
		CheckOutSMS		= T.tmp.value('@CheckOutSMS',		'CHAR(1)'), 
		EditSMS			= T.tmp.value('@EditSMS',			'CHAR(1)'), 
		AddCapitalSMS	= T.tmp.value('@AddCapitalSMS',		'CHAR(1)'), 
		PotentialSMS	= T.tmp.value('@PotentialSMS',		'CHAR(1)'), 
		FollowSMS		= T.tmp.value('@FollowSMS',			'CHAR(1)'), 
		RecStatus		= T.tmp.value('@RecStatus',			'CHAR(1)'), 
		UUID			= T.tmp.value('@UUID',				'VARCHAR(30)'),
		MacAddress		= T.tmp.value('@MacAddress',		'VARCHAR(100)'),
		UpdBy			= T.tmp.value('@UpdBy',				'BIGINT'), 
		UpdDT			= T.tmp.value('@UpdDT',				'DATETIME2(7)'),
		RecordState		= T.tmp.value('@RecordState',		'VARCHAR(1)')
    FROM @pXML.nodes('/DataSet/Record') T (tmp)
	WHERE T.tmp.value('@RowID', 'BIGINT') IS NOT NULL
    
	
	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END
				        
			SET @sLoopStart = 1
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM @vDataSet_SetPitTranSMS))
			BEGIN

				IF (SELECT RecordState FROM @vDataSet_SetPitTranSMS WHERE wRowNum = @sLoopStart) = 'I' BEGIN
								
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT

					INSERT INTO dbo.PitTranSMS
					(
					    RowID,
					    PitTranRID,
					    CrtTimestamp,
					    InputType,
					    CheckInSMS,
					    CheckOutSMS,
					    EditSMS,
					    AddCapitalSMS,
					    PotentialSMS,
					    FollowSMS,
					    RecStatus,
					    UUID,
						MacAddress,
					    UpdBy,
					    UpdDT
					)					
					SELECT
                        @sRowID,
                        PitTranRID,
						dbo.fnUTC8Now(),
                        InputType,
                        CheckInSMS,
                        CheckOutSMS,
                        EditSMS,
                        AddCapitalSMS,
                        PotentialSMS,
                        FollowSMS,
                        RecStatus,
                        UUID,
						MacAddress,
                        UpdBy,
                        UpdDT
					FROM
						@vDataSet_SetPitTranSMS 
					WHERE 
						wRowNum = @sLoopStart

						UPDATE @vDataSet_SetPitTranSMS SET RowID = @sRowID WHERE wRowNum = @sLoopStart

				END
				ELSE IF (SELECT RecordState FROM @vDataSet_SetPitTranSMS where wRowNum = @sLoopStart) = 'U' BEGIN						

					UPDATE 
						pts
					SET
						RecStatus = tmp.RecStatus
					FROM dbo.PitTranSMS pts
					INNER JOIN @vDataSet_SetPitTranSMS tmp 
						ON tmp.wRowNum = @sLoopStart 
						AND tmp.RowID = pts.RowID

				END
				ELSE IF (SELECT RecordState FROM @vDataSet_SetPitTranSMS where wRowNum = @sLoopStart) = 'D' BEGIN
											
					SET @pErrCode = 1;
					RAISERROR ('Deleted operation is not allowed', 16, 1);
				END

				Set @sLoopStart = @sLoopStart + 1
	
			END
	
		---- Return RowID affected
		--SELECT RowID = RowID
  --      FROM @vDataSet_SetPitTranSMS

	    IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
            IF @pTestMode = 1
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
		SET @sErrorMessage = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
        IF (@pErrMsg = '')
		SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
		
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
