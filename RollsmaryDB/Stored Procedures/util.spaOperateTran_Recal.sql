SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[spaOperateTran_Recal]
	/*
		Declare @sRtnCode int, @sErrMessage nvarchar(2000)
		exec util.spaOperateTran_Recal 850, 'N', @sRtnCode output , @sErrMessage output
		Select @sRtnCode, @sErrMessage
	*/
	@pOperateRID bigint,
	@pIsProcess varchar(1),
    @pRtnCode int output,
	@pErrMessage nvarchar(2000) output
AS 
BEGIN
	SET NOCOUNT ON 
	SET XACT_ABORT ON  
	----------------------------------------------------------------------------------------
	BEGIN TRY
		-- UPDATE HEADER --------------------------------------------------------------------------------------------
		/*
		SELECT 
			TOP 1
			@sOperateTranSPIOURefNo = iou.wSPIOURefNo 
		FROM 
			eRollTranDtl rtd WITH (NOLOCK)
		INNER JOIN
			#sOperateTranDtl tmp ON rtd.wTranNo = tmp.wRollTranNo
		INNER JOIN
			eIOUTran iou WITH (NOLOCK) ON rtd.wIOURefNo = iou.wRefNo
		WHERE 
			rtd.wSetType = 'KEY'
		AND 
			RIGHT(iou.wTranType,1) = 'O' AND ISNULL(iou.wSPIOURefNo, '') != ''

		IF ISNULL(@sOperateTranSPIOURefNo, '') = '' BEGIN
			SELECT @sOperateTranSPIOURefNo = wSPIOURefNo FROM #sOperateTranDtl;
		END		
		*/
		--------------------------------
		IF (@pIsProcess = 'N') BEGIN
			SELECT
				wOperateTranRID, wLastSeqNo,
				-- 最後一場的本金
				wCapitalHKD = CAST(SUM(CASE WHEN wSeqNo = wLastSeqNo THEN wCapital ELSE 0 END * dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv)) AS NUMERIC(18, 0)),
				wRollingHKD = CAST(SUM(wRolling * dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv)) AS NUMERIC(18, 0)),
				wWinLossHKD = CAST(SUM(wWinLoss * dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv)) AS NUMERIC(18, 0)),
				-- 第一場的來貨人
				wIntroducer = MAX(CASE WHEN wSeqNo = 1 THEN wIntroducer ELSE '0' END),
				wMutiplyPercentage = MAX(CASE WHEN wSeqNo = 1 THEN wMutiplyPercentage ELSE '0' END)
			FROM
				vwOperateTranDtl otd
			WHERE
				wOperateTranRID = @pOperateRID
			AND
				otd.wStatusOperate NOT IN ('9')
			GROUP BY
				wOperateTranRID, wLastSeqNo
		END
		ELSE BEGIN
			;WITH cteUpdateHeader AS (
				SELECT
					wOperateTranRID, wLastSeqNo,
					-- 最後一場的本金
					wCapitalHKD = CAST(SUM(CASE WHEN wSeqNo = wLastSeqNo THEN wCapital ELSE 0 END * dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv)) AS NUMERIC(18, 0)),
					wRollingHKD = CAST(SUM(wRolling * dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv)) AS NUMERIC(18, 0)),
					wWinLossHKD = CAST(SUM(wWinLoss * dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv)) AS NUMERIC(18, 0)),
					-- 第一場的來貨人
					wIntroducer = MAX(CASE WHEN wSeqNo = 1 THEN wIntroducer ELSE '0' END),
					wMutiplyPercentage = MAX(CASE WHEN wSeqNo = 1 THEN wMutiplyPercentage ELSE '0' END)
				FROM
					vwOperateTranDtl otd
				WHERE
					wOperateTranRID = @pOperateRID
				AND
					otd.wStatusOperate NOT IN ('9')
				GROUP BY
					wOperateTranRID, wLastSeqNo
			)		
			UPDATE
				ot
			SET
				wCapitalHKD = ISNULL(otd.wCapitalHKD, 0),
				wRollingHKD = ISNULL(otd.wRollingHKD, 0),
				wWinLossHKD = ISNULL(otd.wWinLossHKD, 0),
				wIntroducer = otd.wIntroducer,
				--wRefNo = ISNULL(@sOperateTranRefNo, ''),
				--wSPIOURefNo = ISNULL(@sOperateTranSPIOURefNo, ''),
				wMutiplyPercentage = ISNULL(otd.wMutiplyPercentage, 0),
				--wStatus = CASE 
				--			WHEN @sDtlStatusOperate = '1' OR (@sDtlStatusOperate ='6' AND @sDtlStatusPlace='2') OR @sDtlStatusOperate = '9' THEN '1' 
				--			WHEN @sDtlStatusOperate BETWEEN 2 AND 5 THEN '2'
				--			WHEN @sDtlStatusOperate = 10 THEN '3'
				--			WHEN @sDtlStatusOperate = 11 THEN '4' END,
				wLastSeqNo = ISNULL(otd.wLastSeqNo, 0)
			FROM
				eOperateTran ot
			LEFT JOIN
				cteUpdateHeader otd ON ot.RowID = otd.wOperateTranRID
			WHERE
				ot.RowID = @pOperateRID
		END
		-- END UPDATE HEADER ----------------------------------------------------------------------------------------
				
		set @pRtnCode = 0
		set @pErrMessage = 'OK'
		RETURN 0        
	END TRY

	BEGIN CATCH		
		set @pRtnCode = -1
		set @pErrMessage = ERROR_MESSAGE();

		RETURN -1
	END CATCH
END




GO
