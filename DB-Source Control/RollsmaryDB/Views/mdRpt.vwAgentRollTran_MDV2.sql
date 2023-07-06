SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE VIEW [mdRpt].[vwAgentRollTran_MDV2]
--2019-05-28  有從 eTelebetTranInfo_EasyBet讀取EASTBET 的WINLOSS 跟ROLLING 的SP/View都要加上E城數據(TelebetTranDailySnapshot) 
AS
	WITH cteRollTran AS (
			SELECT
				ertd.wAgentCodeIn,
				ertd.wCompNo,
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
				ert.wShowType
			FROM dbo.eRollTranDtl ertd
			INNER JOIN dbo.eRollTranDtlRatio ertdr
				ON ertdr.wReferRID = ertd.RowID
			INNER JOIN dbo.eRollTran ert ON ert.wTranNo = ertd.wTranNo
			WHERE 
				ISNULL(ertd.wSettleInstantTranNo, '') = '' --AND 
				--ISNULL(ert.wTelbSessionID,'') = '' AND
				--ert.wShowType NOT IN ('E','BE')
				AND (ISNULL(ert.wInDateTime,GETDATE()) >= CONVERT(DATE, DATEADD(MONTH, DATEDIFF(MONTH, 0, DATEADD(MONTH, -6, GETDATE())),0)) OR ISNULL((CASE WHEN ert.wOutDateTime IS NULL AND ert.wStatus = 'C' THEN ert.wUpdDt ELSE ert.wOutDateTime END),GETDATE()) >= CONVERT(DATE, DATEADD(MONTH, DATEDIFF(MONTH, 0, DATEADD(MONTH, -6, GETDATE())),0)))

			GROUP BY
				ertd.wTranNo,ertd.wAgentCodeIn,ertd.wCompNo,ertd.wCurrCode,ert.wShowType,ert.wInDateTime,ert.wOutDateTime
		),
		ctePitTranCapital AS (
			SELECT ptc.PitTranRID,
				   SUM(IIF(ptc.RecType = 'LEAVE', ptc.Amt, 0)) - SUM(IIF(ptc.RecType = 'CAPITAL', ptc.Amt, 0)) AS wWinLoss
			FROM SUNERP.dbo.PitTranCapital AS ptc
			WHERE ptc.RecStatus = 'A'
			GROUP BY ptc.PitTranRID
		),
		cteWinLoss AS (
			SELECT 
				ecwlt.RollTranNo AS wTranNo,
				SUM(ptc.wWinLoss) AS wWinLoss ,
				SUM(ptc.wWinLoss * ecwlt.FxRate) AS wWinLoss_HKD 
			FROM SUNERP.dbo.PitTran AS ecwlt
			INNER JOIN ctePitTranCapital AS ptc ON ptc.PitTranRID = ecwlt.RowID
			LEFT JOIN SUNERP.dbo.TelebetTran AS tt ON tt.AdmissionID = ecwlt.AdmissionID
			WHERE tt.RowID IS NULL AND ecwlt.RecStatus <> 'D'
			GROUP BY
				ecwlt.RollTranNo
		),
		--TelB
		--cteRollDa AS (
		--	SELECT mabrd.wAgentCodeIn, mabrd.wCompNo, mabrd.wDate, mabrd.wCurrCode,
		--		we
		--	FROM dbo.mAgentBalRollingDay mabrd
		--),
		--Operate
		cteOperateData AS (
			--2018-08-03 OP#19297 即為營運中的開工戶口wAgentCodeIn 改為使用ROLLSMARY.Rollsmary.mdRpt.vwAgentOPTranDtl_MD 中的wIntroducer，因為計算營運轉碼是使用wIntroDucer 不是 wAgentCodeIn
			SELECT eods.wIntroducer AS wAgentCodeIn, eods.wCompNo, MIN(eods.wDate) AS wStartDate,MAX(eods.wDate) AS wEndDate, eods.wCapitalCurrCode, eods.wRefNo, --2018-08-03 eods.wAgentCodeIn--> eods.wIntroducer AS wAgentCodeIn 
				SUM(eods.wCapital * ( eods.wMutiplyPercentage / 100 )) AS wCapital, SUM(eods.wRolling * ( eods.wMutiplyPercentage / 100 )) AS wRolling, 
				SUM(eods.wWinLoss * ( eods.wMutiplyPercentage / 100 )) AS wWinLoss,
				MAX(sp.wYear + sp.wMonth) AS wYearMth
			FROM opt.eOPTranDtlSection eods
			LEFT JOIN dbo.mSettlePeriod sp ON sp.wPeriodCodeIn = eods.wPeriodCodeIn
			GROUP BY eods.wIntroducer, eods.wCompNo, eods.wCapitalCurrCode, eods.wRefNo --2018-08-03 eods.wAgentCodeIn--> eods.wIntroducer 
		),
		--Foreign
		cteForeignData AS (
			SELECT eftd.wAgentCodeIn, eftd.wCompNo, eft.wStartDate, eft.wUpdDt AS wEndDate, eftd.wCapitalCurrCode, eft.wRefNo, eftd.wCustCurrCode,
				SUM(eftd.wCapital) AS wCapital, SUM(eftd.wRolling) AS wRolling,
				SUM(eftd.wWinLoss) AS wWinLoss,
				MAX(sp.wYear + sp.wMonth) AS wYearMth, eftd.wDate
			FROM dbo.eForeignTranDtl eftd
			INNER JOIN dbo.eForeignTran eft ON eft.RowID = eftd.wForeignTranRID
			LEFT JOIN dbo.mSettlePeriod sp ON sp.wPeriodCodeIn = eftd.wPeriodCodeIn
			GROUP BY eftd.wAgentCodeIn, eftd.wCompNo, eft.wStartDate, eft.wUpdDt, eftd.wCapitalCurrCode, eft.wRefNo, eftd.wCustCurrCode, eftd.wDate
		),
		cteMonthRate AS(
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
	cteWinLossECity AS
	(
		SELECT 
			ttds.CompNo AS wCompNo,
			 ttds.AdmissionID AS wSessionID,
			ttds.PitYear+ttds.PitMonth AS wYearMth,
			SUM(ISNULL(ttds.WinLoss,0)) AS wWinLoss,
				SUM(ISNULL(ttds.WinLoss,0) * curr.wFxRate) AS wWinLoss_HKD
		FROM SUNERP.dbo.TelebetTranDailySnapshot ttds
		INNER JOIN SUNERP.dbo.TelebetTran tt
			ON tt.AdmissionID = ttds.AdmissionID
		LEFT JOIN cteMonthRate curr
			ON tt.CurrCode = curr.wCurrCode
				AND curr.wYearMth = tt.PitYear+tt.PitMonth
		WHERE  tt.AgentCodeIn != '9500027293'
		GROUP BY 
			ttds.CompNo,
			 ttds.AdmissionID,
			ttds.PitYear+ttds.PitMonth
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
		cteRollTranECity AS (
		   SELECT  ewle.wCompNo, 
					ewle.wSessionID ,
					ewle.wYearMth,					                                       
					MAX(ert.RowID) AS wRollRowID
			FROM cteWinLossECity ewle
			INNER JOIN dbo.mSettlePeriod sp  WITH (NOLOCK) ON sp.wCompNo = ewle.wCompNo AND ewle.wYearMth=sp.wYear+sp.wMonth
			INNER JOIN dbo.eRollTran ert WITH (NOLOCK) ON ert.wPeriodCodeIn = sp.wPeriodCodeIn AND ert.wCompNo = ewle.wCompNo AND  ewle.wSessionID = ert.wTelbSessionID
			GROUP BY ewle.wCompNo,
					ewle.wSessionID ,					
                    ewle.wYearMth		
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
		cteRollingWinLossECity AS (
			SELECT  ert.wRollRowID,
					ettieb.wWinLoss,
					ettieb.wWinLoss_HKD
					FROM cteWinLossECity ettieb
					INNER JOIN cteRollTranECity ert ON ert.wCompNo=ettieb.wCompNo AND ert.wSessionID= ettieb.wSessionID AND ert.wYearMth=ettieb.wYearMth
		),
		cteRollingWinLossAll AS (
			SELECT g.wRollRowID,SUM(ISNULL(g.wWinLoss,0)) AS wWinLoss, SUM(ISNULL(g.wWinLoss_HKD,0)) AS wWinLoss_HKD  FROM 
				(
				SELECT rwe.wRollRowID,
					   rwe.wWinLoss,
					   rwe.wWinLoss_HKD FROM 
				cteRollingWinLossEasyBet rwe
				UNION ALL
				SELECT rwe.wRollRowID,
					   rwe.wWinLoss,
					   rwe.wWinLoss_HKD	
					FROM cteRollingWinLossECity rwe
			) AS g
			GROUP BY g.wRollRowID
			
		),
	
		cteRollResult AS (
		SELECT crt.wTranNo, crt.wAgentCodeIn, crt.wCompNo, crt.wInDateTime, 
		(CASE WHEN crt.wOutDateTime IS NULL AND ert.wStatus = 'C' THEN ert.wUpdDt ELSE crt.wOutDateTime END) AS wOutDateTime, crt.wCurrCode,
			ISNULL(tcr.wFxRate,1) AS wFxRate,
			(CASE WHEN crt.wShowType = 'E' THEN 'E' ELSE
				(CASE WHEN crt.wShowType = 'BE' THEN 'BE' ELSE
					(CASE WHEN ISNULL(ert.wTelbSessionID,0) <> 0 THEN 
						(CASE WHEN crt.wShowType IN ('','BX') THEN 'T' ELSE 'BT' END) ELSE
							(CASE WHEN crt.wShowType IN ('','BX') THEN 'A' ELSE 'B' END)	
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
			ISNULL(cwl.wWinLoss,0) + ISNULL(wlEasy.wWinLoss, 0) AS wWinLoss, ISNULL(cwl.wWinLoss_HKD,0) + ISNULL(wlEasy.wWinLoss_HKD, 0) AS wWinLoss_HKD
		FROM cteRollTran crt
		LEFT JOIN cteWinLoss cwl ON crt.wTranNo = cwl.wTranNo
		LEFT JOIN cteMonthRate tcr ON crt.wYearMth = tcr.wYearMth AND crt.wCurrCode = tcr.wCurrCode
		INNER JOIN eRollTran ert ON ert.wTranNo = crt.wTranNo
        LEFT JOIN cteRollingWinLossAll wlEasy
            ON wlEasy.wRollRowID = ert.RowID --2019-05-28  cteRollingWinLossAll 合併了 EASTBET & E城數據 
        --未合併前的 LEFT JOIN cteRollingWinLossEasyBet wlEasy ON wlEasy.wRollRowID=ert.RowID
		WHERE (ISNULL(crt.wInDateTime,GETDATE()) >= CONVERT(DATE, DATEADD(MONTH, DATEDIFF(MONTH, 0, DATEADD(MONTH, -6, GETDATE())),0)) OR ISNULL((CASE WHEN crt.wOutDateTime IS NULL AND ert.wStatus = 'C' THEN ert.wUpdDt ELSE crt.wOutDateTime END),GETDATE()) >= CONVERT(DATE, DATEADD(MONTH, DATEDIFF(MONTH, 0, DATEADD(MONTH, -6, GETDATE())),0)))
		UNION
		SELECT cfd.wRefNo, cfd.wAgentCodeIn, cfd.wCompNo, cfd.wStartDate AS wInDateTime, cfd.wEndDate AS wOutDateTime, cfd.wCustCurrCode,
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
			ISNULL(cfd.wWinLoss,0), ISNULL(cfd.wWinLoss,0) * ISNULL(mcp.wFxRateDivide,1) AS wWinLoss_HKD
		FROM cteForeignData cfd
		--LEFT JOIN cteMonthRate cmr ON cfd.wYearMth = cmr.wYearMth AND cmr.wCurrCode = cfd.wCapitalCurrCode
		LEFT JOIN dbo.mCurrencyPeriod mcp ON mcp.wCurrCode = 'HKD' AND mcp.wToCurrCode = cfd.wCapitalCurrCode AND mcp.wDate = cfd.wDate
		WHERE (ISNULL(cfd.wStartDate,GETDATE()) >= CONVERT(DATE, DATEADD(MONTH, DATEDIFF(MONTH, 0, DATEADD(MONTH, -6, GETDATE())),0)) OR ISNULL(cfd.wEndDate,GETDATE()) >= CONVERT(DATE, DATEADD(MONTH, DATEDIFF(MONTH, 0, DATEADD(MONTH, -6, GETDATE())),0)))
		UNION 
		SELECT cod.wRefNo, cod.wAgentCodeIn, cod.wCompNo, cod.wStartDate AS wInDateTime,cod.wEndDate AS wOutDateTime, cod.wCapitalCurrCode,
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
			ISNULL(cod.wWinLoss,0), ISNULL(cod.wWinLoss,0) * ISNULL(cmr.wFxRate,1) AS wWinLoss_HKD
		FROM cteOperateData cod
		LEFT JOIN cteMonthRate cmr ON cod.wYearMth = cmr.wYearMth AND cmr.wCurrCode = cod.wCapitalCurrCode
		WHERE (ISNULL(cod.wStartDate,GETDATE()) >= CONVERT(DATE, DATEADD(MONTH, DATEDIFF(MONTH, 0, DATEADD(MONTH, -6, GETDATE())),0)) OR ISNULL(cod.wEndDate,GETDATE()) >= CONVERT(DATE, DATEADD(MONTH, DATEDIFF(MONTH, 0, DATEADD(MONTH, -6, GETDATE())),0)))
		)
		SELECT crr.* FROM cteRollResult crr
		INNER JOIN dbo.mAgent ma ON crr.wAgentCodeIn = ma.wAgentCodeIn
		AND ma.wLineGrp <> 'V' AND (ISNULL(crr.wInDateTime,GETDATE()) >= CONVERT(DATE, DATEADD(MONTH, DATEDIFF(MONTH, 0, DATEADD(MONTH, -6, GETDATE())),0)) OR ISNULL(crr.wOutDateTime,GETDATE()) >= CONVERT(DATE, DATEADD(MONTH, DATEDIFF(MONTH, 0, DATEADD(MONTH, -6, GETDATE())),0)))

GO
