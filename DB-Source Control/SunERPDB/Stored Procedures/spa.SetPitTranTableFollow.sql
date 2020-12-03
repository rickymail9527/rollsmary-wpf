SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetPitTranTableFollow]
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
        @sThisTableName			VARCHAR(50) = 'PitTranTableFollow', -- For RowID
    	@sBeginTranCount		INT = 0,
        @sRowID					BIGINT = 0,
        @sLoopStart				INT = 1,
		@sUpdDt					DATETIME2 = dbo.fnUTC8Now()

	DECLARE @vDataSet_SetPitTranTableFollow TABLE(
        wRowNum             BIGINT IDENTITY(1, 1) PRIMARY KEY,
        RowID				BIGINT, 
		CompNo				INT, 
		CageCodeIn			VARCHAR(14),
		TableRID			BIGINT, 
		FollowBy			BIGINT, 
		RecStatus			CHAR(1), 
		StartDT				DATETIME2(7), 
		UpdBy				BIGINT, 
		UpdDT				DATETIME2(7),
		RecordState			VARCHAR(1)
    );

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';


	INSERT INTO @vDataSet_SetPitTranTableFollow
	(
	    RowID,
	    CompNo,
	    CageCodeIn,
	    TableRID,
	    FollowBy,
	    RecStatus,
	    StartDT,
	    UpdBy,
	    UpdDT,
	    RecordState
	)	
	SELECT
		RowID			= T.tmp.value('@RowID', 'BIGINT'), 
		CompNo			= T.tmp.value('@CompNo', 'INT'), 
		CageCodeIn		= T.tmp.value('@CageCodeIn', 'VARCHAR(14)'), 		
		TableRID		= T.tmp.value('@TableRID', 'BIGINT'), 
		FollowBy		= T.tmp.value('@FollowBy', 'BIGINT'), 
		RecStatus		= T.tmp.value('@RecStatus', 'CHAR(1)'), 
		StartDT			= T.tmp.value('@StartDT', 'DATETIME2(7)'), 
		UpdBy			= T.tmp.value('@UpdBy', 'BIGINT'), 
		UpdDT			= T.tmp.value('@UpdDT', 'DATETIME2(7)'),
		RecordState		= T.tmp.value('@RecordState',	'VARCHAR(1)')
    FROM @pXML.nodes('/DataSet/Record') T (tmp)
    WHERE T.tmp.value('@RowID', 'BIGINT') IS NOT NULL

	
	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END		
        
        SET @sLoopStart = 1
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM @vDataSet_SetPitTranTableFollow))
			BEGIN

				IF (SELECT RecordState FROM @vDataSet_SetPitTranTableFollow WHERE wRowNum = @sLoopStart) = 'I' BEGIN
								
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT

					INSERT INTO dbo.PitTranTableFollow
					(
					    RowID,
					    CompNo,
					    CageCodeIn,
					    CrtTimestamp,
					    TableRID,
					    FollowBy,
					    RecStatus,
					    StartDT,
					    UpdBy,
					    UpdDT
					)					
					SELECT
                        @sRowID,                        
                        CompNo,
                        CageCodeIn,
						dbo.fnUTC8Now(),
                        TableRID,
                        FollowBy,
                        RecStatus,
                        StartDT,
                        UpdBy,
                        UpdDT
					FROM
						@vDataSet_SetPitTranTableFollow 
					WHERE 
						wRowNum = @sLoopStart

				END
				ELSE IF (SELECT RecordState FROM @vDataSet_SetPitTranTableFollow where wRowNum = @sLoopStart) = 'U' BEGIN						

					UPDATE 
						pttf
					SET
						RecStatus = tmp.RecStatus,
						UpdBy = tmp.UpdBy, 
						UpdDt = @sUpdDt
					FROM dbo.PitTranTableFollow pttf
					INNER JOIN @vDataSet_SetPitTranTableFollow tmp 
						ON tmp.wRowNum = @sLoopStart 
						AND tmp.RowID = pttf.RowID

				END
				ELSE IF (SELECT RecordState FROM @vDataSet_SetPitTranTableFollow where wRowNum = @sLoopStart) = 'D' BEGIN										
					SET @pErrCode = 1;
					RAISERROR ('Deleted operation is not allowed', 16, 1);
				END

				Set @sLoopStart = @sLoopStart + 1
	
			END

		-- Return RowID affected
		SELECT
        	RowID = RowID
        FROM
        	@vDataSet_SetPitTranTableFollow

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
        
		SELECT 
        	@sErrorNum = ERROR_NUMBER(), 
            @sCatchErrorMessage = ERROR_MESSAGE(), 
            @xstate = XACT_STATE(), 
            @sProcedureName = OBJECT_NAME(@@PROCID)
		
        IF ISNULL(@pErrCode, 0) = 0 BEGIN
        	SET @pErrCode = 999;
        END
		SET @sErrorMessage = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
		IF (@pErrMsg = '')
		SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
       IF @sBeginTranCount = 0
                BEGIN
                    IF @xstate <> 0
                        ROLLBACK;        
        -- Write Log
                    EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sErrorMessage, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
                END;
            ELSE
                THROW;
        END CATCH;

		   

END


GO
