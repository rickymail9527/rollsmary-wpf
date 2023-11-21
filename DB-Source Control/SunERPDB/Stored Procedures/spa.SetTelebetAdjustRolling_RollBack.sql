SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetTelebetAdjustRolling_RollBack] (
	/*
	版面：電投--> 電投調整

	EXEC spa.SetTelebetAdjustRolling_RollBack 
			@pAdjRollRID = 21,
			@pMainCompNo = 33,
			@pTestMode = 0,
			@pErrCode = 0,
			@pErrMsg = ''
			

	*/

	@pAdjRollRID		BIGINT,
	@pMainCompNo		INT,
	@pTestMode			INT = 0,
	@pUpdBy				BIGINT = 1000000000,
    @pErrCode			INT = 0 OUTPUT,
    @pErrMsg			NVARCHAR(200) OUTPUT


)
AS
BEGIN
	DECLARE @sBeginTranCount INT = 0

	DECLARE @sRollTranRID BIGINT = 0
	DECLARE @sRollTranDtlRID BIGINT = 0
	DECLARE @sRollTranDtlRatioRID BIGINT = 0
	DECLARE @sCompNo BIGINT = 0
	DECLARE @sNow DATETIME2(7) = dbo.fnUTC8Now()
	DECLARE @sRollTranRolling  INT = 0

	DECLARE @sAdjRollRID  INT = @pAdjRollRID
	DECLARE @sUpdBy BIGINT = @pUpdBy

	DECLARE @sTempReferRID BIGINT = 0
	DECLARE @sTempRTDtlRatioRID BIGINT = 0

	------------------------------------------------------------------------------------------------------------------
	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

	DECLARE @sResult AS TABLE (
		RowID BIGINT,
		Admission BIGINT,
		RollTranRid BIGINT
	)

		/* For DBML
	SELECT RowID,
           Admission,
           RollTranRid	
	FROM @sResult 
	RETURN;
		--*/


	BEGIN TRY	       
		IF @sBeginTranCount = 0
			BEGIN
				BEGIN TRAN;
			END;

			------------------------------------------------------------------------------------------------------------------

			SELECT @sRollTranRID = tar.wRollTranRID ,
					@sCompNo = tar.wCompNo
			FROM SUNERP.dbo.TelebetAdjustRolling tar
			WHERE RowID = @sAdjRollRID

			------------------------------------------------------------------------------------------------------------------
			EXEC RollsMary.spa.GetRowID @pCompNo = @sCompNo,                    -- int
										@pTableName = 'eRollTranDtl',                -- varchar(50)
										@pReturnRID = @sRollTranDtlRID OUTPUT -- bigint

			EXEC RollsMary.spa.GetRowID_Mut @pCompNo = @sCompNo,                     -- int
											@pTableName = 'eRollTranDtlRatio',                 -- varchar(50)
											@pRecNum = 5,                     -- bigint
											@pReturnRID = @sRollTranDtlRatioRID OUTPUT -- bigint

			SET @sRollTranDtlRatioRID -= 4

			------------------------------------------------------------------------------------------------------------------

			-- (Start) Insert Rollback Record to eRollTranDtl
			INSERT INTO RollsMary.dbo.eRollTranDtl
			(
				RowID,
				wCompNo,
				wCageCodeIn,
				wTranNo,
				wSeqNo,
				wDate,
				wShift,
				wPeriodCodeIn,
				wRollDateTime,
				wCashType,
				wRolling,
				wDailyBal,
				wMthBal,
				wRemark,
				wSetType,
				wUpdBy,
				wUpdDt,
				wPrtPage,
				wPrtRow,
				wRollTranBal,
				wIOURefNo,
				wSettleInstantTranNo,
				wYear,
				wMonth,
				wAgentCodeIn,
				wCageDailyBal,
				wCageMthBal,
				wCurrCode,
				wFxRate,
				wIsMthInterestRoll,
				wIsLocalCapital,
				wAuthBy,
				wFxRateChip,
				wRollingHKD,
				wTelbSessionID,
				wRollSource,
				wGuid,
				wArchive,
				wSettleCurrCode,
				wSettleInstantRefNo
			)
			SELECT 
				@sRollTranDtlRID,
				wCompNo,
				wCageCodeIn,
				CAST(@sRollTranRID AS VARCHAR(14)),
				2,
				wDate,
				wShift,
				wPeriodCodeIn,
				@sNow,
				wCashType,
				-wRolling,
				-wDailyBal,
				-wMthBal,
				N'系統人員取消退回投注錯誤之轉碼',
				wSetType,
				@sUpdBy,
				@sNow,
				wPrtPage,
				wPrtRow,
				-wRollTranBal,
				wIOURefNo,
				wSettleInstantTranNo,
				wYear,
				wMonth,
				wAgentCodeIn,
				-wCageDailyBal,
				-wCageMthBal,
				wCurrCode,
				wFxRate,
				wIsMthInterestRoll,
				wIsLocalCapital,
				wAuthBy,
				wFxRateChip,
				-wRollingHKD,
				wTelbSessionID,
				wRollSource,
				wGuid,
				wArchive,
				wSettleCurrCode,
				wSettleInstantRefNo
			FROM RollsMary.dbo.eRollTranDtl
			WHERE wTranNo = @sRollTranRID
			-- (End) Insert Rollback Record to eRollTranDtl

			-- (Start) Insert Rollback Record to eRollTranDtlRatio

			-- Get ReferRID From eRollTranDtl
			SET @sTempReferRID = (SELECT TOP 1 RowID FROM RollsMary.dbo.eRollTranDtl WHERE wTranNo = @sRollTranRID AND wSeqNo = '1')

			-- Get RowID From eRollTranDtlRatio
			SET @sTempRTDtlRatioRID = (SELECT TOP 1 RowID FROM RollsMary.dbo.eRollTranDtlRatio WHERE wReferRID = @sTempReferRID AND wRollTypeCode = 'C')
		

			insert INTO RollsMary.dbo.eRollTranDtlRatio
			(
				RowID,
				wReferRID,
				wRollTypeCode,
				wRollInput,
				wRollRatio,
				wRatio,
				wUpdBy,
				wUpdDt,
				wArchive
			)
			SELECT 
				@sRollTranDtlRatioRID,
				@sRollTranDtlRID,
				wRollTypeCode,
				-wRollInput,
				-wRollRatio,
				wRatio,
				@sUpdBy,
				@sNow,
				wArchive
			FROM RollsMary.dbo.eRollTranDtlRatio
			WHERE RowID = @sTempRTDtlRatioRID

			INSERT INTO RollsMary.dbo.eRollTranDtlRatio
			(
				RowID,
				wReferRID,
				wRollTypeCode,
				wRollInput,
				wRollRatio,
				wRatio,
				wUpdBy,
				wUpdDt,
				wArchive
			)
			VALUES
			(   
				@sRollTranDtlRatioRID + 1,    -- RowID - bigint
				@sRollTranDtlRID,             -- wReferRID - bigint
				'CI',						  -- wRollTypeCode - varchar(5)
				0,							  -- wRollInput - numeric(18, 4)
				0,							  -- wRollRatio - numeric(18, 4)
				0,							  -- wRatio - numeric(18, 4)
				@sUpdBy,					  -- wUpdBy - bigint
				@sNow,						  -- wUpdDt - datetime2(7)
				''							  -- wArchive - varchar(1)
			),
			(   
				@sRollTranDtlRatioRID + 2,
				@sRollTranDtlRID,
				'I',
				0,
				0,
				0,
				@sUpdBy,
				@sNow,
				''
			),
			(   
				@sRollTranDtlRatioRID + 3,
				@sRollTranDtlRID,
				'MI',
				0,
				0,
				0,
				@sUpdBy,
				@sNow,
				''
			),
			(   
				@sRollTranDtlRatioRID + 4,
				@sRollTranDtlRID,
				'S',
				0,
				0,
				0,
				@sUpdBy,
				@sNow,
				''
			)
			-- (End) Insert Rollback Record to eRollTranDtlRatio


			-- (Start) Update Rollback Record to eRollTran
			SET @sRollTranRolling = (SELECT SUM(wRolling) FROM RollsMary.[dbo].[eRollTranDtl] WHERE wTranNo='33000000033293')

			UPDATE RollsMary.dbo.eRollTran
			SET wRolling = @sRollTranRolling,
				wUpdDt = @sNow
			WHERE RowID = @sRollTranRID;
			-- (End) Insert Rollback Record to eRollTran


			-- (Start) Update Adjust Rolling Table Status
			UPDATE SUNERP.dbo.TelebetAdjustRolling SET wStatus = 'R' WHERE RowID = @sAdjRollRID;
			-- (End) Update Adjust Rolling Table Status

			SELECT RowID,
				   Admission,
				   RollTranRid 
			FROM @sResult


		IF @sBeginTranCount = 0
			AND @@trancount > 0
        BEGIN
            IF @pTestMode = 1
				ROLLBACK;
			ELSE
				COMMIT;
        END;
		
	END TRY
    BEGIN CATCH
        DECLARE @sErrorNum INT ,
            @sCatchErrorMessage NVARCHAR(4000) ,
            @xstate INT ,
            @sProcedureName VARCHAR(100) ,
            @sRtnCodeLog INT ,
            @sErrMessageLog NVARCHAR(4000);
        
        SET @sErrorNum = ERROR_NUMBER();
		SET @pErrCode = ERROR_NUMBER();
        SET @sCatchErrorMessage = ERROR_MESSAGE();
        SET @xstate = XACT_STATE();
        SET @sProcedureName = OBJECT_NAME(@@PROCID);
		
        IF ISNULL(@pErrCode, 0) = 0
            BEGIN
                SET @pErrCode = 70001;
            END;

        SET @pErrMsg = CONCAT('(', @sErrorNum, ') ', @sCatchErrorMessage, '@sRollTranDtlRID=',@sRollTranDtlRID);

        IF @sBeginTranCount = 0 BEGIN
			IF @xstate <> 0
            ROLLBACK;
			        
        -- Write Log
  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
			
		END
		ELSE
				THROW          			
                              
    END CATCH;

END
GO
