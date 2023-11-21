SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetPitShiftSumPeriod]
	@pCompNo		INT,
	@pCageCodeIn	VARCHAR(14),
	@pSetShiftSum	CHAR(1), -- Y - 圍數進行中  / S - 停止圍數  / N - 沒有進行圍數
	@pUpdBy			BIGINT,	
	@pTestMode		INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;	

	DECLARE	
		@sShift					XML,		
		@sCurEndDate			DATETIME2(7) = dbo.fnShiftCurrEndDT(),		
		@sBeginTranCount		INT = 0,
		@sRecType				VARCHAR(20)
		
    
	SET @sBeginTranCount = @@trancount;	

	BEGIN TRY
	-- Try to make the transaction scope as small as possible to reduce locking
		IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END

		--SELECT * FROM #sShiftList ssl
		SET @sShift = ''
		SELECT @sShift = (
			SELECT 
				ps.CompNo,
				ps.CageCodeIn,
				ps.PitDate,
				ps.StartDT,
				ps.EndDT,
				@pUpdBy AS UpdBy,
				ps.UpdDT,
				@pSetShiftSum AS IsShiftSumPeriod,
				'U' AS RecordState
			FROM dbo.PitShift ps
			WHERE 
				ps.CompNo = @pCompNo
				AND ps.CageCodeIn = @pCageCodeIn
				AND ps.EndDT = @sCurEndDate
			FOR XML RAW('Record'),
			ROOT('DataSet')
			);

		EXEC spa.SetPitShift @sShift, @pCompNo, @pTestMode, '', @pErrCode OUTPUT, @pErrMsg OUTPUT
	 
		IF @pErrCode > 0 BEGIN
			SET @pErrCode = 1;
			RAISERROR (@pErrMsg, 16, 1);
		END

		IF (@pSetShiftSum <> 'N') BEGIN
			SET @sRecType = 'SHIFTSUM_' + (CASE WHEN @pSetShiftSum = 'Y' THEN 'ST' ELSE 'ED' END)

			EXEC spa.SetPitNotificationMsg @pCompNo = @pCompNo,          -- int
			                               @pCageCodeIn = @pCageCodeIn,  -- varchar(14)
			                               @pRecType = @sRecType,        -- varchar(30)
			                               @pFollowBy = 0,               -- bigint
			                               @pTableAmt = 0,				 -- numeric(18, 4)
			                               @pRecStatus = '',             -- char(1)
			                               @pReferRID = 0,               -- bigint
			                               @pTestMode = @pTestMode,      -- int
			                               @pErrCode = @pErrCode OUTPUT, -- int
			                               @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)


			IF @pErrCode > 0 BEGIN
				SET @pErrCode = 1;
				RAISERROR (@pErrMsg, 16, 1);
			END			
		END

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
  		EXEC spa.WriteErrorLog @pCompNo, @pCompNo, 'DB', 'ERROR', @sProcedureName, @sErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END
		ELSE
				THROW
    END CATCH

END
GO
