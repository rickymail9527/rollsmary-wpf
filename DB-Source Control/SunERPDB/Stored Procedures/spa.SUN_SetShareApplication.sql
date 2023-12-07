SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spa].[SUN_SetShareApplication]
(   
	  @pRowID BIGINT,
	  @pRecStatus CHAR(1),
	  @pActionType CHAR(1), -- I/U/C
	  @pIsExamined BIT,
	  @pMainCompNo INT,
	  @pDtlJson NVARCHAR(MAX),
	  --@pTranJson NVARCHAR(MAX),
	  @pExecutedBy BIGINT,
	  @pTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	  --@pNonceToken VARCHAR(64) ,
	  @pUpdatedRowID BIGINT OUTPUT,
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) OUTPUT
)
AS
BEGIN
SET NOCOUNT ON
SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

        ----------result set-----------
		--DECLARE @sResultSet TABLE (
		--  RowID  BIGINT
		--)     
		--SELECT * FROM @sResultSet; RETURN
		---------end result set--------

		 DECLARE  @sThisTableName	VARCHAR(50) = 'ShareApplication', -- For RowID
			@sThisDtlTableName	VARCHAR(50) = 'ShareApplicationDtl',
			@sRowID BIGINT,
			@sDtlRowID BIGINT,
			@sMainType VARCHAR(30),
			@sQuantity INT,
			@sDtlRecordState CHAR(1),
            @sLoopStart INT = 1,
            @sBeginTranCount	INT = 0,
			@sTotalPendingUpdatedRecords INT,
			--@sTotalPendingUpdatedTranRecords INT,
			@sNow				DATETIME2 = dbo.fnUTC8Now()
		
        SET @sBeginTranCount = @@trancount;
        SELECT  @pErrCode = 0 ,
                @pErrMsg = '';

		--DECLARE @sReturnRowID TABLE (
	 --   	RowID		BIGINT
	 --   )

		--SELECT RowID from @sReturnRowID
		--RETURN
		
	DECLARE @sDtlTable TABLE(
		RowNum INT,
		RowID BIGINT,
		MainType VARCHAR(30),
		Quantity INT,
		RecordState CHAR(1)
	)
	INSERT INTO
		@sDtlTable
	SELECT 
		RowNum = ROW_NUMBER() OVER ( ORDER BY RowID ),
		RowID,
		MainType,
		Quantity,
		RecordState
	FROM OPENJSON(@pDtlJson) WITH (
	RowID BIGINT '$.RowID', 
	MainType VARCHAR(30) '$.MainType',
	Quantity INT '$.Quantity',
	RecordState CHAR(1) '$.RecordState')


	--IF @pTranJson IS NOT NULL
	--BEGIN
	--	DECLARE @sCapitalTranRID BIGINT,
	--			@sThisTranTableName	VARCHAR(50) = 'ShareApplicationCapitalTran'
	--	DECLARE @sTranTable TABLE(
	--		RowNum INT,
	--		RowID BIGINT,
	--		CapitalTranRID BIGINT,
	--		RecordState CHAR(1)
	--	)
	--	INSERT INTO
	--		@sTranTable
	--	SELECT 
	--		RowNum = ROW_NUMBER() OVER ( ORDER BY RowID ),
	--		RowID,
	--		CapitalTranRID,
	--		RecordState
	--	FROM OPENJSON(@pTranJson) WITH (
	--	RowID BIGINT '$.RowID', 
	--	CapitalTranRID BIGINT '$.CapitalTranRID',
	--	RecordState CHAR(1) '$.RecordState')
	--	SELECT @sTotalPendingUpdatedTranRecords = COUNT(1) FROM @sTranTable
	--END
	SELECT @sTotalPendingUpdatedRecords = COUNT(1) FROM @sDtlTable
    BEGIN TRY
        -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;
		IF @pActionType = 'I'
		BEGIN
			EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;

			INSERT INTO [dbo].[ShareApplication]
			(
				RowID
			)
			VALUES(
				@sRowID)

			WHILE (@sLoopStart <= @sTotalPendingUpdatedRecords)
				BEGIN
					SELECT
						@sMainType = MainType,
						@sQuantity = Quantity
					FROM
						@sDtlTable 
					WHERE 
						RowNum = @sLoopStart
					EXEC spa.GetRowID @pMainCompNo, @sThisDtlTableName, @sDtlRowID OUTPUT;
					INSERT INTO 
						dbo.ShareApplicationDtl
					(
						RowID,
						RefRID,
						MainType,
						Quantity,
						RecStatus,
						CrtTimestamp,
						CreatedBy,
						UpdDt,
						UpdBy
					)
					SELECT
						@sDtlRowID, 
						@sRowID,
						@sMainType,
						@sQuantity,
						'A',
						@sNow,
						@pExecutedBy,
						@sNow,
						@pExecutedBy		
					Set @sLoopStart = @sLoopStart + 1
				END
        END
		ELSE 
		BEGIN
			SET @sRowID = @pRowID
			IF @pActionType = 'U'
			BEGIN
				DECLARE @sRecStatus CHAR(1)
				SELECT @sRecStatus = RecStatus FROM dbo.AgentApplication WHERE AppRID = @pRowID AND RecType = 'SHARE_APP'
				IF @pRecStatus IN ('W', 'P', 'A') AND @sRecStatus IN ('W', 'P', 'A', 'R', 'T')
				BEGIN
					WHILE (@sLoopStart <= @sTotalPendingUpdatedRecords)
					BEGIN
						SELECT
							@sDtlRowID = RowID,
							@sMainType = MainType,
							@sQuantity = Quantity,
							@sDtlRecordState = RecordState
						FROM
							@sDtlTable 
						WHERE 
							RowNum = @sLoopStart

						IF @sDtlRecordState = 'I' BEGIN
							EXEC spa.GetRowID @pMainCompNo, @sThisDtlTableName, @sDtlRowID OUTPUT;
							INSERT INTO 
								dbo.ShareApplicationDtl
							(
								RowID,
								RefRID,
								MainType,
								Quantity,
								RecStatus,
								CrtTimestamp,
								CreatedBy,
								UpdDt,
								UpdBy
							)
							SELECT
								@sDtlRowID, 
								@sRowID,
								@sMainType,
								@sQuantity,
								'A',
								@sNow,
								@pExecutedBy,
								@sNow,
								@pExecutedBy	
						END
						ELSE IF @sDtlRecordState = 'U' BEGIN			
							UPDATE 
								sad
							SET
								Quantity = ISNULL(@sQuantity, Quantity),
								UpdBy = @pExecutedBy,
								UpdDT = @sNow
							FROM 
								dbo.ShareApplicationDtl sad
							WHERE 
								sad.RowID = @sDtlRowID
						END
						ELSE IF @sDtlRecordState = 'D' BEGIN			
							UPDATE 
								sad
							SET
								RecStatus = 'T',
								UpdBy = @pExecutedBy,
								UpdDT = @sNow
							FROM 
								dbo.ShareApplicationDtl sad
							WHERE 
								sad.RowID = @sDtlRowID
						END
						Set @sLoopStart = @sLoopStart + 1
					END
				END
				--ELSE IF @pRecStatus= 'M' AND @sRecStatus = 'F'
				--BEGIN
				--	WHILE (@sLoopStart <= @sTotalPendingUpdatedTranRecords)
				--	BEGIN
				--		SELECT
				--			@sDtlRowID = RowID,
				--			@sCapitalTranRID = CapitalTranRID,
				--			@sDtlRecordState = RecordState
				--		FROM
				--			@sTranTable 
				--		WHERE 
				--			RowNum = @sLoopStart

				--		IF @sDtlRecordState = 'I' BEGIN
				--			EXEC spa.GetRowID @pMainCompNo, @sThisTranTableName, @sDtlRowID OUTPUT;
				--			INSERT INTO 
				--				dbo.ShareApplicationCapitalTran
				--			(
				--				RowID,
				--				ShareAppRID,
				--				CapitalTranRID,
				--				RecStatus,
				--				CrtTimestamp,
				--				CreatedBy,
				--				UpdDt,
				--				UpdBy
				--			)
				--			SELECT
				--				@sDtlRowID, 
				--				@sRowID,
				--				@sCapitalTranRID,
				--				'A',
				--				@sNow,
				--				@pExecutedBy,
				--				@sNow,
				--				@pExecutedBy	
				--		END
				--		ELSE IF @sDtlRecordState = 'D' BEGIN			
				--			UPDATE 
				--				sad
				--			SET
				--				RecStatus = 'T',
				--				UpdBy = @pExecutedBy,
				--				UpdDT = @sNow
				--			FROM 
				--				dbo.ShareApplicationCapitalTran sad
				--			WHERE 
				--				sad.RowID = @sDtlRowID
				--		END
				--		Set @sLoopStart = @sLoopStart + 1
				--	END
				--END
			END
			ELSE IF @pActionType = 'D'
			BEGIN
				UPDATE 
					sad
				SET
					RecStatus = 'T',
					UpdBy = @pExecutedBy,
					UpdDT = @sNow
				FROM 
					dbo.ShareApplicationDtl sad
				WHERE 
					sad.RefRID = @sRowID

				--UPDATE 
				--	sad
				--SET
				--	RecStatus = 'T',
				--	UpdBy = @pExecutedBy,
				--	UpdDT = @sNow
				--FROM 
				--	dbo.ShareApplicationCapitalTran sad
				--WHERE 
				--	sad.ShareAppRID = @sRowID
			END
		END

        IF @sBeginTranCount = 0
           AND @@trancount > 0
        BEGIN
            IF @pTestMode = 1
                ROLLBACK;
            ELSE
			BEGIN
                COMMIT;
			END
        END;
		SELECT @pUpdatedRowID = @sRowID
    END TRY
    BEGIN CATCH
        DECLARE @sErrorNum INT,
                @stchErrorMessage NVARCHAR(4000),
				@sProcedureName VARCHAR(100),
                @sRtnCodeLog INT,
				@sErrMessageLog NVARCHAR(4000),
                @xstate INT;
                
		SET @sProcedureName = OBJECT_NAME(@@PROCID);
        SET @sErrorNum = ERROR_NUMBER();
        SET @stchErrorMessage = ERROR_MESSAGE();
        SET @xstate = XACT_STATE();
        


        SET @pErrCode = 999;

        SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @stchErrorMessage);

        IF @sBeginTranCount = 0
        BEGIN
            IF @xstate <> 0
                ROLLBACK;

            -- Write Log
            EXEC spa.WriteErrorLog @pMainCompNo,
                                   @pMainCompNo,
                                   'DB',
                                   'ERROR',
                                   @sProcedureName,
                                   @pErrMsg,
                                   @sRtnCodeLog OUTPUT,
                                   @sErrMessageLog OUTPUT;
        END;
        ELSE
            THROW;
    END CATCH;
END

GO
