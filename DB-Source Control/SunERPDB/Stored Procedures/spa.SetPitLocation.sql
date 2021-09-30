SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetPitLocation]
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
        @sThisTableName			VARCHAR(50) = 'PitLocation', -- For RowID
    	@sBeginTranCount		INT = 0,
		@sRowID					BIGINT = 0,
        @sLoopStart				INT = 1,
		@sUpdDt					DATETIME2 = dbo.fnUTC8Now()

	DECLARE @vDataSet_SetPitLocation TABLE(
		wRowNum             BIGINT IDENTITY(1, 1) PRIMARY KEY,
        RowID				BIGINT, 
		CompNo				INT, 
		CageCodeIn			VARCHAR(14), 
		LocationName		NVARCHAR(200), 
		RecStatus			CHAR(1),
		UpdBy				BIGINT, 
		UpdDT				DATETIME2(7),
		RecordState			VARCHAR(1)
    );

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';


	INSERT INTO @vDataSet_SetPitLocation
	(
	    RowID,
	    CompNo,
	    CageCodeIn,
	    LocationName,
	    RecStatus,
	    UpdBy,
	    UpdDT,
	    RecordState
	)	
	SELECT
		RowID			= T.tmp.value('@RowID',			'BIGINT'), 
		CompNo			= T.tmp.value('@CompNo',		'INT'), 
		CageCodeIn		= T.tmp.value('@CageCodeIn',	'VARCHAR(14)'), 
		LocationName	= T.tmp.value('@LocationName',	'NVARCHAR(200)'), 
		RecStatus		= T.tmp.value('@RecStatus',		'CHAR(1)'),
		UpdBy			= T.tmp.value('@UpdBy',			'BIGINT'), 
		UpdDT			= T.tmp.value('@UpdDT',			'DATETIME2(7)'),
		RecordState		= T.tmp.value('@RecordState',	'VARCHAR(1)')
    FROM @pXML.nodes('/DataSet/Record') T (tmp)
	WHERE T.tmp.value('@RowID', 'BIGINT') IS NOT NULL
    
	
	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END
				        
			SET @sLoopStart = 1
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM @vDataSet_SetPitLocation))
			BEGIN

				IF (SELECT RecordState FROM @vDataSet_SetPitLocation WHERE wRowNum = @sLoopStart) = 'I' BEGIN
								
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT

					INSERT INTO dbo.PitLocation
					(
					    RowID,
					    CompNo,
					    CageCodeIn,
					    LocationName,
					    RecStatus,
					    CrtTimestamp,
					    UpdBy,
					    UpdDT
					)
					SELECT
                        @sRowID,
                        CompNo,
                        CageCodeIn,
                        LocationName,
                        RecStatus,
						dbo.fnUTC8Now(),
                        UpdBy,
                        UpdDT
					FROM
						@vDataSet_SetPitLocation 
					WHERE 
						wRowNum = @sLoopStart

				END
				ELSE IF (SELECT RecordState FROM @vDataSet_SetPitLocation where wRowNum = @sLoopStart) = 'U' BEGIN						

					UPDATE 
						pl
					SET
						RecStatus = tmp.RecStatus,
						LocationName = tmp.LocationName,
						UpdBy = tmp.UpdBy, 
						UpdDt = @sUpdDt
					FROM dbo.PitLocation pl
					INNER JOIN @vDataSet_SetPitLocation tmp 
						ON tmp.wRowNum = @sLoopStart 
						AND tmp.RowID = pl.RowID

				END
				ELSE IF (SELECT RecordState FROM @vDataSet_SetPitLocation where wRowNum = @sLoopStart) = 'D' BEGIN
											
					UPDATE 
						pl
					SET
						RecStatus = 'T',
						UpdBy = tmp.UpdBy, 
						UpdDt = @sUpdDt						
					FROM dbo.PitLocation pl
					INNER JOIN @vDataSet_SetPitLocation tmp 
						ON tmp.wRowNum = @sLoopStart 
						AND tmp.RowID = pl.RowID

				END

				Set @sLoopStart = @sLoopStart + 1
	
			END
	
		---- Return RowID affected
		--SELECT RowID = RowID
  --      FROM @vDataSet_SetPitLocation

	    IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
            IF @pTestMode = 1
                ROLLBACK;
            ELSE
                COMMIT;
        END
		
    END TRY
    BEGIN CATCH
		DECLARE
            @sErrorNum          INT,
            @sCatchErrorMessage NVARCHAR(4000),
            @xstate             INT,
            @sProcedureName     VARCHAR(100),
            @sRtnCodeLog        INT,
            @sErrMessageLog     NVARCHAR(4000),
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
