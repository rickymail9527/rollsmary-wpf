SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE PROC [spa].[SUN_SetAccountInfoApplication]
(   
	  @pRowID BIGINT,
	  @pRecStatus CHAR(1),
	  @pCompNo INT,
	  @pCageCodeIn VARCHAR(14),
	  @pAgentCodeIn VARCHAR(14), -- AccountInfoApplication
	  @pAgentUpdateJson NVARCHAR(MAX),
	  @pAgentExtUpdateJson NVARCHAR(MAX),
	  @pAllAlteredStr NVARCHAR(MAX),
	  @pAllAlteredManageStr NVARCHAR(MAX),
	  @pSensitiveAlteredStr NVARCHAR(MAX),
	  @pNegativeSMSJson NVARCHAR(MAX),
	  @pAgentTypeSMSStr NVARCHAR(MAX),
	  @pAgentAuthAccessJson NVARCHAR(MAX),
	  @pAgentTelUpdateJson NVARCHAR(MAX),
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

		DECLARE  @sThisTableName	VARCHAR(50) = 'AccountInfoApplication', -- For RowID
		@sThisDtlTableName	VARCHAR(50) = 'AccountInfoApplicationDtl',
		@sRowID BIGINT,
		@sDtlRowID BIGINT,
		@sMainType VARCHAR(30),
		@sSubType VARCHAR(30),
		@sDtlRecordState CHAR(1),
		@sLoopStart INT = 1,
        @sBeginTranCount	INT = 0,
		@sTotalPendingUpdatedRecords INT,
		@sNow				DATETIME2 = dbo.fnUTC8Now(),
		@sAgARowID BIGINT;
		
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

			INSERT INTO dbo.AccountInfoApplication
			(
			    RowID,
			    AgentUpdateJson,
				AgentExtUpdateJson,
			    AllAlteredStr,
			    AllAlteredManageStr,
			    SensitiveAlteredStr,
			    NegativeSMSJson,
			    AgentTypeSMSStr,
			    CompNo,
			    CageCodeIn,
				AgentCodeIn,
				AgentAuthAccessJson,
				AgentTelUpdateJson
			)
			VALUES(
				@sRowID,
			    @pAgentUpdateJson,
				@pAgentExtUpdateJson,
				@pAllAlteredStr,
				@pAllAlteredManageStr,
				@pSensitiveAlteredStr,
				@pNegativeSMSJson,
				@pAgentTypeSMSStr,
				@pCompNo,
				@pCageCodeIn,
				@pAgentCodeIn,
				@pAgentAuthAccessJson,
				@pAgentTelUpdateJson
			);

			PRINT 'Finish I AccountInfo';

			WHILE (@sLoopStart <= @sTotalPendingUpdatedRecords)
			BEGIN
				SELECT
					@sMainType = MainType,
					@sSubType = SubType
				FROM
					@sDtlTable 
				WHERE 
					RowNum = @sLoopStart;

				PRINT @sMainType;
				PRINT @sSubType;

				EXEC spa.GetRowID @pMainCompNo, @sThisDtlTableName, @sDtlRowID OUTPUT;

				PRINT @sDtlRowID;

				INSERT INTO 
					dbo.AccountInfoApplicationDtl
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

			PRINT 'Finish I AccountInfoDtl';
        END
		ELSE 
		BEGIN
			SET @sRowID = @pRowID
			IF @pActionType = 'U'
			BEGIN
				DECLARE @sCARecStatus CHAR(1)
				SELECT @sCARecStatus = RecStatus, @sAgARowID = RowID FROM dbo.AgentApplication WHERE AppRID = @pRowID AND RecType = 'ACCTINFO_APP'
				IF  @pRecStatus IN ('W', 'P', 'A') AND @sCARecStatus IN ('W', 'P', 'A', 'R', 'T')
				BEGIN
					UPDATE 
						aia
					SET 
						aia.AgentUpdateJson = ISNULL(@pAgentUpdateJson, AgentUpdateJson),
						aia.AgentExtUpdateJson = ISNULL(@pAgentExtUpdateJson, AgentExtUpdateJson),
						aia.AllAlteredStr = ISNULL(@pAllAlteredStr, AllAlteredStr),
						aia.AllAlteredManageStr = ISNULL(@pAllAlteredManageStr, AllAlteredManageStr),
						aia.SensitiveAlteredStr = ISNULL(@pSensitiveAlteredStr, SensitiveAlteredStr),
						aia.NegativeSMSJson = ISNULL(@pNegativeSMSJson, NegativeSMSJson),
						aia.AgentTypeSMSStr = ISNULL(@pAgentTypeSMSStr, AgentTypeSMSStr),
						aia.CompNo = ISNULL(@pCompNo, CompNo),
						aia.CageCodeIn = ISNULL(@pCageCodeIn, CageCodeIn),
						aia.AgentCodeIn = ISNULL(@pAgentCodeIn, aia.AgentCodeIn),
						aia.AgentAuthAccessJson = ISNULL(@pAgentAuthAccessJson, AgentAuthAccessJson),
						aia.AgentTelUpdateJson = ISNULL(@pAgentTelUpdateJson, AgentTelUpdateJson)
					FROM
						[dbo].[AccountInfoApplication] aia
					INNER JOIN
						[dbo].[AgentApplication] aga
					ON
						aia.RowID = aga.AppRID
					WHERE 
						aia.RowID = @pRowID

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
								dbo.AccountInfoApplicationDtl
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
								dbo.AccountInfoApplicationDtl cad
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
								dbo.AccountInfoApplicationDtl cad
							WHERE 
								cad.RowID = @sDtlRowID
						END
						Set @sLoopStart = @sLoopStart + 1
					END

					IF (@pIsExamined = 1 AND @pRecStatus = 'A' AND @sCARecStatus = 'P')
					BEGIN
					    -- OP#42114, 當審批人APPROVE申請時, 將保留更改項目正式存入
						EXEC spa.SetQueProcsCFAgentUpdate @pAccountInfoApplicationRid = @pRowID,
														  @pErrCode = @pErrCode OUTPUT,
													      @pErrMsg = @pErrMsg OUTPUT;
					END
				END
				--ELSE IF @pRecStatus = 'M'
				--BEGIN
					
				--END;
				--ELSE
				--BEGIN
				--	UPDATE [dbo].[AccountInfoApplication] 
				--	SET AppliedAmt = ISNULL(@pAppliedAmt, AppliedAmt)
				--	WHERE RowID = @pRowID
				--END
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
					dbo.AccountInfoApplicationDtl cad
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
