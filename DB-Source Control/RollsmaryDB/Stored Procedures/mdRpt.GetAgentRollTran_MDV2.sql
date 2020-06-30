SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [mdRpt].[GetAgentRollTran_MDV2](
 @pAgentCodeIn VARCHAR(14),
 --@pInDateTimeStart DATETIME2(7),
 --@pInDateTimeEnd DATETIME2(7),
 --@pOutDateTimeStart DATETIME2(7),
 --@pOutDateTimeEnd DATETIME2(7),
 @pDateTimeStart DATETIME2(7),
 @pDateTimeEnd DATETIME2(7)
)
AS
			--SELECT
			--	ert.RowID,
			--	ertd.wAgentCodeIn,
			--	ertd.wCompNo,
			--	ertd.wCageCodeIn,
			--	ert.wInDateTime,
			--	ert.wOutDateTime,
			--	ertd.wCurrCode,
			--	ertd.wTranNo,
			--	SUM(CASE WHEN ertdr.wRollTypeCode = 'C' THEN ertdr.wRollRatio ELSE 0 END) AS wRoll_C,
			--	SUM(CASE WHEN ertdr.wRollTypeCode = 'CI' THEN ertdr.wRollRatio ELSE 0 END) AS wRoll_CI,
			--	SUM(CASE WHEN ertdr.wRollTypeCode = 'I' THEN ertdr.wRollRatio ELSE 0 END) AS wRoll_I,
			--	SUM(CASE WHEN ertdr.wRollTypeCode = 'MI' THEN ertdr.wRollRatio ELSE 0 END) AS wRoll_MI,
			--	SUM(CASE WHEN ertdr.wRollTypeCode = 'S' THEN ertdr.wRollRatio ELSE 0 END) AS wRoll_S,

			--	SUM(CASE WHEN ertdr.wRollTypeCode = 'C' THEN ertdr.wRollRatio * ertd.wFxRate * ertd.wFxRateChip ELSE 0 END) AS wRoll_C_HKD,
			--	SUM(CASE WHEN ertdr.wRollTypeCode = 'CI' THEN ertdr.wRollRatio * ertd.wFxRate * ertd.wFxRateChip ELSE 0 END) AS wRoll_CI_HKD,
			--	SUM(CASE WHEN ertdr.wRollTypeCode = 'I' THEN ertdr.wRollRatio * ertd.wFxRate * ertd.wFxRateChip ELSE 0 END) AS wRoll_I_HKD,
			--	SUM(CASE WHEN ertdr.wRollTypeCode = 'MI' THEN ertdr.wRollRatio * ertd.wFxRate * ertd.wFxRateChip ELSE 0 END) AS wRoll_MI_HKD,
			--	SUM(CASE WHEN ertdr.wRollTypeCode = 'S' THEN ertdr.wRollRatio * ertd.wFxRate * ertd.wFxRateChip ELSE 0 END) AS wRoll_S_HKD,
			--	SUM(ertdr.wRollRatio) AS wRoll_Total,
			--	SUM(ertdr.wRollRatio * ertd.wFxRate * ertd.wFxRateChip) AS wRoll_Total_HKD,
			--	--
			--	SUM(CASE WHEN ertdr.wRollTypeCode = 'C' AND ertd.wSetType = 'KEY' THEN ertdr.wRollRatio ELSE 0 END) AS wRoll_Key_C,
			--	SUM(CASE WHEN ertdr.wRollTypeCode = 'CI' AND ertd.wSetType = 'KEY' THEN ertdr.wRollRatio ELSE 0 END) AS wRoll_Key_CI,
			--	SUM(CASE WHEN ertdr.wRollTypeCode = 'I' AND ertd.wSetType = 'KEY' THEN ertdr.wRollRatio ELSE 0 END) AS wRoll_Key_I,
			--	SUM(CASE WHEN ertdr.wRollTypeCode = 'MI' AND ertd.wSetType = 'KEY' THEN ertdr.wRollRatio ELSE 0 END) AS wRoll_Key_MI,
			--	SUM(CASE WHEN ertdr.wRollTypeCode = 'S' AND ertd.wSetType = 'KEY' THEN ertdr.wRollRatio ELSE 0 END) AS wRoll_Key_S,

			--	SUM(CASE WHEN ertdr.wRollTypeCode = 'C' AND ertd.wSetType = 'KEY' THEN ertdr.wRollRatio * ertd.wFxRate * ertd.wFxRateChip ELSE 0 END) AS wRoll_Key_C_HKD,
			--	SUM(CASE WHEN ertdr.wRollTypeCode = 'CI' AND ertd.wSetType = 'KEY' THEN ertdr.wRollRatio * ertd.wFxRate * ertd.wFxRateChip ELSE 0 END) AS wRoll_Key_CI_HKD,
			--	SUM(CASE WHEN ertdr.wRollTypeCode = 'I' AND ertd.wSetType = 'KEY' THEN ertdr.wRollRatio * ertd.wFxRate * ertd.wFxRateChip ELSE 0 END) AS wRoll_Key_I_HKD,
			--	SUM(CASE WHEN ertdr.wRollTypeCode = 'MI' AND ertd.wSetType = 'KEY' THEN ertdr.wRollRatio * ertd.wFxRate * ertd.wFxRateChip ELSE 0 END) AS wRoll_Key_MI_HKD,
			--	SUM(CASE WHEN ertdr.wRollTypeCode = 'S' AND ertd.wSetType = 'KEY' THEN ertdr.wRollRatio * ertd.wFxRate * ertd.wFxRateChip ELSE 0 END) AS wRoll_Key_S_HKD,
			--	SUM(CASE WHEN ertd.wSetType = 'KEY' THEN ertdr.wRollRatio ELSE 0 END) AS wRoll_Key_Total,
			--	SUM(CASE WHEN ertd.wSetType = 'KEY' THEN ertdr.wRollRatio * ertd.wFxRate * ertd.wFxRateChip ELSE 0 END) AS wRoll_Key_Total_HKD,
			--	--
			--	MAX(ertd.wYear + ertd.wMonth) AS wYearMth,
			--	ert.wShowType,
			--	ert.wTelbSessionID
			--INTO #tmpRollTran
			--FROM dbo.eRollTranDtl ertd
			--INNER JOIN dbo.eRollTranDtlRatio ertdr
			--	ON ertdr.wReferRID = ertd.RowID AND ertdr.wRollRatio <> 0 
			--INNER JOIN dbo.eRollTran ert ON ert.wTranNo = ertd.wTranNo AND ert.wAgentCodeIn = ertd.wAgentCodeIn
			--WHERE 
			--	ISNULL(ertd.wSettleInstantTranNo, '') = '' --AND 
			--	--ISNULL(ert.wTelbSessionID,'') = '' AND
			--	--ert.wShowType NOT IN ('E','BE')
			--	AND (ertd.wAgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn,'0') = '0')
			--	--AND (@pInDateTimeStart IS NULL 
			--	--	OR ert.wInDateTime BETWEEN @pInDateTimeStart AND ISNULL(@pInDateTimeEnd,GETDATE()))
			--	--AND  ((@pOutDateTimeStart IS NULL) OR ert.wOutDateTime BETWEEN @pOutDateTimeStart AND ISNULL(@pOutDateTimeEnd, GETDATE()))
			--	AND ertd.wDate BETWEEN @pDateTimeStart AND @pDateTimeEnd
			--GROUP BY
			--	ert.RowID,ertd.wTranNo,ertd.wAgentCodeIn,ertd.wCompNo,ertd.wCageCodeIn, ertd.wCurrCode,ert.wShowType,ert.wInDateTime,ert.wOutDateTime,ert.wTelbSessionID

        SELECT * INTO #tmpRollTran FROM(
		    SELECT
				ert.RowID,
				ertd.wAgentCodeIn,
				ertd.wCompNo,
				ertd.wCageCodeIn,
				ert.wInDateTime,
				ert.wOutDateTime,
				ertd.wCurrCode,
				ertd.wTranNo,
				SUM(CASE WHEN ertdr.wRollTypeCode = 'C' THEN ertdr.wRollRatio ELSE 0 END) AS wRoll_C,
				SUM(CASE WHEN ertdr.wRollTypeCode = 'CI' THEN ertdr.wRollRatio ELSE 0 END) AS wRoll_CI,
				SUM(CASE WHEN ertdr.wRollTypeCode = 'I' THEN ertdr.wRollRatio ELSE 0 END) AS wRoll_I,
				SUM(CASE WHEN ertdr.wRollTypeCode = 'MI' THEN ertdr.wRollRatio ELSE 0 END) AS wRoll_MI,
				SUM(CASE WHEN ertdr.wRollTypeCode = 'S' THEN ertdr.wRollRatio ELSE 0 END) AS wRoll_S,

				SUM(CASE WHEN ertdr.wRollTypeCode = 'C' THEN ertdr.wRollRatio * ertd.wFxRate * ertd.wFxRateChip ELSE 0 END) AS wRoll_C_HKD,
				SUM(CASE WHEN ertdr.wRollTypeCode = 'CI' THEN ertdr.wRollRatio * ertd.wFxRate * ertd.wFxRateChip ELSE 0 END) AS wRoll_CI_HKD,
				SUM(CASE WHEN ertdr.wRollTypeCode = 'I' THEN ertdr.wRollRatio * ertd.wFxRate * ertd.wFxRateChip ELSE 0 END) AS wRoll_I_HKD,
				SUM(CASE WHEN ertdr.wRollTypeCode = 'MI' THEN ertdr.wRollRatio * ertd.wFxRate * ertd.wFxRateChip ELSE 0 END) AS wRoll_MI_HKD,
				SUM(CASE WHEN ertdr.wRollTypeCode = 'S' THEN ertdr.wRollRatio * ertd.wFxRate * ertd.wFxRateChip ELSE 0 END) AS wRoll_S_HKD,
				SUM(ertdr.wRollRatio) AS wRoll_Total,
				SUM(ertdr.wRollRatio * ertd.wFxRate * ertd.wFxRateChip) AS wRoll_Total_HKD,
				--
				SUM(CASE WHEN ertdr.wRollTypeCode = 'C' AND ertd.wSetType = 'KEY' THEN ertdr.wRollRatio ELSE 0 END) AS wRoll_Key_C,
				SUM(CASE WHEN ertdr.wRollTypeCode = 'CI' AND ertd.wSetType = 'KEY' THEN ertdr.wRollRatio ELSE 0 END) AS wRoll_Key_CI,
				SUM(CASE WHEN ertdr.wRollTypeCode = 'I' AND ertd.wSetType = 'KEY' THEN ertdr.wRollRatio ELSE 0 END) AS wRoll_Key_I,
				SUM(CASE WHEN ertdr.wRollTypeCode = 'MI' AND ertd.wSetType = 'KEY' THEN ertdr.wRollRatio ELSE 0 END) AS wRoll_Key_MI,
				SUM(CASE WHEN ertdr.wRollTypeCode = 'S' AND ertd.wSetType = 'KEY' THEN ertdr.wRollRatio ELSE 0 END) AS wRoll_Key_S,

				SUM(CASE WHEN ertdr.wRollTypeCode = 'C' AND ertd.wSetType = 'KEY' THEN ertdr.wRollRatio * ertd.wFxRate * ertd.wFxRateChip ELSE 0 END) AS wRoll_Key_C_HKD,
				SUM(CASE WHEN ertdr.wRollTypeCode = 'CI' AND ertd.wSetType = 'KEY' THEN ertdr.wRollRatio * ertd.wFxRate * ertd.wFxRateChip ELSE 0 END) AS wRoll_Key_CI_HKD,
				SUM(CASE WHEN ertdr.wRollTypeCode = 'I' AND ertd.wSetType = 'KEY' THEN ertdr.wRollRatio * ertd.wFxRate * ertd.wFxRateChip ELSE 0 END) AS wRoll_Key_I_HKD,
				SUM(CASE WHEN ertdr.wRollTypeCode = 'MI' AND ertd.wSetType = 'KEY' THEN ertdr.wRollRatio * ertd.wFxRate * ertd.wFxRateChip ELSE 0 END) AS wRoll_Key_MI_HKD,
				SUM(CASE WHEN ertdr.wRollTypeCode = 'S' AND ertd.wSetType = 'KEY' THEN ertdr.wRollRatio * ertd.wFxRate * ertd.wFxRateChip ELSE 0 END) AS wRoll_Key_S_HKD,
				SUM(CASE WHEN ertd.wSetType = 'KEY' THEN ertdr.wRollRatio ELSE 0 END) AS wRoll_Key_Total,
				SUM(CASE WHEN ertd.wSetType = 'KEY' THEN ertdr.wRollRatio * ertd.wFxRate * ertd.wFxRateChip ELSE 0 END) AS wRoll_Key_Total_HKD,
				--
				MAX(ertd.wYear + ertd.wMonth) AS wYearMth,
				ert.wShowType,
				ert.wTelbSessionID
			FROM dbo.eRollTranDtl ertd
			INNER JOIN dbo.eRollTranDtlRatio ertdr
				ON ertdr.wReferRID = ertd.RowID AND ertdr.wRollRatio <> 0 
			INNER JOIN dbo.eRollTran ert ON ert.wTranNo = ertd.wTranNo AND ert.wAgentCodeIn = ertd.wAgentCodeIn
			WHERE 
				ISNULL(ertd.wSettleInstantTranNo, '') = '' --AND 
				--ISNULL(ert.wTelbSessionID,'') = '' AND
				--ert.wShowType NOT IN ('E','BE')
				AND (ertd.wAgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn,'0') = '0')
				--AND (@pInDateTimeStart IS NULL 
				--	OR ert.wInDateTime BETWEEN @pInDateTimeStart AND ISNULL(@pInDateTimeEnd,GETDATE()))
				--AND  ((@pOutDateTimeStart IS NULL) OR ert.wOutDateTime BETWEEN @pOutDateTimeStart AND ISNULL(@pOutDateTimeEnd, GETDATE()))
				AND ertd.wDate BETWEEN @pDateTimeStart AND @pDateTimeEnd
			GROUP BY
				ert.RowID,ertd.wTranNo,ertd.wAgentCodeIn,ertd.wCompNo,ertd.wCageCodeIn, ertd.wCurrCode,ert.wShowType,ert.wInDateTime,ert.wOutDateTime,ert.wTelbSessionID
		   
		   UNION ALL
		    
		       SELECT
				ert.RowID,
				ert.wAgentCodeIn,
				ert.wCompNo,
				ert.wCageCodeIn,
				ert.wInDateTime,
				ert.wOutDateTime,
				ert.wCurrCode,
				ert.wTranNo,
				0 AS wRoll_C,
				0 AS wRoll_CI,
				0 AS wRoll_I,
				0 AS wRoll_MI,
				0 AS wRoll_S,

				0 AS wRoll_C_HKD,
				0 AS wRoll_CI_HKD,
				0 AS wRoll_I_HKD,
				0 AS wRoll_MI_HKD,
				0 AS wRoll_S_HKD,
				0 AS wRoll_Total,
				0 AS wRoll_Total_HKD,
				--
				0 AS wRoll_Key_C,
				0 AS wRoll_Key_CI,
				0 AS wRoll_Key_I,
				0 AS wRoll_Key_MI,
				0 AS wRoll_Key_S,

				0 AS wRoll_Key_C_HKD,
				0 AS wRoll_Key_CI_HKD,
				0 AS wRoll_Key_I_HKD,
				0 AS wRoll_Key_MI_HKD,
				0 AS wRoll_Key_S_HKD,
				0 AS wRoll_Key_Total,
				0 AS wRoll_Key_Total_HKD,
				--
				'' AS wYearMth,
				ert.wShowType,
				ert.wTelbSessionID
			FROM dbo.eRollTran ert
			LEFT JOIN dbo.eRollTranDtl ertd ON ert.wTranNo = ertd.wTranNo AND ert.wAgentCodeIn = ertd.wAgentCodeIn
			WHERE 
				 (ert.wAgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn,'0') = '0')
			    /*AND ert.wRolling = 0 AND ert.wRollingKey = 0 AND ert.wCustWinLoss <>0*/ AND ISNULL(ertd.RowID,0) = 0
				AND ert.wDate BETWEEN @pDateTimeStart AND @pDateTimeEnd
			GROUP BY
				ert.RowID,ert.wTranNo,ert.wAgentCodeIn,ert.wCompNo,ert.wCageCodeIn, ert.wCurrCode,ert.wShowType,ert.wInDateTime,ert.wOutDateTime,ert.wTelbSessionID
		) AS tmpRollTran

		--cteWinLoss AS (
		--	SELECT 
		--		ecwlt.wRollTranNo AS wTranNo,
		--		SUM(ecwlt.wWinLoss) AS wWinLoss ,
		--		SUM(ecwlt.wWinLoss * ecwlt.wFxRate) AS wWinLoss_HKD 
		--	FROM dbo.eCustWinLossTran ecwlt
		--	GROUP BY
		--		ecwlt.wRollTranNo
		--),
		;WITH cteTmpPitTranRoll AS (
			SELECT 
				ROW_NUMBER() OVER(PARTITION BY ptr.PitTranRID, ptr.PitDate ORDER BY ptr.CrtTimestamp DESC) AS RowNum, 
				ptr.PitTranRID, 
				pt.CompNo, 
				pt.CageCodeIn, 
				ptr.PitDate, 
				ptr.PitYear, 
				ptr.PitMonth, 
				pt.RollTranNo, 
				pt.CurrCode, 
				pt.FxRate, 
				ptr.WinLoss 
			FROM SUNERP.mdRpt.vwPitTranRoll ptr
			INNER JOIN SUNERP.mdRpt.vwPitTran pt
				ON pt.RowID = ptr.PitTranRID
			INNER JOIN #tmpRollTran crt ON crt.wTranNo = pt.RollTranNo
		), ctePitTranRollSummmary AS (
			SELECT cptr.PitTranRID,
				cptr.PitDate,
				cptr.CompNo,
				cptr.CurrCode,
				cptr.WinLoss,
				cptr.RollTranNo
			FROM cteTmpPitTranRoll cptr
			WHERE cptr.RowNum = 1
		)
			SELECT 
				ctepts.RollTranNo AS wTranNo,
				SUM(ISNULL(ctepts.WinLoss,0)) AS wWinLoss,
				SUM(ISNULL(ctepts.WinLoss,0)* ert2.wFxRate) AS wWinLoss_HKD 
			INTO #tmpWinLoss			
			FROM ctePitTranRollSummmary ctepts
			INNER JOIN #tmpRollTran AS ert ON ert.wTranNo = ctepts.RollTranNo
			INNER JOIN dbo.eRollTran AS ert2 ON ert2.RowID = ert.RowID
			GROUP BY ctepts.RollTranNo
		--EasyBet
		--TelB
		--cteRollDa AS (
		--	SELECT mabrd.wAgentCodeIn, mabrd.wCompNo, mabrd.wDate, mabrd.wCurrCode,
		--		we
		--	FROM dbo.mAgentBalRollingDay mabrd
		--),

		--Operate
		--2018-08-03 OP#19297 即為營運中的開工戶口wAgentCodeIn 改為使用ROLLSMARY.Rollsmary.mdRpt.vwAgentOPTranDtl_MD 中的wIntroducer，因為計算營運轉碼是使用wIntroDucer 不是 wAgentCodeIn
		SELECT eods.wIntroducer AS wAgentCodeIn, eods.wCompNo, CAST(MIN(eods.wDate) AS DATETIME2(7)) AS wStartDate,CAST(MAX(eods.wDate) AS DATETIME2(7)) AS wEndDate, eods.wCapitalCurrCode, eods.wRefNo, --2018-08-03 eods.wAgentCodeIn--> eods.wIntroducer AS wAgentCodeIn 
			SUM(eods.wCapital * ( eods.wMutiplyPercentage / 100 )) AS wCapital, SUM(eods.wRolling * ( eods.wMutiplyPercentage / 100 )) AS wRolling, 
			SUM(eods.wWinLoss * ( eods.wMutiplyPercentage / 100 )) AS wWinLoss,
			MAX(sp.wYear + sp.wMonth) AS wYearMth,
			mlu.wTitle AS wGameSite
		INTO #tmpOperateData
		FROM opt.eOPTranDtlSection eods
		LEFT JOIN dbo.mSettlePeriod sp ON sp.wPeriodCodeIn = eods.wPeriodCodeIn
		LEFT JOIN dbo.mLookUp AS mlu ON mlu.wCode = eods.wGameSite AND mlu.wType = 'OPERATESITE'
		WHERE (eods.wIntroducer = @pAgentCodeIn OR ISNULL(@pAgentCodeIn,'0') = '0')
		--AND (eods.wDate BETWEEN @pOutDateTimeStart AND ISNULL(@pOutDateTimeEnd,GETDATE()) OR @pOutDateTimeStart IS NULL)
		--AND (eods.wDate BETWEEN @pInDateTimeStart AND ISNULL(@pInDateTimeEnd,GETDATE()) OR @pInDateTimeStart IS NULL)
		AND eods.wDate BETWEEN @pDateTimeStart AND @pDateTimeEnd
		GROUP BY eods.wIntroducer, eods.wCompNo, eods.wCapitalCurrCode, eods.wRefNo, eods.wGameSite, mlu.wTitle --2018-08-03 eods.wAgentCodeIn--> eods.wIntroducer 

		--Foreign
		SELECT eftd.wAgentCodeIn, eftd.wCompNo, eft.wStartDate, eft.wUpdDt AS wEndDate, eftd.wCapitalCurrCode, eft.wRefNo, eftd.wCustCurrCode,
			SUM(eftd.wCapital) AS wCapital, SUM(eftd.wRolling) AS wRolling,
			SUM(eftd.wWinLoss) AS wWinLoss,
			MAX(sp.wYear + sp.wMonth) AS wYearMth,
			eftd.wDate,
			mlu.wTitle AS wGameSite
		INTO #tmpForeignData
		FROM dbo.eForeignTranDtl eftd
		INNER JOIN dbo.eForeignTran eft ON eft.RowID = eftd.wForeignTranRID
		LEFT JOIN dbo.mSettlePeriod sp ON sp.wPeriodCodeIn = eftd.wPeriodCodeIn
		LEFT JOIN dbo.mLookUp AS mlu ON mlu.wCode = eftd.wGameSite AND mlu.wType = 'F_GAMESITE'
		WHERE (eftd.wAgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn,'0') = '0')
		AND eftd.wDate BETWEEN @pDateTimeStart AND @pDateTimeEnd
		--AND (eft.wStartDate BETWEEN @pInDateTimeStart AND ISNULL(@pInDateTimeEnd,GETDATE()) OR @pInDateTimeStart IS NULL)
		--AND (eft.wUpdDt BETWEEN @pOutDateTimeStart AND ISNULL(@pOutDateTimeEnd,GETDATE()) OR @pOutDateTimeStart IS NULL)
		GROUP BY eftd.wAgentCodeIn, eftd.wCompNo, eft.wStartDate, eft.wUpdDt, eftd.wCapitalCurrCode, eft.wRefNo, eftd.wCustCurrCode, eftd.wDate, eftd.wGameSite, mlu.wTitle

		;WITH cteMonthRate AS(
			SELECT wYearMth
				,wCurrCode
				,wToCurrCode
				,wFxRate
			FROM dbo.mCurrencyPeriod
			WHERE wToCurrCode = 'HKD'
				AND wType = 'MONTH'
		), 
		cteWinLossEasyBet AS (
            SELECT  ettieb.wCompNo,  
					ettieb.wSessionID ,					
                    ettieb.wYearMth ,
                    SUM(ISNULL(ettieb.wWinLoss, 0)) AS wWinLoss ,
                    SUM(ISNULL(ettieb.wWinLoss, 0) * curr.wFxRate) AS wWinLoss_HKD
            FROM    dbo.eTelebetTranInfo_EasyBet ettieb
                    INNER JOIN dbo.eTelebetTran ett ON ettieb.wSessionID = ett.wSessionID
                    INNER JOIN cteMonthRate curr ON curr.wCurrCode = ett.wCurrCode
                                                      AND curr.wYearMth = ettieb.wYearMth
            WHERE   ettieb.wType = 'DAY_END_SETTLE'
                    AND ett.wAgentCodeIn != '9500027293'
            GROUP BY ettieb.wCompNo, 
					ettieb.wSessionID ,					
                    ettieb.wYearMth
		),  
		cteRollTranEasyBet AS (
				SELECT  ewl.wCompNo, 
					ewl.wSessionID ,
					ewl.wYearMth,					                                       
					MAX(ert.RowID) AS wRollRowID
			FROM cteWinLossEasyBet ewl
			INNER JOIN dbo.mSettlePeriod sp  WITH (NOLOCK) ON sp.wCompNo = ewl.wCompNo AND ewl.wYearMth=sp.wYear+sp.wMonth
			INNER JOIN dbo.eRollTran ert WITH (NOLOCK) ON ert.wPeriodCodeIn = sp.wPeriodCodeIn AND ert.wCompNo = ewl.wCompNo AND  ewl.wSessionID = ert.wTelbSessionID
			GROUP BY ewl.wCompNo,
					ewl.wSessionID ,					
                    ewl.wYearMth			
		), 
		cteRollingWinLossEasyBet AS (
			SELECT  ert.wRollRowID,
					--ettieb.wCompNo,  
					--ettieb.wSessionID ,					
                   -- ettieb.wYearMth, 
					ettieb.wWinLoss,
					ettieb.wWinLoss_HKD
					FROM cteWinLossEasyBet ettieb
					INNER JOIN cteRollTranEasyBet ert ON ert.wCompNo=ettieb.wCompNo AND ert.wSessionID= ettieb.wSessionID AND ert.wYearMth=ettieb.wYearMth
		),
		cteSUNERPTelbetByCage AS (
			SELECT ert.RowID AS wRollRowID,
					SUM(tgh.WinlossAmt) AS wWinLoss,
					SUM(tgh.WinlossAmt * curr.wFxRate) AS wWinLoss_HKD,
					tt.TelbTranVer
			FROM SUNERP.mdRpt.vwTelebetGameHist AS tgh
			INNER JOIN #tmpRollTran AS ert ON tgh.CageCodeIn = ert.wCageCodeIn AND tgh.CompNo = ert.wCompNo AND tgh.AdmissionID = ert.wTelbSessionID
			INNER JOIN SUNERP.mdRpt.vwTelebetTran AS tt ON tt.AdmissionID = tgh.AdmissionID
			INNER JOIN cteMonthRate curr ON curr.wCurrCode = tt.CurrCode
                                                      AND curr.wYearMth = tgh.PitYear + tgh.PitMonth
			GROUP BY ert.RowID,tt.TelbTranVer
		),
		cteRollResult AS (
		SELECT crt.wTranNo, crt.wAgentCodeIn, crt.wCompNo, crt.wInDateTime, 
		(CASE WHEN crt.wOutDateTime IS NULL AND ert.wStatus = 'C' THEN ert.wUpdDt ELSE crt.wOutDateTime END) AS wOutDateTime, 
		/*crt.wDate,*/ crt.wCurrCode,
			ISNULL(tcr.wFxRate,1) AS wFxRate,
			(CASE WHEN crt.wShowType = 'E' AND ISNULL(suntb.TelbTranVer,0) IN (0,2) THEN 'E' ELSE
				(CASE WHEN crt.wShowType = 'BE' AND ISNULL(suntb.TelbTranVer,0) IN (0,2) THEN 'BE' ELSE
					(CASE WHEN ISNULL(ert.wTelbSessionID,0) <> 0 THEN 
						(CASE WHEN crt.wShowType IN ('','BX','E') THEN 'T' ELSE 'BT' END) ELSE
							(CASE WHEN crt.wShowType IN ('','BX','BE') THEN 'A' ELSE 'B' END)	
					END)
				END)
			END) AS wType,
			crt.wRoll_Key_C, crt.wRoll_Key_CI,
			crt.wRoll_Key_I, crt.wRoll_Key_MI, crt.wRoll_Key_S,
			crt.wRoll_Key_Total,
			crt.wRoll_Key_C_HKD, crt.wRoll_Key_CI_HKD,
			crt.wRoll_Key_I_HKD, crt.wRoll_Key_MI_HKD, 
			crt.wRoll_Key_S_HKD,
			crt.wRoll_Key_Total_HKD,
			crt.wRoll_C, crt.wRoll_CI,
			crt.wRoll_I, crt.wRoll_MI, crt.wRoll_S,
			crt.wRoll_Total,
			crt.wRoll_C_HKD, crt.wRoll_CI_HKD,
			crt.wRoll_I_HKD, crt.wRoll_MI_HKD, 
			crt.wRoll_S_HKD,
			crt.wRoll_Total_HKD,
			--ISNULL(cwl.wWinLoss,0) AS wWinLoss, ISNULL(cwl.wWinLoss_HKD,0) AS wWinLoss_HKD
			ISNULL(cwl.wWinLoss,0) + ISNULL(wlEasy.wWinLoss, 0) + ISNULL(suntb.wWinLoss,0) AS wWinLoss, ISNULL(cwl.wWinLoss_HKD,0) + ISNULL(wlEasy.wWinLoss_HKD, 0) + ISNULL(suntb.wWinLoss_HKD,0) AS wWinLoss_HKD,
			'' AS wGameSite
		FROM #tmpRollTran crt
		LEFT JOIN #tmpWinLoss cwl ON crt.wTranNo = cwl.wTranNo
		LEFT JOIN cteMonthRate tcr ON crt.wYearMth = tcr.wYearMth AND crt.wCurrCode = tcr.wCurrCode
		INNER JOIN eRollTran ert ON ert.wTranNo = crt.wTranNo
		LEFT JOIN cteRollingWinLossEasyBet wlEasy ON wlEasy.wRollRowID=ert.RowID
		LEFT JOIN cteSUNERPTelbetByCage suntb ON suntb.wRollRowID = ert.RowID
		WHERE (crt.wAgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn,'0') = '0')
			--AND (crt.wInDateTime BETWEEN @pInDateTimeStart AND ISNULL(@pInDateTimeEnd,GETDATE()) OR @pInDateTimeStart IS NULL)
			--AND (crt.wOutDateTime BETWEEN @pOutDateTimeStart AND ISNULL(@pOutDateTimeEnd,GETDATE()) OR @pOutDateTimeStart IS NULL)
		UNION
		SELECT cfd.wRefNo, cfd.wAgentCodeIn, cfd.wCompNo, cfd.wStartDate AS wInDateTime, cfd.wEndDate AS wOutDateTime/*,cfd.wDate*/, cfd.wCustCurrCode AS wCurrCode,
			ISNULL(mcp.wFxRateDivide,1) AS wFxRate, 'F' AS wType,
			0 AS wRoll_Key_C, 0 AS wRoll_Key_CI,
			cfd.wCapital AS wRoll_Key_I, 0 AS wRoll_Key_MI, 0 AS wRoll_Key_S,
			cfd.wCapital AS wRoll_Key_Total,
			0 AS wRoll_Key_C_HKD, 0 wRoll_Key_CI_HKD,
			cfd.wCapital * ISNULL(mcp.wFxRateDivide,1) AS wRoll_Key_I_HKD, 0 AS wRoll_Key_MI_HKD, 
			0 AS wRoll_Key_S_HKD,
			cfd.wCapital * ISNULL(mcp.wFxRateDivide,1) AS wRoll_Key_Total_HKD,
			0 AS wRoll_C, 0 AS wRoll_CI,
			cfd.wRolling AS wRoll_I, 0 AS wRoll_MI, 0 AS wRoll_S,
			cfd.wRolling AS wRoll_Total,
			0 AS wRoll_C_HKD, 0 AS wRoll_CI_HKD,
			cfd.wRolling * ISNULL(mcp.wFxRateDivide,1) AS wRoll_I_HKD, 0 AS wRoll_MI_HKD, 
			0 AS wRoll_S_HKD,
			cfd.wRolling * ISNULL(mcp.wFxRateDivide,1) AS wRoll_Total_HKD,
			ISNULL(cfd.wWinLoss,0), ISNULL(cfd.wWinLoss,0) * ISNULL(mcp.wFxRateDivide,1) AS wWinLoss_HKD,
			cfd.wGameSite
		FROM #tmpForeignData cfd
		--LEFT JOIN cteMonthRate cmr ON cfd.wYearMth = cmr.wYearMth AND cmr.wCurrCode = cfd.wCapitalCurrCode
		LEFT JOIN dbo.mCurrencyPeriod mcp ON mcp.wCurrCode = 'HKD' AND mcp.wToCurrCode = cfd.wCapitalCurrCode AND mcp.wDate = cfd.wDate
		WHERE (cfd.wAgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn,'0') = '0')
			--AND (cfd.wStartDate BETWEEN @pInDateTimeStart AND ISNULL(@pInDateTimeEnd,GETDATE()) OR @pInDateTimeStart IS NULL)
			--AND (cfd.wEndDate BETWEEN @pOutDateTimeStart AND ISNULL(@pOutDateTimeEnd,GETDATE()) OR @pOutDateTimeStart IS NULL)
			--AND cfd.wDate BETWEEN @pDateTimeStart AND @pDateTimeEnd
		UNION 
		SELECT cod.wRefNo, cod.wAgentCodeIn, cod.wCompNo, cod.wStartDate AS wInDateTime,cod.wEndDate AS wOutDateTime/*, cod.wDate*/, cod.wCapitalCurrCode AS wCurrCode,
			ISNULL(cmr.wFxRate,1) AS wFxRate, 'Y' AS wType,
			0 AS wRoll_Key_C, 0 AS wRoll_Key_CI,
			cod.wCapital AS wRoll_Key_I, 0 AS wRoll_Key_MI, 0 AS wRoll_Key_S,
			cod.wCapital AS wRoll_Key_Total,
			0 AS wRoll_Key_C_HKD, 0 wRoll_Key_CI_HKD,
			cod.wCapital * ISNULL(cmr.wFxRate,1) AS wRoll_Key_I_HKD, 0 AS wRoll_Key_MI_HKD, 
			0 AS wRoll_Key_S_HKD,
			cod.wCapital * ISNULL(cmr.wFxRate,1) AS wRoll_Key_Total_HKD,
			0 AS wRoll_C, 0 AS wRoll_CI,
			cod.wRolling AS wRoll_I, 0 AS wRoll_MI, 0 AS wRoll_S,
			cod.wRolling AS wRoll_Total,
			0 AS wRoll_C_HKD, 0 AS wRoll_CI_HKD,
			cod.wRolling * ISNULL(cmr.wFxRate,1) AS wRoll_I_HKD, 0 AS wRoll_MI_HKD, 
			0 AS wRoll_S_HKD,
			cod.wRolling * ISNULL(cmr.wFxRate,1) AS wRoll_Total_HKD,
			ISNULL(cod.wWinLoss,0), ISNULL(cod.wWinLoss,0) * ISNULL(cmr.wFxRate,1) AS wWinLoss_HKD,
			cod.wGameSite
		FROM #tmpOperateData cod
		LEFT JOIN cteMonthRate cmr ON cod.wYearMth = cmr.wYearMth AND cmr.wCurrCode = cod.wCapitalCurrCode
		WHERE (cod.wAgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn,'0') = '0')
		--AND cod.wDate BETWEEN @pDateTimeStart AND @pDateTimeEnd
			--AND (cod.wStartDate BETWEEN @pInDateTimeStart AND ISNULL(@pInDateTimeEnd,GETDATE()) OR @pInDateTimeStart IS NULL)
			--AND (cod.wEndDate BETWEEN @pOutDateTimeStart AND ISNULL(@pOutDateTimeEnd,GETDATE()) OR @pOutDateTimeStart IS NULL)
		)
		SELECT crr.*, IIF(crr.wRoll_Total_HKD = 0 AND crr.wRoll_Key_Total_HKD = 0 AND crr.wWinLoss_HKD <> 0, 'Y', 'N') AS wCashPlayer FROM cteRollResult AS crr
		INNER JOIN dbo.mAgent AS ma ON crr.wAgentCodeIn = ma.wAgentCodeIn
		AND ma.wLineGrp <> 'V'

		IF OBJECT_ID('tempdb..#tmpRollTran') IS NOT NULL 
			DROP TABLE #tmpRollTran
		IF OBJECT_ID('tempdb..#tmpWinLoss') IS NOT NULL 
			DROP TABLE #tmpWinLoss
		IF OBJECT_ID('tempdb..#tmpForeignData') IS NOT NULL 
			DROP TABLE #tmpForeignData
		IF OBJECT_ID('tempdb..#tmpOperateData') IS NOT NULL 
			DROP TABLE #tmpOperateData








GO
