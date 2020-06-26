SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spa].[SUN_SetSpecificCommissionApplication]
(   
	  @pRowID BIGINT,
	  @pRecStatus CHAR(1),
	  @pActionType CHAR(1), -- I/U/C
	  @pIsExamined BIT,
	  @pMainCompNo INT,
	  @pDtlJson NVARCHAR(MAX),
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

		 DECLARE  @sThisTableName	VARCHAR(50) = 'SpecificCommissionApplication', -- For RowID
			@sThisDtlTableName	VARCHAR(50) = 'SpecificCommissionApplicationDtl',
			@sRowID BIGINT,
			@sDtlRowID BIGINT,
			@sMainType VARCHAR(30),
			@sAppliedAmt NUMERIC(18, 4),
			@sCurrCode VARCHAR(3),
			@sExtraPoint NUMERIC(18, 4),
			@sDtlRecordState CHAR(1),
			@sLoopStart INT = 1,
            @sBeginTranCount	INT = 0,
			@sTotalPendingUpdatedRecords INT,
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
			AppliedAmt NUMERIC(18, 4),
			CurrCode VARCHAR(3),
			ExtraPoint NUMERIC(18, 4),
			RecordState CHAR(1)
		)
		INSERT INTO
			@sDtlTable
		SELECT 
			RowNum = ROW_NUMBER() OVER ( ORDER BY RowID ),
			RowID,
			MainType,
			AppliedAmt,
			CurrCode,
			ExtraPoint,
			RecordState
		FROM OPENJSON(@pDtlJson) WITH (
		RowID BIGINT '$.RowID', 
		MainType VARCHAR(30) '$.MainType',
		AppliedAmt NUMERIC(18, 4) '$.AppliedAmt',
		CurrCode VARCHAR(3) '$.CurrCode',
		ExtraPoint NUMERIC(18, 4) '$.ExtraPoint',
		RecordState CHAR(1) '$.RecordState')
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
			INSERT INTO [dbo].[SpecificCommissionApplication]
			(
				RowID
			)
			VALUES(
				@sRowID)

			WHILE (@sLoopStart <= @sTotalPendingUpdatedRecords)
				BEGIN
					SELECT
						@sMainType = MainType,
						@sAppliedAmt = AppliedAmt,
						@sCurrCode = CurrCode,
						@sExtraPoint = ExtraPoint
					FROM
						@sDtlTable 
					WHERE 
						RowNum = @sLoopStart
					EXEC spa.GetRowID @pMainCompNo, @sThisDtlTableName, @sDtlRowID OUTPUT;
					INSERT INTO 
						dbo.SpecificCommissionApplicationDtl
					(
						RowID,
						RefRID,
						MainType,
						AppliedAmt,
						CurrCode,
						ExtraPoint,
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
						@sAppliedAmt,
						@sCurrCode,
						@sExtraPoint,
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
				SELECT @sRecStatus = RecStatus FROM dbo.AgentApplication WHERE AppRID = @pRowID AND RecType = 'SPECIFICCOMM_APP'
				IF @pRecStatus IN ('W', 'P', 'A') AND @sRecStatus IN ('W', 'P', 'A', 'R', 'T')
				BEGIN
					WHILE (@sLoopStart <= @sTotalPendingUpdatedRecords)
					BEGIN
						SELECT
							@sDtlRowID = RowID,
							@sMainType = MainType,
							@sAppliedAmt = AppliedAmt,
							@sCurrCode = CurrCode,
							@sExtraPoint = ExtraPoint,
							@sDtlRecordState = RecordState
						FROM
							@sDtlTable 
						WHERE 
							RowNum = @sLoopStart

						IF @sDtlRecordState = 'I' BEGIN
							EXEC spa.GetRowID @pMainCompNo, @sThisDtlTableName, @sDtlRowID OUTPUT;
							INSERT INTO 
								dbo.SpecificCommissionApplicationDtl
							(
								RowID,
								RefRID,
								MainType,
								AppliedAmt,
								CurrCode,
								ExtraPoint,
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
								@sAppliedAmt,
								@sCurrCode,
								@sExtraPoint,
								'A',
								@sNow,
								@pExecutedBy,
								@sNow,
								@pExecutedBy	
						END
						ELSE IF @sDtlRecordState = 'U' BEGIN			
							UPDATE 
								pad
							SET
								AppliedAmt = ISNULL(@sAppliedAmt, AppliedAmt),
								CurrCode = ISNULL(@sCurrCode, CurrCode),
								ExtraPoint = ISNULL(@sExtraPoint, ExtraPoint),
								UpdBy = @pExecutedBy,
								UpdDT = @sNow
							FROM 
								dbo.SpecificCommissionApplicationDtl pad
							WHERE 
								pad.RowID = @sDtlRowID
						END
						ELSE IF @sDtlRecordState = 'D' BEGIN			
							UPDATE 
								pad
							SET
								RecStatus = 'T',
								UpdBy = @pExecutedBy,
								UpdDT = @sNow
							FROM 
								dbo.SpecificCommissionApplicationDtl pad
							WHERE 
								pad.RowID = @sDtlRowID
						END
						Set @sLoopStart = @sLoopStart + 1
					END
				END
				--ELSE IF @pRecStatus = 'M'
				--BEGIN

				--END
			END
			ELSE IF @pActionType = 'D'
			BEGIN
				UPDATE 
					scad
				SET
					RecStatus = 'T',
					UpdBy = @pExecutedBy,
					UpdDT = @sNow
				FROM 
					dbo.SpecificCommissionApplicationDtl scad
				WHERE 
					scad.RefRID = @sRowID
			END
		END
		IF @pErrCode > 0
		BEGIN
			RAISERROR(@pErrMsg, 16, 1);
		END;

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
                @sCatchErrorMessage NVARCHAR(4000),
				@sProcedureName VARCHAR(100),
                @sRtnCodeLog INT,
				@sErrMessageLog NVARCHAR(4000),
                @xstate INT;
                
		SET @sProcedureName = OBJECT_NAME(@@PROCID);
        SET @sErrorNum = ERROR_NUMBER();
        SET @sCatchErrorMessage = ERROR_MESSAGE();
        SET @xstate = XACT_STATE();
        

        IF ISNULL(@pErrCode, 0) = 0
        BEGIN
            SET @pErrCode = 999;
        END;
        SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);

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
