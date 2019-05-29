SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

/**** eEasyBetGameBal ****/
CREATE PROCEDURE [util].[RecalEasyBetGameBal] (
	@pSessionID BIGINT,
	@pErrCode INT = 0 OUTPUT,
	@pErrMsg NVARCHAR(200) OUTPUT

	/*
	EXEC util.RecalEasyBetGameBal @pSessionID = 0, -- bigint
	    @pErrCode = 0, -- int
	    @pErrMsg = N'' -- nvarchar(200)
	*/
	)
AS
BEGIN
	SET NOCOUNT ON;
	
	DECLARE @sBeginTranCount INT = 0

	DECLARE 
		@sCompNo INT,
		@sCageCodeIn VARCHAR(14),
		@sSessionID BIGINT,
		@sTranType VARCHAR(20),
		@sTranDateTime DATETIME2(7),
		@sBetAmt NUMERIC(18, 4),
		@sBetResult VARCHAR(5),
		@sWinlossAmt NUMERIC(18, 4),
		@sTranAmt NUMERIC(18, 4),
		@sBalBfAmt NUMERIC(18, 4),
		@sBalAmt NUMERIC(18, 4),
		@sNRefTranAmt NUMERIC(18, 4),
		@sNRefBalBfAmt NUMERIC(18, 4),
		@sNRefBalAmt NUMERIC(18, 4),
		@sStatus VARCHAR(1),
		@sUpdBy BIGINT,
		@sImportRid BIGINT,
		@sSeqNo BIGINT

	BEGIN TRY
		IF (ISNULL(@pSessionID, 0) <> 0)
		BEGIN
			IF @sBeginTranCount = 0
			BEGIN
				BEGIN TRAN
			END

			DELETE eebgb
			--SELECT * 
			FROM telb.eEasyBetGameBal eebgb
			WHERE eebgb.wSessionID = @pSessionID

			DECLARE @merge_cursor CURSOR
			DECLARE @sCount INT = 0

			SELECT @sCount = count(*) FROM telb.eEasyBetGameHist eebgh WHERE eebgh.wSessionID = @pSessionID

			IF (@sCount > 0)
			BEGIN 
				SET @merge_cursor = CURSOR FAST_FORWARD
				FOR

				SELECT 
					mc.wCompNo,
					mc.wCageCodeIn,
					mc.wSessionID,
					mc.wTranType,
					mc.wTranDateTime,
					mc.wBetAmt,
					mc.wBetResult,
					mc.wWinlossAmt,
					mc.wTranAmt,
					mc.wBalBfAmt,
					mc.wBalAmt,
					mc.wNRefTranAmt,
					mc.wNRefBalBfAmt,
					mc.wNRefBalAmt,
					mc.wStatus,
					mc.wUpdBy,
					mc.wImportRid,
					mc.wSeqNo
				FROM telb.eEasyBetGameHist mc
				WHERE mc.wSessionID = @pSessionID
				ORDER BY mc.wSessionID, mc.wSeqNo

				OPEN @merge_cursor
				
				FETCH NEXT FROM @merge_cursor INTO 
					@sCompNo,
					@sCageCodeIn,
					@sSessionID,
					@sTranType,
					@sTranDateTime,
					@sBetAmt,
					@sBetResult,
					@sWinlossAmt,
					@sTranAmt,
					@sBalBfAmt,
					@sBalAmt,
					@sNRefTranAmt,
					@sNRefBalBfAmt,
					@sNRefBalAmt,
					@sStatus,
					@sUpdBy,
					@sImportRid,
					@sSeqNo
				
				WHILE @@FETCH_STATUS = 0
				BEGIN				
					--------- Start Insert / Update eEasyBetGameBal ------------------------------
					IF (
						SELECT COUNT(1) 
						FROM telb.eEasyBetGameBal eebgb
						WHERE eebgb.wCompNo = @sCompNo
							AND eebgb.wSessionID = @sSessionID
						) = 0
					BEGIN
						INSERT INTO telb.eEasyBetGameBal
								( wCompNo ,
									wSessionID ,
									wCapital ,
									wWinLoss ,
									wCredit ,
									wNRefCapital ,
									wNRefWinLoss ,
									wNRefCredit ,
									wFundOutCapital ,
									wFundOutWinLoss
								)
						VALUES  ( @sCompNo , -- wCompNo - int
								  @sSessionID , -- wSessionID - bigint
								  CASE WHEN (@sTranType = 'GRR') THEN @sTranAmt ELSE 0 END, -- wCapital - numeric
								  CASE WHEN (@sTranType = 'BH') THEN @sTranAmt ELSE 0 END, -- wWinLoss - numeric
								  @sBalAmt , -- wCredit - numeric0
								  CASE WHEN (@sTranType = 'GRN') THEN @sNRefTranAmt ELSE 0 END, -- wNRefCapital - numeric
								  CASE WHEN (@sTranType = 'BH') THEN @sNRefTranAmt ELSE 0 END, -- wNRefWinLoss - numeric
								  @sNRefBalAmt , -- wNRefCredit - numeric
								  0 , -- wFundOutCapital - numeric
								  0  -- wFundOutWinLoss - numeric
								)
					END 
					ELSE
					BEGIN
						UPDATE eebgb
						SET 
							eebgb.wCapital = eebgb.wCapital + CASE WHEN (@sTranType = 'GRR') THEN @sTranAmt ELSE 0 END,
							eebgb.wWinLoss = eebgb.wWinLoss + CASE WHEN (@sTranType = 'BH') THEN @sTranAmt ELSE 0 END,
							eebgb.wCredit = eebgb.wCredit + @sTranAmt,
							eebgb.wNRefCapital = eebgb.wNRefCapital + CASE WHEN (@sTranType = 'GRN') THEN @sNRefTranAmt ELSE 0 END,
							eebgb.wNRefWinLoss = eebgb.wNRefWinLoss + CASE WHEN (@sTranType = 'BH') THEN @sNRefTranAmt ELSE 0 END,
							eebgb.wNRefCredit = eebgb.wNRefCredit + @sNRefTranAmt
						FROM telb.eEasyBetGameBal eebgb
						WHERE eebgb.wCompNo = @sCompNo
							AND eebgb.wSessionID = @sSessionID
					END
					--------- End Insert / Update eEasyBetGameBal ------------------------------

					FETCH NEXT FROM @merge_cursor INTO 
						@sCompNo,
						@sCageCodeIn,
						@sSessionID,
						@sTranType,
						@sTranDateTime,
						@sBetAmt,
						@sBetResult,
						@sWinlossAmt,
						@sTranAmt,
						@sBalBfAmt,
						@sBalAmt,
						@sNRefTranAmt,
						@sNRefBalBfAmt,
						@sNRefBalAmt,
						@sStatus,
						@sUpdBy,
						@sImportRid,
						@sSeqNo
				END
				
				CLOSE @merge_cursor 
				DEALLOCATE @merge_cursor 

			END

			IF @sBeginTranCount = 0
				AND @@trancount > 0
			BEGIN
				COMMIT
			END
		
		END
	END TRY
	BEGIN CATCH
		DECLARE @sErrorNum INT,
			@sCatchErrorMessage NVARCHAR(4000),
			@xstate INT,
			@sProcedureName VARCHAR(100),
			@sRtnCodeLog INT,
			@sErrMessageLog NVARCHAR(4000)

		SELECT @sErrorNum = ERROR_NUMBER(),
			@sCatchErrorMessage = ERROR_MESSAGE(),
			@xstate = XACT_STATE(),
			@sProcedureName = OBJECT_NAME(@@PROCID)

		IF ISNULL(@pErrCode, 0) = 0
		BEGIN
			SET @pErrCode = 999;
		END

		SET @pErrMsg = CONCAT (
				@pErrMsg,
				CHAR(10),
				'(',
				@sErrorNum,
				') ',
				@sCatchErrorMessage
				);

		IF @sBeginTranCount = 0
			AND (
				@xstate = 1
				OR @xstate = - 1
				)
		BEGIN
			-- transaction created within this sp
			ROLLBACK;
		END

		-- Write Log
		EXEC spa.WriteErrorLog 10,
			10,
			@sProcedureName,
			@pErrMsg,
			@sRtnCodeLog OUTPUT,
			@sErrMessageLog OUTPUT
	END CATCH
END
GO
