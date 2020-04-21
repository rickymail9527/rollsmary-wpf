SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [telb].[SCMv3_ActionCloneBPlayInfo] (
/*
	
*/
	@pBPlayRefNo VARCHAR(30),
	@pErrCode INT = 0 OUTPUT,
	@pErrMsg NVARCHAR(200) OUTPUT

	/*
	DECLARE @pErrCode INT,
	        @pErrMsg NVARCHAR(200);
	EXEC [telb].[SCMv3_ActionSetPitTran] @pMainCompNo = 10,             -- int
	                                            @pAdmissionID = 3146,            -- bigint
	                                            @pPitDate = '2018-11-09',     -- date
	                                            @pNonceToken = '',            -- varchar(64)
	                                            @pErrCode = @pErrCode OUTPUT, -- int
	                                            @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
	
	SELECT @pErrCode, @pErrMsg
	*/
	)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @sBeginTranCount INT = 0,
		@sAdmissionID BIGINT,
		@sTmpBPlayRefNo VARCHAR(30),
		@sCapitalAmt NUMERIC(18,4),
		@sRollingAmt NUMERIC(18,4),
		@sWinLossAmt NUMERIC(18,4),
		@sCompNo int,
		@sCageCodeIn VARCHAR(14),
		@sRunIndex INT = 1,
		@sRunCnt INT = 0
	
	DECLARE @sBPlayTranRID BIGINT;
	DECLARE @sBPlayTranDtlRID BIGINT;

	DECLARE @sBPlayTranRID_Org BIGINT;
	DECLARE @sBPlayTranDtlRID_Org BIGINT;

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

	IF (
		SELECT COUNT(1) 
		FROM SUNERP.dbo.TelebetTranPlayTypeInfo ttpti
		WHERE ttpti.PlayType = 'BPLAY'
			AND ttpti.RefNo = @pBPlayRefNo
	) > 0
	BEGIN
		BEGIN TRY	 
			DELETE sbp
			--SELECT * 
			FROM eSCMv3_BPlayTran sbp
			WHERE sbp.wRefBPlayNo = @pBPlayRefNo
		         	
			DELETE sbpd
			--SELECT * 
			FROM eSCMv3_BPlayTranDtl sbpd
			WHERE sbpd.wRefBPlayNo = @pBPlayRefNo

			DELETE sbta
			--SELECT * 
			FROM eSCMv3_BPlayTranAgent sbta
			WHERE sbta.wRefBPlayNo = @pBPlayRefNo

			DELETE sbtcrh
			--SELECT * 
			FROM eSCMv3_BPlayTranCommRateHistory sbtcrh
			WHERE sbtcrh.wRefBPlayNo = @pBPlayRefNo

			IF @sBeginTranCount = 0
			BEGIN
				BEGIN TRAN;
			END;

			SELECT @sBPlayTranRID_Org = ebpt.RowID 
			FROM dbo.eBPlayTran ebpt
			WHERE ebpt.wRefNo = @pBPlayRefNo

			SELECT @sBPlayTranDtlRID_Org = ebptd.RowID 
			FROM dbo.eBPlayTranDtl ebptd
			WHERE ebptd.wBPlayTranRID = @sBPlayTranRID_Org

			SELECT @sAdmissionID = ttpti.AdmissionID
			FROM SUNERP.dbo.TelebetTranPlayTypeInfo ttpti
			WHERE ttpti.PlayType = 'BPLAY'
				AND ttpti.RefNo = @pBPlayRefNo

			SELECT ROW_NUMBER() OVER (ORDER BY ttco.CompNo) AS RunID,
				ttco.CompNo,
                ttco.CageCodeIn,
                ttco.AdmissionID,
                ttco.FundInAmt,
                ttco.WinLoss,
                ttco.WithdrawalCapital,
                ttco.WithdrawalWin,
                ttco.Tips
			INTO #sTelebetTranCheckOut
			FROM SUNERP.dbo.TelebetTranCheckOut ttco
			INNER JOIN SUNERP.dbo.TelebetTran tt
				ON tt.AdmissionID = ttco.AdmissionID
			WHERE ttco.AdmissionID = @sAdmissionID
				
			SELECT @sRunIndex = 1 , @sRunCnt = COUNT(*) FROM #sTelebetTranCheckOut sttco

			WHILE @sRunIndex <= @sRunCnt 
			BEGIN
				SET @sTmpBPlayRefNo = @pBPlayRefNo+'_T'+CAST(@sRunIndex AS VARCHAR(3))
				
				SELECT 
					@sCapitalAmt = sttco.FundInAmt,
					@sWinLossAmt = sttco.WinLoss,
					@sCompNo = sttco.CompNo,
					@sCageCodeIn = sttco.CageCodeIn
				FROM #sTelebetTranCheckOut sttco
				WHERE RunID = @sRunIndex

				SELECT @sRollingAmt = SUM(ttds.Rolling)
				FROM SUNERP.dbo.TelebetTranDailySettlement ttds
				WHERE ttds.AdmissionID = @sAdmissionID
					AND ttds.CompNo = @sCompNo
					AND ttds.CageCodeIn = @sCageCodeIn

				EXEC spa.GetRowID @pCompNo = 10,                    -- int
								  @pTableName = 'eSCMv3_BPlayTran',                -- varchar(50)
								  @pReturnRID = @sBPlayTranRID OUTPUT -- bigint
			
				EXEC spa.GetRowID @pCompNo = 10,                    -- int
								  @pTableName = 'eSCMv3_BPlayTranDtl',                -- varchar(50)
								  @pReturnRID = @sBPlayTranDtlRID OUTPUT -- bigint
				

				INSERT INTO dbo.eSCMv3_BPlayTran
				(
					RowID,
				    wCompNo,
				    wCageCodeIn,
				    wCurDateTime,
				    wDate,
				    wShift,
				    wPeriodCodeIn,
				    wRefBPlayNo,
				    wRefNo,
				    wSPIOURefNo,
				    wAgentCodeIn,
				    wCustomerRID,
				    wCustCName,
				    wBPlayType,
				    wStatus,
				    wStatusSMS,
				    wCurrCode,
				    wCapital,
				    wRolling,
				    wWinLoss,
				    wStartDate,
				    wEndDate,
				    wLastSeqNo,
				    wUpdBy,
				    wUpdDt,
				    wCountryCode,
				    wCustExtID,
				    wCustExtName,
				    wCompCommRate,
				    wCompDrinkRate,
				    wCompDiscountRebateRate,
				    wCapLimit,
				    wGuarantor,
				    wExchangeStatus,
				    wCapLimitAmt,
				    wForeignType,
				    wForeignCommRate,
				    wIsSecretPlay,
				    wIsMaxIOU,
				    wStoreLocal,
				    wLocalFxRate,
				    wLocalFxRateDiff,
				    wMaxIOUHoldAmt,
				    wIsStoreLocal,
				    wTelbSessionID,
				    wTelebetRid,
				    wTelebetSessionID,
				    wExchangeCurrCode,
				    wIOURtnDigit,
				    wRollSource,
				    wIsDiffRate,
				    wRateType,
				    wSourceCurrCode,
				    wRewardCommRate,
				    wGuid
				)
				SELECT @sBPlayTranRID,
                       @sCompNo,
                       @sCageCodeIn,
                       ebpt.wCurDateTime,
                       ebpt.wDate,
                       ebpt.wShift,
                       ebpt.wPeriodCodeIn,
					   @pBPlayRefNo,
                       @sTmpBPlayRefNo,
                       ebpt.wSPIOURefNo,
                       ebpt.wAgentCodeIn,
                       ebpt.wCustomerRID,
                       ebpt.wCustCName,
                       ebpt.wBPlayType,
                       ebpt.wStatus,
                       ebpt.wStatusSMS,
                       ebpt.wCurrCode,
                       @sCapitalAmt,
                       @sRollingAmt,
                       @sWinLossAmt,
                       ebpt.wStartDate,
                       ebpt.wEndDate,
                       ebpt.wLastSeqNo,
                       ebpt.wUpdBy,
                       ebpt.wUpdDt,
                       ebpt.wCountryCode,
                       ebpt.wCustExtID,
                       ebpt.wCustExtName,
                       ebpt.wCompCommRate,
                       ebpt.wCompDrinkRate,
                       ebpt.wCompDiscountRebateRate,
                       ebpt.wCapLimit,
                       ebpt.wGuarantor,
                       ebpt.wExchangeStatus,
                       ebpt.wCapLimitAmt,
                       ebpt.wForeignType,
                       ebpt.wForeignCommRate,
                       ebpt.wIsSecretPlay,
                       ebpt.wIsMaxIOU,
                       ebpt.wStoreLocal,
                       ebpt.wLocalFxRate,
                       ebpt.wLocalFxRateDiff,
                       ebpt.wMaxIOUHoldAmt,
                       ebpt.wIsStoreLocal,
                       ebpt.wTelbSessionID,
                       ebpt.wTelebetRid,
                       ebpt.wTelebetSessionID,
                       ebpt.wExchangeCurrCode,
                       ebpt.wIOURtnDigit,
                       ebpt.wRollSource,
                       ebpt.wIsDiffRate,
                       ebpt.wRateType,
                       ebpt.wSourceCurrCode,
                       ebpt.wRewardCommRate,
                       ebpt.wGuid 
				FROM dbo.eBPlayTran ebpt
				WHERE ebpt.RowID = @sBPlayTranRID_Org

				INSERT INTO dbo.eSCMv3_BPlayTranDtl
				(
					RowID,
				    wBPlayTranRID,
				    wSeqNo,
				    wCompNo,
				    wCageCodeIn,
				    wCurDateTime,
				    wDate,
				    wShift,
				    wGunterID,
				    wPeriodCodeIn,
				    wGameSite,
				    wGameSiteTax,
				    wAgentCodeIn,
				    wRollTranNo,
				    wCommType,
				    wCommRate,
				    wDrinkRate,
				    wDiscountRebateRate,
				    wTableName,
				    wPlayType,
				    wRemark,
				    wStatusPlace,
				    wStatusBPlay,
				    wStatusSMS,
				    wCapitalType,
				    wCapital,
				    wCapitalTemp,
				    wCapitalTempSMS,
				    wCapitalCurrCode,
				    wCapitalFxRate,
				    wCapitalFxRateDiv,
				    wCustAmount,
				    wCustCurrCode,
				    wCustFxRate,
				    wCustFxRateDiv,
				    wSettleCurrCode,
				    wAmount,
				    wCapitalToCompFxRate,
				    wCapitalToCompFxRateDiv,
				    wCustToCompFxRate,
				    wCustToCompFxRateDiv,
				    wRolling,
				    wWinLoss,
				    wSendAgentSMS,
				    wOpenBalance,
				    wOpenBalanceRemark,
				    wStartBy,
				    wEndBy,
				    wUpdBy,
				    wUpdDt,
				    wGunterLogin,
				    wGunterPassword,
				    wExternalAgentCodeName,
				    wFollowStaff,
				    wCapitalTempRemark,
				    wMainDailySeqNo,
				    wOnTableCapitalAmt,
				    wExpense,
				    wCashOut,
				    wCreditDay,
				    wAirTicketRebate,
				    wCustType,
				    wTableCheckOutAmt,
				    wAgentPaySettle,
				    wChipCode,
				    wAuthBy,
				    wRollAmount,
					wRefBPlayNo
				)
				SELECT @sBPlayTranDtlRID,
                       @sBPlayTranRID,
                       ebptd.wSeqNo,
                       @sCompNo,
                       @sCageCodeIn,
                       ebptd.wCurDateTime,
                       ebptd.wDate,
                       ebptd.wShift,
                       ebptd.wGunterID,
                       ebptd.wPeriodCodeIn,
                       ebptd.wGameSite,
                       ebptd.wGameSiteTax,
                       ebptd.wAgentCodeIn,
                       ebptd.wRollTranNo,
                       ebptd.wCommType,
                       ebptd.wCommRate,
                       ebptd.wDrinkRate,
                       ebptd.wDiscountRebateRate,
                       ebptd.wTableName,
                       ebptd.wPlayType,
                       ebptd.wRemark,
                       ebptd.wStatusPlace,
                       ebptd.wStatusBPlay,
                       ebptd.wStatusSMS,
                       ebptd.wCapitalType,
                       ebptd.wCapital,
                       ebptd.wCapitalTemp,
                       ebptd.wCapitalTempSMS,
                       ebptd.wCapitalCurrCode,
                       ebptd.wCapitalFxRate,
                       ebptd.wCapitalFxRateDiv,
                       ebptd.wCustAmount,
                       ebptd.wCustCurrCode,
                       ebptd.wCustFxRate,
                       ebptd.wCustFxRateDiv,
                       ebptd.wSettleCurrCode,
                       ebptd.wAmount,
                       ebptd.wCapitalToCompFxRate,
                       ebptd.wCapitalToCompFxRateDiv,
                       ebptd.wCustToCompFxRate,
                       ebptd.wCustToCompFxRateDiv,
                       ebptd.wRolling,
                       ebptd.wWinLoss,
                       ebptd.wSendAgentSMS,
                       ebptd.wOpenBalance,
                       ebptd.wOpenBalanceRemark,
                       ebptd.wStartBy,
                       ebptd.wEndBy,
                       ebptd.wUpdBy,
                       ebptd.wUpdDt,
                       ebptd.wGunterLogin,
                       ebptd.wGunterPassword,
                       ebptd.wExternalAgentCodeName,
                       ebptd.wFollowStaff,
                       ebptd.wCapitalTempRemark,
                       ebptd.wMainDailySeqNo,
                       ebptd.wOnTableCapitalAmt,
                       ebptd.wExpense,
                       ebptd.wCashOut,
                       ebptd.wCreditDay,
                       ebptd.wAirTicketRebate,
                       ebptd.wCustType,
                       ebptd.wTableCheckOutAmt,
                       ebptd.wAgentPaySettle,
                       ebptd.wChipCode,
                       ebptd.wAuthBy,
                       ebptd.wRollAmount ,
					   @pBPlayRefNo 
				FROM dbo.eBPlayTranDtl ebptd
				WHERE ebptd.RowID = @sBPlayTranDtlRID_Org
				
				INSERT INTO dbo.eSCMv3_BPlayTranAgent
				(
				    wBPlayTranRID,
				    wAgentCodeIn,
				    wParticipantName,
				    wParticipantType,
				    wRatio,
				    wCommRate,
				    wUpdBy,
				    wUpdDt,
				    wShareRatio,
					wRefBPlayNo
				)
				SELECT
                       @sBPlayTranRID,
                       bpa.wAgentCodeIn,
                       bpa.wParticipantName,
                       bpa.wParticipantType,
                       bpa.wRatio,
                       bpa.wCommRate,
                       bpa.wUpdBy,
                       bpa.wUpdDt,
                       bpa.wShareRatio ,
					   @pBPlayRefNo
				FROM dbo.eBPlayTranAgent bpa
				WHERE bpa.wBPlayTranRID = @sBPlayTranRID_Org

				INSERT INTO dbo.eSCMv3_BPlayTranCommRateHistory
				(
				    wRefNo,
				    wCommRateFrom,
				    wCommRateTo,
				    wDrinkRateFrom,
				    wDrinkRateTo,
				    wUpdBy,
				    wUpdDt,
				    wRewardCommRateFrom,
				    wRewardCommRateTo,
					wRefBPlayNo
				)
				SELECT
                       @sTmpBPlayRefNo,
                       bptcrh.wCommRateFrom,
                       bptcrh.wCommRateTo,
                       bptcrh.wDrinkRateFrom,
                       bptcrh.wDrinkRateTo,
                       bptcrh.wUpdBy,
                       bptcrh.wUpdDt,
                       bptcrh.wRewardCommRateFrom,
                       bptcrh.wRewardCommRateTo,
					   @pBPlayRefNo
				FROM dbo.eBPlayTranCommRateHistory bptcrh
				WHERE bptcrh.wRefNo = @pBPlayRefNo

				SET @sRunIndex += 1
			END

			IF @sBeginTranCount = 0
			AND @@trancount > 0
			BEGIN
				COMMIT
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
	IF OBJECT_ID('tempdb..#sTelebetTranCheckOut') IS NOT NULL
	DROP TABLE #sTelebetTranCheckOut
	
END

GO
