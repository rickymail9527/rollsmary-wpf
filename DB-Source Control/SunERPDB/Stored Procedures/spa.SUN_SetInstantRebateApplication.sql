SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO




CREATE PROC [spa].[SUN_SetInstantRebateApplication]
(   
	  @pRowID BIGINT,
	  @pRecStatus CHAR(1),
	  @pCompNo INT,
	  @pCurrCode VARCHAR(3),
	  @pAppliedAmt NUMERIC(18,4),
	  @pCustomerRID BIGINT,
	  @pActionType CHAR(1), -- I/U/C
	  @pIsExamined BIT,
	  @pMainCompNo INT,
	  @pDtlJson NVARCHAR(MAX),
	  @pExecutedBy BIGINT,
	  @pTokenStatus CHAR(1) = 'N',
	  @pTokenUpdBy BIGINT = NULL,
	  @pTokenUpdDt DATETIME2(7) = NULL,
	  @pReferRID  BIGINT,
	  @pCustType  VARCHAR(10),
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

	DECLARE @sThisTableName              VARCHAR(50) = 'InstantRebateApplication', -- For RowID
			@sThisDtlTableName           VARCHAR(50) = 'InstantRebateApplicationDtl',
			@sRowID                      BIGINT,
			@sDtlRowID                   BIGINT,
			@sMainType                   VARCHAR(30),
			@sDtlRecordState             CHAR(1),
			@sLoopStart                  INT         = 1,
			@sBeginTranCount             INT         = 0,
			@sTotalPendingUpdatedRecords INT,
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
    BEGIN TRY
        -- Try to make the transaction scope as small as possible to reduce locking
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;
		IF @pActionType = 'I'
		BEGIN
			EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;

			INSERT INTO [dbo].[InstantRebateApplication]
			(
			    [RowID],
			    [CompNo],
			    [CurrCode],
			    [AppliedAmt],
			    [TokenStatus],
			    [TokenUpdBy],
			    [TokenUpdDt],
				CustomerRID,
				ReferRID,
				CustType
			)
			VALUES(
				@sRowID,
				@pCompNo,
				@pCurrCode,
				@pAppliedAmt,
				'N',
				NULL,
				NULL,
				@pCustomerRID,
				@pReferRID,
				@pCustType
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
					dbo.InstantRebateApplicationDtl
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
				SET @sLoopStart = @sLoopStart + 1
			END

			SET @sLoopStart = 1;
        END
		ELSE
		BEGIN
			SET @sRowID = @pRowID
			IF @pActionType = 'U'
			BEGIN
				DECLARE @sRecStatus CHAR(1);
				SELECT @sRecStatus = aa.RecStatus
				FROM dbo.AgentApplication AS aa
				INNER JOIN dbo.InstantRebateApplication AS ira ON ira.RowID = aa.AppRID
				WHERE aa.AppRID = @pRowID AND aa.RecType = 'INSREBATE_APP'

				IF  @pRecStatus IN ('W', 'P', 'A') AND @sRecStatus IN ('W', 'P', 'A', 'R', 'T')
				BEGIN
					UPDATE 
						ira
					SET 
						ira.CompNo = ISNULL(@pCompNo, ira.CompNo), AppliedAmt = ISNULL(@pAppliedAmt, ira.AppliedAmt), CurrCode = ISNULL(@pCurrCode, ira.CurrCode),
						ira.TokenStatus = ISNULL(@pTokenStatus, ira.TokenStatus), ira.TokenUpdBy = ISNULL(@pTokenUpdBy, ira.TokenUpdBy), ira.TokenUpdDt = ISNULL(@pTokenUpdDt, ira.TokenUpdDt)
					FROM
						[dbo].[InstantRebateApplication] ira
					INNER JOIN
						[dbo].[AgentApplication] aga
					ON
						ira.RowID = aga.AppRID
					WHERE 
						ira.RowID = @pRowID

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
								irad
							SET
								UpdBy = @pExecutedBy,
								UpdDT = @sNow
							FROM 
								dbo.InstantRebateApplicationDtl irad
							WHERE 
								irad.RowID = @sDtlRowID
						END
						ELSE IF @sDtlRecordState = 'D' BEGIN			
							UPDATE
								irad
							SET
								RecStatus = 'T',
								UpdBy = @pExecutedBy,
								UpdDT = @sNow
							FROM 
								dbo.InstantRebateApplicationDtl irad
							WHERE 
								irad.RowID = @sDtlRowID
						END
						SET @sLoopStart = @sLoopStart + 1
					END
					
					--審批後 後續動作
					IF (@pIsExamined = 1 AND @pRecStatus = 'A' AND @sRecStatus = 'P')
					BEGIN
						-- OP#42114, 當審批人APPROVE申請時, 會生成一個TOKEN, 儲存在TOKEN管理介面
						BEGIN
							UPDATE dbo.InstantRebateApplication
							SET TokenStatus = 'P',
								TokenUpdBy = 1000000000,
								TokenUpdDt = @sNow
							WHERE RowID = @pRowID
						END
					END
				END
				IF @pRecStatus IN('M', 'T') AND @sRecStatus = 'A'
				BEGIN
					-- OP#44272, 當部門完成/部門取消時, 自動終止token
					BEGIN
						UPDATE dbo.InstantRebateApplication
						SET TokenStatus = 'T',
							TokenUpdBy = 1000000000,
							TokenUpdDt = @sNow
						WHERE RowID = @pRowID
					END
				END
			END
			ELSE IF @pActionType = 'D'
			BEGIN
				UPDATE 
					irad
				SET
					RecStatus = 'T',
					UpdBy = @pExecutedBy,
					UpdDT = @sNow
				FROM 
					dbo.InstantRebateApplicationDtl irad
				WHERE 
					irad.RefRID = @sRowID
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
