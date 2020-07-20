SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spa].[SUN_SetCreditApplication]
(   
	  @pRowID BIGINT,
	  @pRecStatus CHAR(1),
	  @pCreditExpiryDate DATE,
	  @pAppliedAmt NUMERIC(18,4),
	  @pCurrCode VARCHAR(3),
	  @pActionType CHAR(1), -- I/U/C
	  @pIsExamined BIT,
	  @pMainCompNo INT,
	  @pDtlJson NVARCHAR(MAX),
	  @pExecutedBy BIGINT,
	  @pCreditTranRID BIGINT  = NULL,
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

		DECLARE  @sThisTableName	VARCHAR(50) = 'CreditApplication', -- For RowID
		@sThisDtlTableName	VARCHAR(50) = 'CreditApplicationDtl',
		@sRowID BIGINT,
		@sDtlRowID BIGINT,
		@sMainType VARCHAR(30),
		@sSubType VARCHAR(30),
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
		SubType VARCHAR(30),
		RecordState CHAR(1)
	)
	INSERT INTO
		@sDtlTable
	SELECT 
		RowNum = ROW_NUMBER() OVER ( ORDER BY RowID ),
		RowID,
		MainType,
		SubType,
		RecordState
	FROM OPENJSON(@pDtlJson) WITH (
	RowID BIGINT '$.RowID', 
	MainType VARCHAR(30) '$.MainType',
	SubType VARCHAR(30) '$.SubType',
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

			INSERT INTO [dbo].[CreditApplication]
			(
				RowID,
			    CreditExpiryDate,
				AppliedAmt,
				CurrCode
			)
			VALUES(
				@sRowID,
			    @pCreditExpiryDate,
				@pAppliedAmt,
				@pCurrCode)

		WHILE (@sLoopStart <= @sTotalPendingUpdatedRecords)
			BEGIN
				SELECT
					@sMainType = MainType,
					@sSubType = SubType
				FROM
					@sDtlTable 
				WHERE 
					RowNum = @sLoopStart
				EXEC spa.GetRowID @pMainCompNo, @sThisDtlTableName, @sDtlRowID OUTPUT;
				INSERT INTO 
					dbo.CreditApplicationDtl
				(
					RowID,
					RefRID,
					MainType,
					SubType,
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
					@sSubType,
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
				DECLARE @sCARecStatus CHAR(1)
				SELECT @sCARecStatus = RecStatus FROM dbo.AgentApplication WHERE AppRID = @pRowID AND RecType = 'CREDIT_APP'
				IF  @pRecStatus IN ('W', 'P', 'A') AND @sCARecStatus IN ('W', 'P', 'A', 'R', 'T')
				BEGIN
					UPDATE 
						ca
					SET 
						CreditExpiryDate = ISNULL(@pCreditExpiryDate, CreditExpiryDate), AppliedAmt = ISNULL(@pAppliedAmt, AppliedAmt), CurrCode = ISNULL(@pCurrCode, CurrCode)
					FROM
						[dbo].[CreditApplication] ca
					INNER JOIN
						[dbo].[AgentApplication] aga
					ON
						ca.RowID = aga.AppRID
					WHERE 
						ca.RowID = @pRowID

					WHILE (@sLoopStart <= @sTotalPendingUpdatedRecords)
					BEGIN
						SELECT
							@sDtlRowID = RowID,
							@sMainType = MainType,
							@sSubType = SubType,
							@sDtlRecordState = RecordState
						FROM
							@sDtlTable 
						WHERE 
							RowNum = @sLoopStart

						IF @sDtlRecordState = 'I' BEGIN
							EXEC spa.GetRowID @pMainCompNo, @sThisDtlTableName, @sDtlRowID OUTPUT;
							INSERT INTO 
								dbo.CreditApplicationDtl
							(
								RowID,
								RefRID,
								MainType,
								SubType,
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
								@sSubType,
								'A',
								@sNow,
								@pExecutedBy,
								@sNow,
								@pExecutedBy	
						END
						ELSE IF @sDtlRecordState = 'U' BEGIN			
							UPDATE 
								cad
							SET
								SubType = ISNULL(@sSubType, SubType),
								UpdBy = @pExecutedBy,
								UpdDT = @sNow
							FROM 
								dbo.CreditApplicationDtl cad
							WHERE 
								cad.RowID = @sDtlRowID
						END
						ELSE IF @sDtlRecordState = 'D' BEGIN			
							UPDATE 
								cad
							SET
								RecStatus = 'T',
								UpdBy = @pExecutedBy,
								UpdDT = @sNow
							FROM 
								dbo.CreditApplicationDtl cad
							WHERE 
								cad.RowID = @sDtlRowID
						END
						Set @sLoopStart = @sLoopStart + 1
					END
				END
				ELSE IF @pRecStatus = 'M'
				BEGIN
					UPDATE [dbo].[CreditApplication] 
					SET CreditTranRID = @pCreditTranRID
					WHERE RowID = @pRowID
				END
				ELSE
				BEGIN
					UPDATE [dbo].[CreditApplication] 
					SET AppliedAmt = ISNULL(@pAppliedAmt, AppliedAmt)
					WHERE RowID = @pRowID
				END
			END
			ELSE IF @pActionType = 'D'
			BEGIN
				UPDATE 
					cad
				SET
					RecStatus = 'T',
					UpdBy = @pExecutedBy,
					UpdDT = @sNow
				FROM 
					dbo.CreditApplicationDtl cad
				WHERE 
					cad.RefRID = @sRowID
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
