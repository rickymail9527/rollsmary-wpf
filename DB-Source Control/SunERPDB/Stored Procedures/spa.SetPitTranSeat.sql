SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetPitTranSeat]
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
        @sThisTableName			VARCHAR(50) = 'PitTranSeat', -- For RowID
    	@sBeginTranCount		INT = 0,
		@sRowID					BIGINT = 0,
        @sLoopStart				INT = 1,
		@sUpdDt					DATETIME2(7) = dbo.fnUTC8Now()

	DECLARE @vDataSet_SetPitTranSeat TABLE(
		wRowNum             BIGINT IDENTITY(1, 1) PRIMARY KEY,
        RowID				BIGINT, 
		PitTranRID			BIGINT, 
		TableRID			BIGINT, 
		SeatType			VARCHAR(5), 
		OccupiedTable		CHAR(1),
		OccupiedRoom		CHAR(1), -- added on 10/10/2019
		SeatID				INT, 
		IsTableUp			CHAR(1), 
		TableUpAmt			NUMERIC(18,4), 
		FollowBy			BIGINT, 
		RecStatus			CHAR(1), 
		UUID				VARCHAR(30), 
		UpdBy				BIGINT, 
		UpdDT				DATETIME2(7),
		RecordState			VARCHAR(1)
    );

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';


	INSERT INTO @vDataSet_SetPitTranSeat
	(
	    RowID,
	    PitTranRID,
	    TableRID,
	    SeatType,
	    OccupiedTable,
		OccupiedRoom, -- added on 10/10/2019
	    SeatID,
	    IsTableUp,
	    TableUpAmt,
	    FollowBy,
	    RecStatus,
	    UUID,
	    UpdBy,
	    UpdDT,
	    RecordState
	)	
	SELECT
		RowID			= T.tmp.value('@RowID',			'BIGINT'), 
		PitTranRID		= T.tmp.value('@PitTranRID',	'BIGINT'),  
		TableRID		= T.tmp.value('@TableRID',		'BIGINT'), 
		SeatType		= T.tmp.value('@SeatType',		'VARCHAR(5)'), 
		OccupiedTable	= T.tmp.value('@OccupiedTable', 'CHAR(1)'), 
		OccupiedRoom	= T.tmp.value('@OccupiedRoom',  'CHAR(1)'),  -- added on 10/10/2019
		SeatID			= T.tmp.value('@SeatID',		'INT'), 
		IsTableUp		= T.tmp.value('@IsTableUp',		'CHAR(1)'), 
		TableUpAmt		= T.tmp.value('@TableUpAmt',	'NUMERIC(18,4)'), 
		FollowBy		= T.tmp.value('@FollowBy',		'BIGINT'), 
		RecStatus		= T.tmp.value('@RecStatus',		'CHAR(1)'), 
		UUID			= T.tmp.value('@UUID',			'VARCHAR(30)'), 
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
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM @vDataSet_SetPitTranSeat))
			BEGIN

				IF (SELECT RecordState FROM @vDataSet_SetPitTranSeat WHERE wRowNum = @sLoopStart) = 'I' BEGIN
								
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT

					INSERT INTO dbo.PitTranSeat
					(
					    RowID,
					    PitTranRID,
					    CrtTimestamp,
					    TableRID,
					    SeatType,
					    OccupiedTable, 
						OccupiedRoom, -- added on 10/10/2019
					    SeatID,
					    IsTableUp,
					    TableUpAmt,
					    FollowBy,
					    RecStatus,
					    UUID,
					    UpdBy,
					    UpdDT
					)									
					SELECT
                        @sRowID,
                        PitTranRID,
                        dbo.fnUTC8Now(),
                        TableRID,
                        SeatType,
                        OccupiedTable,
						OccupiedRoom, -- added on 10/10/2019
                        SeatID,
                        IsTableUp,
                        TableUpAmt,
                        FollowBy,
                        RecStatus,
                        UUID,
                        UpdBy,
                        @sUpdDt
					FROM
						@vDataSet_SetPitTranSeat 
					WHERE 
						wRowNum = @sLoopStart

						UPDATE @vDataSet_SetPitTranSeat SET RowID = @sRowID WHERE wRowNum = @sLoopStart
				END
				ELSE IF (SELECT RecordState FROM @vDataSet_SetPitTranSeat where wRowNum = @sLoopStart) = 'U' BEGIN						

					UPDATE 
						pts
					SET
						RecStatus = tmp.RecStatus
					FROM dbo.PitTranSeat pts
					INNER JOIN @vDataSet_SetPitTranSeat tmp 
						ON tmp.wRowNum = @sLoopStart 
						AND tmp.RowID = pts.RowID

				END
				ELSE IF (SELECT RecordState FROM @vDataSet_SetPitTranSeat where wRowNum = @sLoopStart) = 'D' BEGIN
											
					SET @pErrCode = 1;
					RAISERROR ('Deleted operation is not allowed', 16, 1);
				END

				Set @sLoopStart = @sLoopStart + 1
	
			END
	
		-- Return RowID affected
		--SELECT RowID = RowID
  --      FROM @vDataSet_SetPitTranSeat

	    IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
            IF @pTestMode = 1
                ROLLBACK;
            ELSE
                COMMIT;
        END
		
    END TRY
    BEGIN CATCH
		DECLARE 
        	@sErrorNum INT, 
            @sCatchErrorMessage NVARCHAR(4000), 
            @xstate INT,
            @sProcedureName VARCHAR(100),
            @sRtnCodeLog INT,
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
