SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spa].[SUN_SetRollingApplication]
(   
	  @pRowID BIGINT,
	  @pRecStatus CHAR(1),
	  @pCompNo INT,
	  @pCurrCode VARCHAR(3),
	  @pAppliedAmt NUMERIC(18,4),
	  @pStartDateTime DATETIME2(7),
	  @pEndDateTime DATETIME2(7),
	  @pProgramCentreRID BIGINT = NULL,
	  @pActionType CHAR(1), -- I/U/C
	  @pIsExamined BIT,
	  @pMainCompNo INT,
	  @pDtlJson NVARCHAR(MAX),
	  @pExecutedBy BIGINT,
	  @pTokenStatus CHAR(1) = 'N',
	  @pTokenUpdBy BIGINT = NULL,
	  @pTokenUpdDt DATETIME2(7) = NULL,
	  @pAgentLst NVARCHAR(MAX) = NULL,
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

	DECLARE @sThisTableName              VARCHAR(50) = 'RollingApplication', -- For RowID
			@sThisDtlTableName           VARCHAR(50) = 'RollingApplicationDtl',
			@sThisApplAgentTableName     VARCHAR(50) = 'RollingApplicationAgent',
			@sRowID                      BIGINT,
			@sDtlRowID                   BIGINT,
			@sApplAgentRowID             BIGINT,
			@sMainType                   VARCHAR(30),
			@sDtlRecordState             CHAR(1),
			@sApplAgentRecordState       CHAR(1),
			@sLoopStart                  INT         = 1,
			@sBeginTranCount             INT         = 0,
			@sTotalPendingUpdatedRecords INT,
			@sTotalPendingUpdatedAgent   INT,
			@sApplAgentCodeIn            VARCHAR(14),
			@sNow                        DATETIME2   = dbo.fnUTC8Now()
		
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
		RecordState CHAR(1)
	)
	INSERT INTO
		@sDtlTable
	SELECT 
		RowNum = ROW_NUMBER() OVER ( ORDER BY RowID ),
		RowID,
		MainType,
		RecordState
	FROM OPENJSON(@pDtlJson) WITH (
	RowID BIGINT '$.RowID', 
	MainType VARCHAR(30) '$.MainType',
	RecordState CHAR(1) '$.RecordState')
	SELECT @sTotalPendingUpdatedRecords = COUNT(1) FROM @sDtlTable;

	DECLARE @sAgentTable TABLE(
		RowNum INT,
		RowID BIGINT,
		AgentCodeIn VARCHAR(14),
		RecordState CHAR(1)
	)
	INSERT INTO
		@sAgentTable
	SELECT 
		RowNum = ROW_NUMBER() OVER ( ORDER BY RowID ),
		ISNULL(RowID, 0),
		AgentCodeIn,
		ISNULL(RecordState, 'I')
	FROM OPENJSON(@pAgentLst) WITH (
	RowID BIGINT '$.RowID', 
	AgentCodeIn VARCHAR(14) '$.AgentCodeIn',
	RecordState CHAR(1) '$.RecordState')
	SELECT @sTotalPendingUpdatedAgent = COUNT(1) FROM @sAgentTable;
	
    BEGIN TRY
        -- Try to make the transaction scope as small as possible to reduce locking
		SET @pEndDateTime = CAST(@pEndDateTime AS DATE);
		SET @pEndDateTime = IIF(@pEndDateTime IS NOT NULL, DATEADD(SECOND, 59, DATEADD(MINUTE, 59, DATEADD(HOUR, 23, @pEndDateTime))), @pEndDateTime);  -- + 23:59:59

        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;
		IF @pActionType = 'I'
		BEGIN
			EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;

			INSERT INTO [dbo].[RollingApplication]
			(
			    [RowID],
			    [CompNo],
			    [CurrCode],
			    [AppliedAmt],
			    [StartDateTime],
			    [EndDateTime],
			    [TokenStatus],
			    [TokenUpdBy],
			    [TokenUpdDt],
				ProgramCentreRID
			)
			VALUES(
				@sRowID,
				@pCompNo,
				@pCurrCode,
				@pAppliedAmt,
				@pStartDateTime,
				@pEndDateTime,
				'N',
				NULL,
				NULL,
				@pProgramCentreRID
			)

			WHILE (@sLoopStart <= @sTotalPendingUpdatedRecords)
			BEGIN
				SELECT
					@sMainType = MainType
				FROM
					@sDtlTable 
				WHERE 
					RowNum = @sLoopStart
				EXEC spa.GetRowID @pMainCompNo, @sThisDtlTableName, @sDtlRowID OUTPUT;
				INSERT INTO 
					dbo.RollingApplicationDtl
				(
					RowID,
					RefRID,
					MainType,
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
					'A',
					@sNow,
					@pExecutedBy,
					@sNow,
					@pExecutedBy		
				Set @sLoopStart = @sLoopStart + 1
			END

			SET @sLoopStart = 1;

			WHILE (@sLoopStart <= @sTotalPendingUpdatedAgent)
			BEGIN
				SELECT
					@sApplAgentCodeIn = sat.AgentCodeIn
				FROM
					@sAgentTable AS sat 
				WHERE 
					RowNum = @sLoopStart
				EXEC spa.GetRowID @pMainCompNo, @sThisApplAgentTableName, @sApplAgentRowID OUTPUT;
				INSERT INTO 
					dbo.RollingApplicationAgent
					(
					    RowID,
					    RefRID,
					    AgentCodeIn,
					    RecStatus,
					    CrtTimestamp,
					    CreatedBy,
					    UpdDt,
					    UpdBy
					)
				SELECT
					@sApplAgentRowID, 
					@sRowID,
					@sApplAgentCodeIn,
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
				DECLARE @sRecStatus CHAR(1), @sProgramCentreRID BIGINT;
				SELECT @sRecStatus = RecStatus, @sProgramCentreRID = ra.ProgramCentreRID
				FROM dbo.AgentApplication 
				INNER JOIN dbo.RollingApplication AS ra ON ra.RowID = AppRID
				WHERE AppRID = @pRowID AND RecType = 'ROLLING_APP'

				IF  @pRecStatus IN ('W', 'P', 'A') AND @sRecStatus IN ('W', 'P', 'A', 'R', 'T')
				BEGIN
					UPDATE 
						ca
					SET 
						ca.CompNo = ISNULL(@pCompNo, ca.CompNo), AppliedAmt = ISNULL(@pAppliedAmt, AppliedAmt), CurrCode = ISNULL(@pCurrCode, CurrCode),
						ca.StartDateTime = ISNULL(@pStartDateTime, ca.StartDateTime), ca.EndDateTime = IIF(ISNULL(@pStartDateTime, ca.StartDateTime) IS NOT NULL, @pEndDateTime, ca.EndDateTime),
						ca.TokenStatus = ISNULL(@pTokenStatus, ca.TokenStatus), ca.TokenUpdBy = ISNULL(@pTokenUpdBy, ca.TokenUpdBy), ca.TokenUpdDt = ISNULL(@pTokenUpdDt, ca.TokenUpdDt)
					FROM
						[dbo].[RollingApplication] ca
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
							@sDtlRecordState = RecordState
						FROM
							@sDtlTable 
						WHERE 
							RowNum = @sLoopStart

						IF @sDtlRecordState = 'I' BEGIN
							EXEC spa.GetRowID @pMainCompNo, @sThisDtlTableName, @sDtlRowID OUTPUT;
							INSERT INTO 
								dbo.RollingApplicationDtl
							(
								RowID,
								RefRID,
								MainType,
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
								UpdBy = @pExecutedBy,
								UpdDT = @sNow
							FROM 
								dbo.RollingApplicationDtl cad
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
								dbo.RollingApplicationDtl cad
							WHERE 
								cad.RowID = @sDtlRowID
						END
						Set @sLoopStart = @sLoopStart + 1
					END

					SET @sLoopStart = 1;

					WHILE (@sLoopStart <= @sTotalPendingUpdatedAgent)
					BEGIN
						SELECT
							@sApplAgentRowID = RowID,
							@sApplAgentCodeIn = sat.AgentCodeIn,
							@sApplAgentRecordState = RecordState
						FROM
							@sAgentTable AS sat 
						WHERE 
							RowNum = @sLoopStart

						IF @sApplAgentRecordState = 'I' BEGIN
							EXEC spa.GetRowID @pMainCompNo, @sThisApplAgentTableName, @sApplAgentRowID OUTPUT;
							INSERT INTO 
								dbo.RollingApplicationAgent
								(
								    RowID,
								    RefRID,
								    AgentCodeIn,
								    RecStatus,
								    CrtTimestamp,
								    CreatedBy,
								    UpdDt,
								    UpdBy
								)
							SELECT
								@sApplAgentRowID, 
								@sRowID,
								@sApplAgentCodeIn,
								'A',
								@sNow,
								@pExecutedBy,
								@sNow,
								@pExecutedBy	
						END
						ELSE IF @sApplAgentRecordState = 'U' BEGIN			
							UPDATE 
								cad
							SET
								UpdBy = @pExecutedBy,
								UpdDT = @sNow
							FROM 
								dbo.RollingApplicationAgent cad
							WHERE 
								cad.RowID = @sApplAgentRowID
						END
						ELSE IF @sApplAgentRecordState = 'D' BEGIN			
							UPDATE 
								cad
							SET
								RecStatus = 'T',
								UpdBy = @pExecutedBy,
								UpdDT = @sNow
							FROM 
								dbo.RollingApplicationAgent cad
							WHERE 
								cad.RowID = @sApplAgentRowID
						END
						Set @sLoopStart = @sLoopStart + 1
					END

					
					--審批後 後續動作
					IF (@pIsExamined = 1 AND @pRecStatus = 'A' AND @sRecStatus = 'P')
					BEGIN
						-- OP#42114, 當審批人APPROVE申請時, 會生成一個TOKEN, 儲存在TOKEN管理介面
						BEGIN
							UPDATE dbo.RollingApplication
							SET TokenStatus = 'P',
								TokenUpdBy = 1000000000,
								TokenUpdDt = @sNow
							WHERE RowID = @pRowID
						END

						-- OP#43062, [單場單次] Program設定 & SMS 加入其他貨幣 & 組成部份 及相關申請更變, Update Program Centre Captial if 加彩
						IF (SELECT COUNT(1) FROM dbo.RollingApplication AS ra WHERE ra.TokenStatus IN ('P', 'A', 'T') AND ra.ProgramCentreRID = @sProgramCentreRID) > 1
						BEGIN
							DECLARE @sProgramCentreJson NVARCHAR(MAX);

							SELECT * INTO #sTmpProgramCentre FROM dbo.ProgramCentre AS pc WHERE pc.RowID = @sProgramCentreRID;

							UPDATE tpc
							SET tpc.CapitalAmt = tpc.CapitalAmt + @pAppliedAmt,
								tpc.UpdBy = 1000000000,
								tpc.UpdDT = @sNow
							FROM #sTmpProgramCentre           AS tpc
							--INNER JOIN dbo.RollingApplication AS ra
							--	ON ra.ProgramCentreRID = tpc.RowID
							--	   AND ra.RowID = @pRowID;

							SET @sProgramCentreJson = (SELECT *, 'U' AS RecordState FROM #sTmpProgramCentre AS stpc FOR JSON PATH);

							EXEC spa.SetProgramCentre @pBaseJson = N'[{"TestMode":0,"NonceToken":""}]',
							                          @pJson = @sProgramCentreJson,
							                          @pMainCompNo = @pMainCompNo,
							                          @pIsReturnRID = 'N',
							                          @pErrCode = @pErrCode OUTPUT,
							                          @pErrMsg = @pErrMsg OUTPUT
							IF (@pErrCode > 0)
							BEGIN
							    RAISERROR(@pErrMsg, 16, 1);
							END
						END

						-- OP#43301, [客戶業務申請] 加入提轉免批限額申請 & 相關變更
						IF EXISTS (
							SELECT 1 FROM dbo.RollingApplication ra
							INNER JOIN dbo.RollingApplicationDtl rad
							ON ra.RowID = rad.RefRID
							WHERE ra.RowID = @pRowID
							AND rad.MainType = 'RESET_ON_COUNT'
						)
						BEGIN
							INSERT INTO RollsMary.dbo.eTransferCentreON_Lock
							(
							    wAgentCodeIn,
							    wGuid,
							    wCurDateTime,
							    wDate,
							    wONType,
							    wCurrCode,
							    wAmount,
							    wAmountHKD
							)
							SELECT aa.AgentCodeIn AS wAgentCodein,
								RollsMary.dbo.fnGetGuid(99,'RAA') AS wGuid,
								@sNow AS wCurDateTime,
								FORMAT(@sNow,'yyyy-MM-dd') AS wDate,
								'RESET' AS wONType,
								'' AS wCurrCode,
								0 AS wAmount,
								0 AS wAmountHKD							
							FROM dbo.RollingApplication ra
							INNER JOIN dbo.RollingApplicationDtl rad
							ON ra.RowID = rad.RefRID
							INNER JOIN dbo.AgentApplication aa
							ON aa.AppRID = ra.RowID
							AND aa.RecType = 'ROLLING_APP'
							WHERE ra.RowID = @pRowID
							AND rad.MainType = 'RESET_ON_COUNT'
						END

					END
				END
				--ELSE
				--BEGIN
				--	UPDATE [dbo].[RollingApplication] 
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
					dbo.RollingApplicationDtl cad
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
