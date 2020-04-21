SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

Create PROCEDURE [spa].[SetBPlaySettle_MthComm] (
	@pYearMth VARCHAR(6),
	@pNonceToken VARCHAR(64),
	@pErrCode INT = 0 OUTPUT,
	@pErrMsg NVARCHAR(200) OUTPUT
	)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sBeginTranCount INT = 0

	SET @sBeginTranCount = @@trancount;

	SELECT @pErrCode = 0,
		@pErrMsg = '';

	BEGIN TRY
		IF @sBeginTranCount = 0
		BEGIN
			BEGIN TRAN
		END

		DECLARE @sBCommMap TABLE (wCommLv INT)

		INSERT INTO @sBCommMap
		VALUES (1),
			(2),
			(3),
			(4),
			(5),
			(6),
			(7),
			(8),
			(9),
			(10);

		WITH cteBComm
		AS (
			SELECT *
			FROM dbo.eBPlaySettleItemSet ebpsis
			WHERE (
					ebpsis.wEffectYearMth <= @pYearMth
					AND CASE WHEN ebpsis.wExpireYearMth = '' THEN FORMAT(dbo.fnUTC8Now(), 'yyyyMM') ELSE 
							ebpsis.wExpireYearMth END >= @pYearMth
					)
				AND ebpsis.wStatus = 'C'
				AND (
					ebpsis.wCommRate01 > 0
					OR ebpsis.wCommRate02 > 0
					OR ebpsis.wCommRate03 > 0
					OR ebpsis.wCommRate04 > 0
					OR ebpsis.wCommRate05 > 0
					OR ebpsis.wCommRate06 > 0
					OR ebpsis.wCommRate07 > 0
					OR ebpsis.wCommRate08 > 0
					OR ebpsis.wCommRate09 > 0
					OR ebpsis.wDrinkRate01 > 0
					OR ebpsis.wDrinkRate02 > 0
					OR ebpsis.wDrinkRate03 > 0
					OR ebpsis.wDrinkRate04 > 0
					OR ebpsis.wDrinkRate05 > 0
					OR ebpsis.wDrinkRate06 > 0
					OR ebpsis.wDrinkRate07 > 0
					OR ebpsis.wDrinkRate08 > 0
					OR ebpsis.wDrinkRate09 > 0
					)
			)
		SELECT bc.wCompNo,
			bc.wCageCodeIn,
			bc.wAgentCodeIn,
			bc.wRatio,
			bc.wCurrCode,
			bc.wChipCode,
			bc.wPlayType,
			bc.wCustType,
			bc.wCapitalType,
			CASE 
			WHEN bm.wCommLv = 1 THEN bc.wAgentCodeIn01 
			WHEN bm.wCommLv = 2 THEN bc.wAgentCodeIn02 
			WHEN bm.wCommLv = 3 THEN bc.wAgentCodeIn03 
			WHEN bm.wCommLv = 4 THEN bc.wAgentCodeIn04 
			WHEN bm.wCommLv = 5 THEN bc.wAgentCodeIn05 
			WHEN bm.wCommLv = 6 THEN bc.wAgentCodeIn06 
			WHEN bm.wCommLv = 7 THEN bc.wAgentCodeIn07 
			WHEN bm.wCommLv = 8 THEN bc.wAgentCodeIn08 
			WHEN bm.wCommLv = 9 THEN bc.wAgentCodeIn09 
			WHEN bm.wCommLv = 10 THEN bc.wAgentCodeIn10 END AS wTranAgentCodeIn,
			CASE 
			WHEN bm.wCommLv = 1 THEN bc.wCommRate01 
			WHEN bm.wCommLv = 2 THEN bc.wCommRate02 
			WHEN bm.wCommLv = 3 THEN bc.wCommRate03 
			WHEN bm.wCommLv = 4 THEN bc.wCommRate04 
			WHEN bm.wCommLv = 5 THEN bc.wCommRate05 
			WHEN bm.wCommLv = 6 THEN bc.wCommRate06 
			WHEN bm.wCommLv = 7 THEN bc.wCommRate07 
			WHEN bm.wCommLv = 8 THEN bc.wCommRate08 
			WHEN bm.wCommLv = 9 THEN bc.wCommRate09 
			WHEN bm.wCommLv = 10 THEN bc.wCommRate10 END / 100 AS wCommRate,
			CASE 
			WHEN bm.wCommLv = 1 THEN bc.wDrinkRate01 
			WHEN bm.wCommLv = 2 THEN bc.wDrinkRate02 
			WHEN bm.wCommLv = 3 THEN bc.wDrinkRate03 
			WHEN bm.wCommLv = 4 THEN bc.wDrinkRate04 
			WHEN bm.wCommLv = 5 THEN bc.wDrinkRate05 
			WHEN bm.wCommLv = 6 THEN bc.wDrinkRate06 
			WHEN bm.wCommLv = 7 THEN bc.wDrinkRate07 
			WHEN bm.wCommLv = 8 THEN bc.wDrinkRate08 
			WHEN bm.wCommLv = 9 THEN bc.wDrinkRate09 
			WHEN bm.wCommLv = 10 THEN bc.wDrinkRate10 END / 100 AS wDrinkRate
		INTO #sBPlayComm
		FROM @sBCommMap bm
		INNER JOIN cteBComm bc
			ON 1 = 1
		WHERE (
				bm.wCommLv = 1
				AND (
					bc.wCommRate01 > 0
					OR bc.wDrinkRate01 > 0
					)
				)
			OR (
				bm.wCommLv = 2
				AND (
					bc.wCommRate02 > 0
					OR bc.wDrinkRate02 > 0
					)
				)
			OR (
				bm.wCommLv = 3
				AND (
					bc.wCommRate03 > 0
					OR bc.wDrinkRate03 > 0
					)
				)
			OR (
				bm.wCommLv = 4
				AND (
					bc.wCommRate04 > 0
					OR bc.wDrinkRate04 > 0
					)
				)
			OR (
				bm.wCommLv = 5
				AND (
					bc.wCommRate05 > 0
					OR bc.wDrinkRate05 > 0
					)
				)
			OR (
				bm.wCommLv = 6
				AND (
					bc.wCommRate06 > 0
					OR bc.wDrinkRate06 > 0
					)
				)
			OR (
				bm.wCommLv = 7
				AND (
					bc.wCommRate07 > 0
					OR bc.wDrinkRate07 > 0
					)
				)
			OR (
				bm.wCommLv = 8
				AND (
					bc.wCommRate08 > 0
					OR bc.wDrinkRate08 > 0
					)
				)
			OR (
				bm.wCommLv = 9
				AND (
					bc.wCommRate09 > 0
					OR bc.wDrinkRate09 > 0
					)
				)
			OR (
				bm.wCommLv = 10
				AND (
					bc.wCommRate10 > 0
					OR bc.wDrinkRate10 > 0
					)
				);

		WITH cteSettlePeriod
		AS (
			SELECT *
			FROM dbo.mSettlePeriod msp
			WHERE msp.wYear + msp.wMonth = @pYearMth
			),
		cteBPlayRefNo
		AS (
			SELECT ebpt.RowID,
				ebpt.wRefNo,
				ebpt.wCompNo,
				ebpt.wAgentCodeIn,
				ebpt.wCurrCode,
				ebptd.wChipCode,
				ebptd.wPlayType,
				ebptd.wCustType,
				ebptd.wCapitalType,
				ebptd.wRolling,
				ebptd.wCommRate,
				ebptd.wDrinkRate
			FROM cteSettlePeriod csp
			INNER JOIN dbo.eBPlayTranSettle ebpts
				ON ebpts.wCompNo = csp.wCompNo
					AND ebpts.wCurDateTime >= csp.wStartDateTime
					AND ebpts.wCurDateTime < csp.wEndDateTime
			INNER JOIN dbo.eBPlayTran ebpt
				ON ebpts.wBPlayTranRID = ebpt.RowID
			INNER JOIN dbo.eBPlayTranDtl ebptd
				ON ebptd.wBPlayTranRID = ebpt.RowID
			WHERE ebpt.wIsDiffRate = 'Y'
			GROUP BY ebpt.RowID,
				ebpt.wRefNo,
				ebpt.wCompNo,
				ebpt.wAgentCodeIn,
				ebpt.wCurrCode,
				ebptd.wChipCode,
				ebptd.wPlayType,
				ebptd.wCustType,
				ebptd.wCapitalType,
				ebptd.wRolling,
				ebptd.wCommRate,
				ebptd.wDrinkRate
			),
		cteBPlayTran
		AS (
			SELECT br.*,
				ebpta.wRatio
			FROM cteBPlayRefNo br
			INNER JOIN dbo.eBPlayTranAgent ebpta
				ON ebpta.wAgentCodeIn = br.wAgentCodeIn
					AND ebpta.wBPlayTranRID = br.RowID
			),
		cteBPlayNewComm
		AS (
			SELECT bt.*,
				bc.wTranAgentCodeIn,
				bc.wCommRate AS wCommRate_New,
				bc.wDrinkRate AS wDrinkRate_New
			FROM cteBPlayTran bt
			INNER JOIN #sBPlayComm bc
				ON bt.wCompNo = bc.wCompNo
					AND bt.wAgentCodeIn = bc.wAgentCodeIn
					AND bt.wCurrCode = bc.wCurrCode
					AND bt.wChipCode = bc.wChipCode
					AND bt.wPlayType = bc.wPlayType
					AND bt.wCustType = bc.wCustType
					AND bt.wCapitalType = bc.wCapitalType
			)
		SELECT ROW_NUMBER() OVER (
				ORDER BY bs.wRefNo
				) AS RunID,
			CASE WHEN bc.wTranAgentCodeIn = bs.wBPlayAgentCodeIn THEN 'U' ELSE 'I' END AS RecordState,
			CASE WHEN bc.wTranAgentCodeIn = bs.wBPlayAgentCodeIn THEN bs.RowID ELSE 0 END RowID,
			bs.wRefNo,
			bs.wCompNo,
			bs.wCurDateTime,
			bs.wDate,
			bs.wShift,
			bs.wAgentCodeIn,
			bc.wCommRate_New AS wCommRate,
			bs.wRatio,
			bs.wCapitalCurrCode,
			bc.wRolling * bc.wCommRate_New / 100 AS wCapitalCommission,
			bs.wCapitalDrink,
			bs.wCapitalExpense,
			bs.wCapitalCashOut,
			bs.wCapitalDiscountRebate,
			bc.wRolling * bc.wCommRate_New / 100 AS wCapitalRealWinLoss,
			bs.wCustCurrCode,
			bc.wRolling * bc.wCommRate_New / 100 AS wCustCommission,
			bs.wCustDrink,
			bs.wCustDiscountRebate,
			bc.wRolling * bc.wCommRate_New / 100 wCustRealWinLoss,
			bs.wSettleCurrCode,
			bc.wRolling * bc.wCommRate_New / 100 wSettleCommission,
			bs.wSettleDrink,
			bs.wSettleDiscountRebate,
			bc.wRolling * bc.wCommRate_New / 100 wSettleRealWinLoss,
			bs.wSettleRealWinLossDiff,
			bs.wSettleCommissionDiff,
			bs.wSettleDrinkDiff,
			bs.wSettleExchangeDiff,
			bs.wCommissionHKD,
			bs.wDrinkHKD,
			bs.wRealWinLossHKD,
			bs.wRealWinLossDiffHKD,
			bs.wCommissionDiffHKD,
			bs.wDrinkDiffHKD,
			bs.wExchangeDiffHKD,
			bs.wSettleDateTime,
			bs.wType,
			bs.wUpdBy,
			bs.wUpdDt,
			bs.wBPlayTranRID,
			bs.wTranDate,
			bc.wTranAgentCodeIn AS wBPlayAgentCodeIn,
			bs.wParticipantName,
			bs.wDrinkRate,
			bs.wFxRate,
			bs.wDiscountRebateRate,
			bs.wAirTicketRebate,
			bs.wCapitalAirTicketRebate,
			bs.wCustAirTicketRebate,
			bs.wSettleExpense,
			bs.wSettleCashOut,
			bs.wSettleAirTicketRebate,
			bs.wRemark,
			bs.wCapitalTips,
			bs.wTableCheckOutAmt,
			bs.wDiff,
			bs.wRollTranDtlRID,
			bs.wRollTranYearMth,
			bs.wSettleInstantTranNo
		INTO #sUpdateResult
		FROM cteBPlayNewComm bc
		INNER JOIN dbo.eBPlayTranSettle bs
			ON bc.wRefNo = bs.wRefNo
				AND bc.RowID = bs.wBPlayTranRID
				AND bs.wType = 'MTHCOMM'
				AND ISNULL(bs.wSettleInstantTranNo, '') = ''

		--Del Insert Record
		DELETE ur
		FROM #sUpdateResult ur
		INNER JOIN dbo.eBPlayTranSettle ebs
			ON ur.wRefNo = ebs.wRefNo
				AND ur.wType = ebs.wType
				AND ur.wBPlayAgentCodeIn = ebs.wBPlayAgentCodeIn
		WHERE ur.RecordState = 'I'
			------------------------------------------
			--Recal RunID
			;

		WITH cteReorder
		AS (
			SELECT ROW_NUMBER() OVER (
					ORDER BY RunID
					) AS NewRunID,
				*
			FROM #sUpdateResult
			)
		UPDATE cr
		SET cr.RunID = cr.NewRunID
		FROM cteReorder cr

		------------------------------------------
		DECLARE @sRunIndex INT = 1,
			@sIndexCount INT = 0

		SELECT @sRunIndex = 1,
			@sIndexCount = COUNT(*)
		FROM #sUpdateResult sur

		WHILE (@sRunIndex <= @sIndexCount)
		BEGIN
			--SELECT * FROM #sUpdateResult sur WHERE sur.RunID = @sRunIndex
			IF (
					SELECT sur.RecordState
					FROM #sUpdateResult sur
					WHERE sur.RunID = @sRunIndex
					) = 'I'
			BEGIN
				INSERT INTO dbo.eBPlayTranSettle (
					wRefNo,
					wCompNo,
					wCurDateTime,
					wDate,
					wShift,
					wAgentCodeIn,
					wCommRate,
					wRatio,
					wCapitalCurrCode,
					wCapitalCommission,
					wCapitalDrink,
					wCapitalExpense,
					wCapitalCashOut,
					wCapitalDiscountRebate,
					wCapitalRealWinLoss,
					wCustCurrCode,
					wCustCommission,
					wCustDrink,
					wCustDiscountRebate,
					wCustRealWinLoss,
					wSettleCurrCode,
					wSettleCommission,
					wSettleDrink,
					wSettleDiscountRebate,
					wSettleRealWinLoss,
					wSettleRealWinLossDiff,
					wSettleCommissionDiff,
					wSettleDrinkDiff,
					wSettleExchangeDiff,
					wCommissionHKD,
					wDrinkHKD,
					wRealWinLossHKD,
					wRealWinLossDiffHKD,
					wCommissionDiffHKD,
					wDrinkDiffHKD,
					wExchangeDiffHKD,
					wSettleDateTime,
					wType,
					wUpdBy,
					wUpdDt,
					wBPlayTranRID,
					wTranDate,
					wBPlayAgentCodeIn,
					wParticipantName,
					wDrinkRate,
					wFxRate,
					wDiscountRebateRate,
					wAirTicketRebate,
					wCapitalAirTicketRebate,
					wCustAirTicketRebate,
					wSettleExpense,
					wSettleCashOut,
					wSettleAirTicketRebate,
					wRemark,
					wCapitalTips,
					wTableCheckOutAmt,
					wDiff,
					wRollTranDtlRID,
					wRollTranYearMth,
					wSettleInstantTranNo
					)
				SELECT wRefNo,
					wCompNo,
					wCurDateTime,
					wDate,
					wShift,
					wAgentCodeIn,
					wCommRate,
					wRatio,
					wCapitalCurrCode,
					wCapitalCommission,
					wCapitalDrink,
					wCapitalExpense,
					wCapitalCashOut,
					wCapitalDiscountRebate,
					wCapitalRealWinLoss,
					wCustCurrCode,
					wCustCommission,
					wCustDrink,
					wCustDiscountRebate,
					wCustRealWinLoss,
					wSettleCurrCode,
					wSettleCommission,
					wSettleDrink,
					wSettleDiscountRebate,
					wSettleRealWinLoss,
					wSettleRealWinLossDiff,
					wSettleCommissionDiff,
					wSettleDrinkDiff,
					wSettleExchangeDiff,
					wCommissionHKD,
					wDrinkHKD,
					wRealWinLossHKD,
					wRealWinLossDiffHKD,
					wCommissionDiffHKD,
					wDrinkDiffHKD,
					wExchangeDiffHKD,
					wSettleDateTime,
					wType,
					wUpdBy,
					wUpdDt,
					wBPlayTranRID,
					wTranDate,
					wBPlayAgentCodeIn,
					wParticipantName,
					wDrinkRate,
					wFxRate,
					wDiscountRebateRate,
					wAirTicketRebate,
					wCapitalAirTicketRebate,
					wCustAirTicketRebate,
					wSettleExpense,
					wSettleCashOut,
					wSettleAirTicketRebate,
					wRemark,
					wCapitalTips,
					wTableCheckOutAmt,
					wDiff,
					wRollTranDtlRID,
					wRollTranYearMth,
					wSettleInstantTranNo
				FROM #sUpdateResult sur
				WHERE sur.RunID = @sRunIndex
			END
			ELSE IF (
					SELECT sur.RecordState
					FROM #sUpdateResult sur
					WHERE sur.RunID = @sRunIndex
					) = 'U'
			BEGIN
				UPDATE ebpts
				SET ebpts.wRefNo = sur.wRefNo,
					ebpts.wCompNo = sur.wCompNo,
					ebpts.wCurDateTime = sur.wCurDateTime,
					ebpts.wDate = sur.wDate,
					ebpts.wShift = sur.wShift,
					ebpts.wAgentCodeIn = sur.wAgentCodeIn,
					ebpts.wCommRate = sur.wCommRate,
					ebpts.wRatio = sur.wRatio,
					ebpts.wCapitalCurrCode = sur.wCapitalCurrCode,
					ebpts.wCapitalCommission = sur.wCapitalCommission,
					ebpts.wCapitalDrink = sur.wCapitalDrink,
					ebpts.wCapitalExpense = sur.wCapitalExpense,
					ebpts.wCapitalCashOut = sur.wCapitalCashOut,
					ebpts.wCapitalDiscountRebate = sur.wCapitalDiscountRebate,
					ebpts.wCapitalRealWinLoss = sur.wCapitalRealWinLoss,
					ebpts.wCustCurrCode = sur.wCustCurrCode,
					ebpts.wCustCommission = sur.wCustCommission,
					ebpts.wCustDrink = sur.wCustDrink,
					ebpts.wCustDiscountRebate = sur.wCustDiscountRebate,
					ebpts.wCustRealWinLoss = sur.wCustRealWinLoss,
					ebpts.wSettleCurrCode = sur.wSettleCurrCode,
					ebpts.wSettleCommission = sur.wSettleCommission,
					ebpts.wSettleDrink = sur.wSettleDrink,
					ebpts.wSettleDiscountRebate = sur.wSettleDiscountRebate,
					ebpts.wSettleRealWinLoss = sur.wSettleRealWinLoss,
					ebpts.wSettleRealWinLossDiff = sur.wSettleRealWinLossDiff,
					ebpts.wSettleCommissionDiff = sur.wSettleCommissionDiff,
					ebpts.wSettleDrinkDiff = sur.wSettleDrinkDiff,
					ebpts.wSettleExchangeDiff = sur.wSettleExchangeDiff,
					ebpts.wCommissionHKD = sur.wCommissionHKD,
					ebpts.wDrinkHKD = sur.wDrinkHKD,
					ebpts.wRealWinLossHKD = sur.wRealWinLossHKD,
					ebpts.wRealWinLossDiffHKD = sur.wRealWinLossDiffHKD,
					ebpts.wCommissionDiffHKD = sur.wCommissionDiffHKD,
					ebpts.wDrinkDiffHKD = sur.wDrinkDiffHKD,
					ebpts.wExchangeDiffHKD = sur.wExchangeDiffHKD,
					ebpts.wSettleDateTime = sur.wSettleDateTime,
					ebpts.wType = sur.wType,
					ebpts.wUpdBy = sur.wUpdBy,
					ebpts.wUpdDt = sur.wUpdDt,
					ebpts.wBPlayTranRID = sur.wBPlayTranRID,
					ebpts.wTranDate = sur.wTranDate,
					ebpts.wBPlayAgentCodeIn = sur.wBPlayAgentCodeIn,
					ebpts.wParticipantName = sur.wParticipantName,
					ebpts.wDrinkRate = sur.wDrinkRate,
					ebpts.wFxRate = sur.wFxRate,
					ebpts.wDiscountRebateRate = sur.wDiscountRebateRate,
					ebpts.wAirTicketRebate = sur.wAirTicketRebate,
					ebpts.wCapitalAirTicketRebate = sur.wCapitalAirTicketRebate,
					ebpts.wCustAirTicketRebate = sur.wCustAirTicketRebate,
					ebpts.wSettleExpense = sur.wSettleExpense,
					ebpts.wSettleCashOut = sur.wSettleCashOut,
					ebpts.wSettleAirTicketRebate = sur.wSettleAirTicketRebate,
					ebpts.wRemark = sur.wRemark,
					ebpts.wCapitalTips = sur.wCapitalTips,
					ebpts.wTableCheckOutAmt = sur.wTableCheckOutAmt,
					ebpts.wDiff = sur.wDiff,
					ebpts.wRollTranDtlRID = sur.wRollTranDtlRID,
					ebpts.wRollTranYearMth = sur.wRollTranYearMth,
					ebpts.wSettleInstantTranNo = sur.wSettleInstantTranNo
				FROM dbo.eBPlayTranSettle ebpts
				INNER JOIN #sUpdateResult sur
					ON ebpts.RowID = sur.RowID
						AND sur.RunID = @sRunIndex
			END

			SET @sRunIndex = @sRunIndex + 1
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
		EXEC spa.WriteErrorLog 99,
			99,
			@sProcedureName,
			@pErrMsg,
			@sRtnCodeLog OUTPUT,
			@sErrMessageLog OUTPUT
	END CATCH

	IF object_id('tempdb..#sUpdateResult') is not null
	DROP TABLE #sUpdateResult	
	IF object_id('tempdb..#sBPlayComm') is not null
	DROP TABLE #sBPlayComm
END
GO
