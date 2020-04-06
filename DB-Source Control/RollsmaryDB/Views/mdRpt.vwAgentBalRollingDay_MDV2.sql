SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE VIEW [mdRpt].[vwAgentBalRollingDay_MDV2]
AS
	/*
	CREATE TABLE #tmpRollData(
		wAgentCodeIn varchar(14),
		wCompNo int,
		wDate Date,
		wCurrCode varchar(3),
		wFxRate numeric(12,6),
		wType char(1),    --A/ B/ T Telb/ E Easybet/F /Y Operate
		wRoll_Key_C numeric(38,4),
		wRoll_Key_CI numeric(38,4),
		wRoll_Key_I numeric(38,4),
		wRoll_Key_MI numeric(38,4),
		wRoll_Key_S numeric(38,4),
		wRoll_Key numeric(38,4),
		wRoll_Key_C_HKD numeric(38,4),
		wRoll_Key_CI_HKD numeric(38,4),
		wRoll_Key_I_HKD numeric(38,4),
		wRoll_Key_MI_HKD numeric(38,4),
		wRoll_Key_S_HKD numeric(38,4),
		wRoll_Key_HKD numeric(38,4),
		wRoll_C numeric(38,4),
		wRoll_CI numeric(38,4),
		wRoll_I numeric(38,4),
		wRoll_MI numeric(38,4),
		wRoll_S numeric(38,4),
		wRoll numeric(38,4),
		wRoll_C_HKD numeric(38,4),
		wRoll_CI_HKD numeric(38,4),
		wRoll_I_HKD numeric(38,4),
		wRoll_MI_HKD numeric(38,4),
		wRoll_S_HKD numeric(38,4),
		wRoll_HKD numeric(38,4),
		wWinLoss numeric(38,4),
		wWinLoss_HKD numeric(38,4)
	)
	--*/
	
	WITH cteRollTran AS (
			SELECT
				ertd.wAgentCodeIn,
				ertd.wCompNo,
				ertd.wDate,
				ertd.wCurrCode,
				ertd.wTranNo,
				SUM(CASE WHEN ertdr.wRollTypeCode = 'C' THEN ISNULL(ertdr.wRollRatio,0) ELSE 0 END) AS wRoll_C,
				SUM(CASE WHEN ertdr.wRollTypeCode = 'CI' THEN ISNULL(ertdr.wRollRatio,0) ELSE 0 END) AS wRoll_CI,
				SUM(CASE WHEN ertdr.wRollTypeCode = 'I' THEN ISNULL(ertdr.wRollRatio,0) ELSE 0 END) AS wRoll_I,
				SUM(CASE WHEN ertdr.wRollTypeCode = 'MI' THEN ISNULL(ertdr.wRollRatio,0) ELSE 0 END) AS wRoll_MI,
				SUM(CASE WHEN ertdr.wRollTypeCode = 'S' THEN ISNULL(ertdr.wRollRatio,0) ELSE 0 END) AS wRoll_S,

				SUM(CASE WHEN ertdr.wRollTypeCode = 'C' THEN ISNULL(ertdr.wRollRatio,0) * ertd.wFxRate * ertd.wFxRateChip ELSE 0 END) AS wRoll_C_HKD,
				SUM(CASE WHEN ertdr.wRollTypeCode = 'CI' THEN ISNULL(ertdr.wRollRatio,0) * ertd.wFxRate * ertd.wFxRateChip ELSE 0 END) AS wRoll_CI_HKD,
				SUM(CASE WHEN ertdr.wRollTypeCode = 'I' THEN ISNULL(ertdr.wRollRatio,0) * ertd.wFxRate * ertd.wFxRateChip ELSE 0 END) AS wRoll_I_HKD,
				SUM(CASE WHEN ertdr.wRollTypeCode = 'MI' THEN ISNULL(ertdr.wRollRatio,0) * ertd.wFxRate * ertd.wFxRateChip ELSE 0 END) AS wRoll_MI_HKD,
				SUM(CASE WHEN ertdr.wRollTypeCode = 'S' THEN ISNULL(ertdr.wRollRatio,0) * ertd.wFxRate * ertd.wFxRateChip ELSE 0 END) AS wRoll_S_HKD,
				SUM(ISNULL(ertdr.wRollRatio,0)) AS wRoll_Total,
				SUM(ISNULL(ertdr.wRollRatio,0) * ertd.wFxRate * ertd.wFxRateChip) AS wRoll_Total_HKD,
				--
				SUM(CASE WHEN ertdr.wRollTypeCode = 'C' AND ertd.wSetType = 'KEY' THEN ISNULL(ertdr.wRollRatio,0) ELSE 0 END) AS wRoll_Key_C,
				SUM(CASE WHEN ertdr.wRollTypeCode = 'CI' AND ertd.wSetType = 'KEY' THEN ISNULL(ertdr.wRollRatio,0) ELSE 0 END) AS wRoll_Key_CI,
				SUM(CASE WHEN ertdr.wRollTypeCode = 'I' AND ertd.wSetType = 'KEY' THEN ISNULL(ertdr.wRollRatio,0) ELSE 0 END) AS wRoll_Key_I,
				SUM(CASE WHEN ertdr.wRollTypeCode = 'MI' AND ertd.wSetType = 'KEY' THEN ISNULL(ertdr.wRollRatio,0) ELSE 0 END) AS wRoll_Key_MI,
				SUM(CASE WHEN ertdr.wRollTypeCode = 'S' AND ertd.wSetType = 'KEY' THEN ISNULL(ertdr.wRollRatio,0) ELSE 0 END) AS wRoll_Key_S,

				SUM(CASE WHEN ertdr.wRollTypeCode = 'C' AND ertd.wSetType = 'KEY' THEN ISNULL(ertdr.wRollRatio,0) * ertd.wFxRate * ertd.wFxRateChip ELSE 0 END) AS wRoll_Key_C_HKD,
				SUM(CASE WHEN ertdr.wRollTypeCode = 'CI' AND ertd.wSetType = 'KEY' THEN ISNULL(ertdr.wRollRatio,0) * ertd.wFxRate * ertd.wFxRateChip ELSE 0 END) AS wRoll_Key_CI_HKD,
				SUM(CASE WHEN ertdr.wRollTypeCode = 'I' AND ertd.wSetType = 'KEY' THEN ISNULL(ertdr.wRollRatio,0) * ertd.wFxRate * ertd.wFxRateChip ELSE 0 END) AS wRoll_Key_I_HKD,
				SUM(CASE WHEN ertdr.wRollTypeCode = 'MI' AND ertd.wSetType = 'KEY' THEN ISNULL(ertdr.wRollRatio,0) * ertd.wFxRate * ertd.wFxRateChip ELSE 0 END) AS wRoll_Key_MI_HKD,
				SUM(CASE WHEN ertdr.wRollTypeCode = 'S' AND ertd.wSetType = 'KEY' THEN ISNULL(ertdr.wRollRatio,0) * ertd.wFxRate * ertd.wFxRateChip ELSE 0 END) AS wRoll_Key_S_HKD,
				SUM(CASE WHEN ertd.wSetType = 'KEY' THEN ISNULL(ertdr.wRollRatio,0) ELSE 0 END) AS wRoll_Key_Total,
				SUM(CASE WHEN ertd.wSetType = 'KEY' THEN ISNULL(ertdr.wRollRatio,0) * ertd.wFxRate * ertd.wFxRateChip ELSE 0 END) AS wRoll_Key_Total_HKD,
				--
				MAX(ertd.wYear) + MAX(ertd.wMonth) AS wYearMth,
				(CASE WHEN ISNULL(ert.wTelbSessionID,0) <> 0 THEN 
					(CASE WHEN ert.wShowType IN ('','BX') THEN 'T' ELSE 'BT' END) ELSE
						(CASE WHEN ert.wShowType IN ('','BX') THEN 'A' ELSE 'B' END)	
				END) AS wType
			FROM dbo.eRollTranDtl ertd
			INNER JOIN dbo.eRollTranDtlRatio ertdr
				ON ertdr.wReferRID = ertd.RowID
			INNER JOIN dbo.eRollTran ert ON ert.wTranNo = ertd.wTranNo
			WHERE 
				ISNULL(ertd.wSettleInstantTranNo, '') = '' AND 
				--ISNULL(ert.wTelbSessionID,'') = '' AND
				ert.wShowType NOT IN ('E','BE')
			GROUP BY
				ertd.wTranNo,ertd.wAgentCodeIn,ertd.wCompNo,ertd.wDate,ertd.wCurrCode,ert.wShowType,ert.wTelbSessionID
		UNION ALL
            SELECT
				ert.wAgentCodeIn,
				ert.wCompNo,
				ert.wDate,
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

				0  AS wRoll_Key_C_HKD,
				0 AS wRoll_Key_CI_HKD,
				0 AS wRoll_Key_I_HKD,
				0 AS wRoll_Key_MI_HKD,
				0 AS wRoll_Key_S_HKD,
				0 AS wRoll_Key_Total,
				0 AS wRoll_Key_Total_HKD,
				--
				'' AS wYearMth,
				(CASE WHEN ISNULL(ert.wTelbSessionID,0) <> 0 THEN 
					(CASE WHEN ert.wShowType IN ('','BX') THEN 'T' ELSE 'BT' END) ELSE
						(CASE WHEN ert.wShowType IN ('','BX') THEN 'A' ELSE 'B' END)	
				END) AS wType
			FROM dbo.eRollTran ert
			left JOIN dbo.eRollTranDtl ertd ON ert.wTranNo = ertd.wTranNo
			WHERE 
				ert.wRolling = 0 AND ert.wRollingKey = 0 AND ert.wCustWinLoss <>0 AND ISNULL(ertd.RowID,0)=0 AND ert.wShowType NOT IN ('E','BE')
			GROUP BY
					ert.wTranNo,ert.wAgentCodeIn,ert.wCompNo,ert.wDate,ert.wCurrCode,ert.wShowType,ert.wTelbSessionID


		--),ctePitTranCapitalAmt AS (
		--	SELECT ptc.PitTranRID,SUM(ptc.amt) AS CapitalAmt   
		--	FROM  SUNERP.mdRpt.vwPitTranCapital  ptc 
		--	WHERE ptc.RecType='CAPITAL'AND ptc.RecStatus='A' 
		--	GROUP BY ptc.PitTranRID
		--),ctePitTranCapitalLeaveAmt AS (
		--	SELECT ptc.PitTranRID,SUM(ptc.amt) AS LeaveAmt   
		--	FROM  SUNERP.mdRpt.vwPitTranCapital  ptc 
		--	WHERE ptc.RecType='LEAVE' AND ptc.RecStatus='A' 
		--	GROUP BY ptc.PitTranRID
		--),
		--ctePitTranSummary AS (
		--	SELECT pt.RowID,(ISNULL(ptcla.LeaveAmt,0) - ISNULL(ptcca.CapitalAmt,0)) AS  WinLoss, ptr.Rolling,ptcca.CapitalAmt AS CapitalAmt
		--	FROM SUNERP.mdRpt.vwPitTran pt WITH (NOLOCK)
		--	LEFT JOIN  SUNERP.mdRpt.vwPitTranRoll ptr ON ptr.PitTranRID = pt.RowID AND ptr.RecStatus = 'A' AND ptr.IsShiftSum = 'N'
		--	LEFT JOIN  ctePitTranCapitalAmt ptcca  ON ptcca.PitTranRID = pt.RowID
		--	LEFT JOIN  ctePitTranCapitalLeaveAmt ptcla  ON ptcla.PitTranRID = pt.RowID
		--),
		--cteWinLoss AS (
		--	SELECT 
		--		pt.RollTranNo AS wTranNo,
		--		--pt.PitDate AS wDate, 
		--		SUM(ISNULL(ctepts.WinLoss,0)) AS wWinLoss,
		--		SUM(ISNULL(ctepts.WinLoss,0)* ert.wFxRate) AS wWinLoss_HKD 			
		--	FROM SUNERP.mdRpt.vwPitTran pt
		--	INNER JOIN ctePitTranSummary ctepts ON ctepts.RowID=pt.RowID		
		--	INNER JOIN Rollsmary.dbo.eRollTran AS ert ON ert.wTranNo = pt.RollTranNo
		--	GROUP BY pt.RollTranNo
		),cteTmpPitTranRoll AS (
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
		), ctePitTranRollSummmary AS (
			SELECT cptr.PitTranRID,
				cptr.PitDate,
				cptr.CompNo,
				cptr.CurrCode,
				cptr.WinLoss,
				cptr.RollTranNo
			FROM cteTmpPitTranRoll cptr
			WHERE cptr.RowNum = 1
		), cteWinLoss AS (
			SELECT 
				ctepts.RollTranNo AS wTranNo,
				ctepts.PitDate AS wDate, 
				SUM(ISNULL(ctepts.WinLoss,0)) AS wWinLoss,
				SUM(ISNULL(ctepts.WinLoss,0)* ert.wFxRate) AS wWinLoss_HKD 			
			FROM ctePitTranRollSummmary ctepts
			INNER JOIN Rollsmary.dbo.eRollTran AS ert ON ert.wTranNo = ctepts.RollTranNo
			GROUP BY ctepts.RollTranNo, ctepts.PitDate
		--EasyBet
		), cteEasyBetData AS (
			SELECT ett.wAgentCodeIn, ettieb.wCompNo, ettieb.wDate, ett.wCurrCode, SUM(ettieb.wCapital) AS wCapital, SUM(ettieb.wRolling) AS wRolling,
				SUM(ISNULL(ettieb.wWinLoss,0)) AS wWinLoss,
				ettieb.wYearMth, ett.wRatio, 2 AS TelbTranVer
			FROM dbo.eTelebetTranInfo_EasyBet ettieb
			INNER JOIN dbo.eTelebetTran ett ON ettieb.wSessionID = ett.wSessionID
			WHERE ettieb.wType = 'DAY_END_SETTLE'
			GROUP BY ett.wAgentCodeIn, ettieb.wCompNo, ettieb.wDate, ett.wCurrCode, ettieb.wYearMth, ett.wRatio

			UNION ALL

            SELECT tt.AgentCodeIn AS wAgentCodeIn,
				   tds.CompNo AS wCompNo,			   
				   tds.PitDate,
				   tt.CurrCode,				  
				   SUM(ISNULL(tds.FundIn,0)) AS wCapital,
				   SUM(ISNULL(tds. Rolling,0)) AS wRolling,
				   SUM(ISNULL(tds.WinLoss,0)) AS wWinLoss, 		
				   tds.PitYear+tds.PitMonth AS wYearMth,		
				   tt.Ratio, tt.TelbTranVer
			FROM SUNERP.mdRpt.vwTelebetTranDailySnapshot  tds
			INNER JOIN SUNERP.mdRpt.vwTelebetTran AS tt ON tt.AdmissionID = tds.AdmissionID 
			GROUP BY tt.AgentCodeIn, tds.CompNo, tds.PitDate, tt.CurrCode, tds.PitYear+tds.PitMonth,  tt.Ratio, tt.TelbTranVer
		),
		--Operate
		cteOperateData AS (
		--2018-08-03 OP#19297 即為營運中的開工戶口wAgentCodeIn 改為使用ROLLSMARY.Rollsmary.mdRpt.vwAgentOPTranDtl_MD 中的wIntroducer，因為計算營運轉碼是使用wIntroDucer 不是 wAgentCodeIn
			SELECT eods.wIntroducer AS wAgentCodeIn, eods.wCompNo, eods.wDate, eods.wCapitalCurrCode,--2018-08-03 eods.wAgentCodeIn--> eods.wIntroducer AS wAgentCodeIn 
				SUM(eods.wCapital * ( eods.wMutiplyPercentage / 100 )) AS wCapital, SUM(eods.wRolling * ( eods.wMutiplyPercentage / 100 )) AS wRolling, 
				SUM(ISNULL(eods.wWinLoss,0) * ( eods.wMutiplyPercentage / 100 )) AS wWinLoss,
				MAX(sp.wYear) + MAX(sp.wMonth) AS wYearMth
			FROM opt.eOPTranDtlSection eods
			LEFT JOIN dbo.mSettlePeriod sp ON sp.wPeriodCodeIn = eods.wPeriodCodeIn
			GROUP BY eods.wIntroducer, eods.wCompNo, eods.wDate, eods.wCapitalCurrCode  --2018-08-03 eods.wAgentCodeIn--> eods.wIntroducer 
		),
		--Foreign
		cteForeignData AS (
			SELECT eftd.wAgentCodeIn, eftd.wCompNo, eftd.wDate, eftd.wCapitalCurrCode, eftd.wCustCurrCode,
				SUM(eftd.wCapital) AS wCapital, SUM(eftd.wRolling) AS wRolling,
				SUM(ISNULL(eftd.wWinLoss,0)) AS wWinLoss,
				MAX(sp.wYear) + MAX(sp.wMonth) AS wYearMth
			FROM dbo.eForeignTranDtl eftd
			LEFT JOIN dbo.mSettlePeriod sp ON sp.wPeriodCodeIn = eftd.wPeriodCodeIn
			GROUP BY eftd.wAgentCodeIn, eftd.wCompNo, eftd.wDate, eftd.wCapitalCurrCode, eftd.wCustCurrCode
		),
		cteMonthRate AS(
			--SELECT wYearMth
			--	,wCurrCode
			--	,wToCurrCode
			--	,wFxRate
			--FROM dbo.mCurrencyPeriod
			--WHERE wToCurrCode = 'HKD'
			--	AND wType = 'MONTH'
			SELECT CU.wYearMth,DF.wCurrCode,DF.wToCurrCode, CU.wFxRate, DF.DefaultFxRate FROM
			(
				SELECT DISTINCT CP1.wCurrCode, CP1.wToCurrCode, ISNULL(CP1.wFxRate, 1) AS DefaultFxRate  
				FROM dbo.mCurrencyPeriod CP1
				WHERE CP1.wToCurrCode ='HKD' AND CP1.wType = 'DEFAULT'
			) AS DF LEFT JOIN
			(
				SELECT wYearMth, wCurrCode, wToCurrCode, wFxRate 
				FROM  dbo.mCurrencyPeriod
				WHERE wToCurrCode ='HKD' AND wType = 'MONTH'
			) AS CU
				ON DF.wCurrCode = CU.wCurrCode
		), cteRollSumDateTmp AS (
			SELECT crt.wAgentCodeIn, crt.wCompNo, crt.wCurrCode, '' AS wYearMth,
			crt.wType,cwl.wTranNo, cwl.wDate
			FROM cteWinLoss cwl
			LEFT JOIN cteRollTran crt ON cwl.wTranNo = crt.wTranNo
			GROUP BY crt.wAgentCodeIn, crt.wCompNo, crt.wCurrCode,
			crt.wType,cwl.wTranNo, cwl.wDate
			UNION 
			SELECT  crt.wAgentCodeIn, crt.wCompNo, crt.wCurrCode, crt.wYearMth,
				crt.wType, crt.wTranNo, crt.wDate
			FROM cteRollTran crt
			GROUP BY crt.wAgentCodeIn, crt.wCompNo, crt.wCurrCode, crt.wYearMth,
				crt.wType, crt.wTranNo, crt.wDate
		),
		cteRollSumDate AS (
			SELECT crsdt.wAgentCodeIn,crsdt.wCompNo,crsdt.wCurrCode,MAX(crsdt.wYearMth) AS wYearMth,crsdt.wType,crsdt.wTranNo,crsdt.wDate 
			FROM cteRollSumDateTmp crsdt
			GROUP BY crsdt.wAgentCodeIn,crsdt.wCompNo,crsdt.wCurrCode,crsdt.wType,crsdt.wTranNo,crsdt.wDate 
		), cteRollSum AS (
			SELECT crsd.wAgentCodeIn, crsd.wCompNo, crsd.wDate, crsd.wCurrCode, crsd.wYearMth,
			crsd.wType,
			SUM(ISNULL(crt.wRoll_Key_C,0)) AS wRoll_Key_C, SUM(ISNULL(crt.wRoll_Key_CI,0)) AS wRoll_Key_CI,
			SUM(ISNULL(crt.wRoll_Key_I,0)) AS wRoll_Key_I, SUM(ISNULL(crt.wRoll_Key_MI,0)) AS wRoll_Key_MI, SUM(ISNULL(crt.wRoll_Key_S,0)) AS wRoll_Key_S,
			SUM(ISNULL(crt.wRoll_Key_C_HKD,0)) AS wRoll_Key_C_HKD, SUM(ISNULL(crt.wRoll_Key_CI_HKD,0)) AS wRoll_Key_CI_HKD,
			SUM(ISNULL(crt.wRoll_Key_I_HKD,0)) AS wRoll_Key_I_HKD, SUM(ISNULL(crt.wRoll_Key_MI_HKD,0)) AS wRoll_Key_MI_HKD, SUM(ISNULL(crt.wRoll_Key_S_HKD,0)) AS wRoll_Key_S_HKD,
			SUM(ISNULL(crt.wRoll_Key_Total,0)) AS wRoll_Key_Total,
			SUM(ISNULL(crt.wRoll_Key_Total_HKD,0)) AS wRoll_Key_Total_HKD,
			SUM(ISNULL(crt.wRoll_C,0)) AS wRoll_C, SUM(ISNULL(crt.wRoll_CI,0)) AS wRoll_CI,
			SUM(ISNULL(crt.wRoll_I,0)) AS wRoll_I, SUM(ISNULL(crt.wRoll_MI,0)) AS wRoll_MI, SUM(ISNULL(crt.wRoll_S,0)) AS wRoll_S,
			SUM(ISNULL(crt.wRoll_C_HKD,0)) AS wRoll_C_HKD, SUM(ISNULL(crt.wRoll_CI_HKD,0)) AS wRoll_CI_HKD,
			SUM(ISNULL(crt.wRoll_I_HKD,0)) AS wRoll_I_HKD, SUM(ISNULL(crt.wRoll_MI_HKD,0)) AS wRoll_MI_HKD, SUM(ISNULL(crt.wRoll_S_HKD,0)) AS wRoll_S_HKD,
			SUM(ISNULL(crt.wRoll_Total,0)) AS wRoll_Total,
			SUM(ISNULL(crt.wRoll_Total_HKD,0)) AS wRoll_Total_HKD,
			SUM(ISNULL(cwl.wWinLoss,0)) AS wWinLoss,
			SUM(ISNULL(cwl.wWinLoss_HKD,0)) AS wWinLoss_HKD
			FROM cteRollSumDate crsd
			LEFT JOIN cteRollTran crt ON crsd.wTranNo = crt.wTranNo AND crt.wDate = crsd.wDate
			LEFT JOIN cteWinLoss cwl ON crsd.wTranNo = cwl.wTranNo AND crsd.wDate = cwl.wDate
			GROUP BY crsd.wAgentCodeIn, crsd.wCompNo, crsd.wDate, crsd.wCurrCode, crsd.wType, crsd.wYearMth
		--), cteAgentBalRollingDayA AS (
		--	SELECT mabrd.wAgentCodeIn, mabrd.wCompNo, mabrd.wDate, mabrd.wCurrCode, mabrd.wYearMth, 'A' AS wType,
		--		SUM(mabrd.wRollingAPlayTypeC) AS wRoll_C, SUM(mabrd.wRollingAPlayTypeCI) AS wRoll_CI, 
		--		SUM(mabrd.wRollingAPlayTypeI) AS wRoll_I, SUM(mabrd.wRollingAPlayTypeMI) AS wRoll_MI, SUM(mabrd.wRollingAPlayTypeS) AS wRoll_S, 
		--		SUM(mabrd.wRollingAPlay) AS wRoll_Total,
		--		SUM(mabrd.wRollingAPlayTypeCHKD) AS wRoll_C_HKD, SUM(mabrd.wRollingAPlayTypeCIHKD) AS wRoll_CI_HKD, 
		--		SUM(mabrd.wRollingAPlayTypeIHKD) AS wRoll_I_HKD, SUM(mabrd.wRollingAPlayTypeMIHKD) AS wRoll_MI_HKD, SUM(mabrd.wRollingAPlayTypeSHKD) AS wRoll_S_HKD, 
		--		SUM(mabrd.wRollingAPlayHKD) AS wRoll_Total_HKD
		--	FROM dbo.mAgentBalRollingDay mabrd
		--	GROUP BY mabrd.wAgentCodeIn, mabrd.wCompNo, mabrd.wDate, mabrd.wCurrCode, mabrd.wYearMth 
		--),cteAgentBalRollingDayB AS (
		--	SELECT mabrd.wAgentCodeIn, mabrd.wCompNo, mabrd.wDate, mabrd.wCurrCode, mabrd.wYearMth, 'B' AS wType,
		--		SUM(mabrd.wRollingBPlayTypeC) AS wRoll_C, SUM(mabrd.wRollingBPlayTypeCI) AS wRoll_CI, 
		--		SUM(mabrd.wRollingBPlayTypeI) AS wRoll_I, SUM(mabrd.wRollingBPlayTypeMI) AS wRoll_MI, SUM(mabrd.wRollingBPlayTypeS) AS wRoll_S, 
		--		SUM(mabrd.wRollingBPlay) AS wRoll_Total,
		--		SUM(mabrd.wRollingBPlayTypeCHKD) AS wRoll_C_HKD, SUM(mabrd.wRollingBPlayTypeCIHKD) AS wRoll_CI_HKD, 
		--		SUM(mabrd.wRollingBPlayTypeIHKD) AS wRoll_I_HKD, SUM(mabrd.wRollingBPlayTypeMIHKD) AS wRoll_MI_HKD, SUM(mabrd.wRollingBPlayTypeSHKD) AS wRoll_S_HKD, 
		--		SUM(mabrd.wRollingBPlayHKD) AS wRoll_Total_HKD
		--	FROM dbo.mAgentBalRollingDay mabrd
		--	GROUP BY mabrd.wAgentCodeIn, mabrd.wCompNo, mabrd.wDate, mabrd.wCurrCode, mabrd.wYearMth
		),
		cteRollResult AS (
		SELECT crt.wAgentCodeIn, crt.wCompNo, crt.wDate, crt.wCurrCode,
			cmr.wFxRate,
			crt.wType,
			crt.wRoll_Key_C, crt.wRoll_Key_CI,
			crt.wRoll_Key_I, crt.wRoll_Key_MI, crt.wRoll_Key_S,
			crt.wRoll_Key_Total,
			crt.wRoll_Key_C_HKD AS wRoll_Key_C_HKD, crt.wRoll_Key_CI_HKD AS wRoll_Key_CI_HKD,
			crt.wRoll_Key_I_HKD AS wRoll_Key_I_HKD, crt.wRoll_Key_MI_HKD AS wRoll_Key_MI_HKD, 
			crt.wRoll_Key_S_HKD AS wRoll_Key_S_HKD,
			crt.wRoll_Key_Total_HKD AS wRoll_Key_Total_HKD,
			--(CASE WHEN crt.wType = 'A' THEN ISNULL(abrda.wRoll_C,crt.wRoll_C) ELSE ISNULL(abrdb.wRoll_C,crt.wRoll_C) END) AS wRoll_C, 
			--(CASE WHEN crt.wType = 'A' THEN ISNULL(abrda.wRoll_CI,crt.wRoll_CI) ELSE ISNULL(abrdb.wRoll_CI,crt.wRoll_CI) END) AS wRoll_CI,
			--(CASE WHEN crt.wType = 'A' THEN ISNULL(abrda.wRoll_I,crt.wRoll_I) ELSE ISNULL(abrdb.wRoll_I,crt.wRoll_I) END) AS wRoll_I, 
			--(CASE WHEN crt.wType = 'A' THEN ISNULL(abrda.wRoll_MI,crt.wRoll_MI) ELSE ISNULL(abrdb.wRoll_MI,crt.wRoll_MI) END) AS wRoll_MI, 
			--(CASE WHEN crt.wType = 'A' THEN ISNULL(abrda.wRoll_S,crt.wRoll_S) ELSE ISNULL(abrdb.wRoll_S,crt.wRoll_S) END) AS wRoll_S,
			--(CASE WHEN crt.wType = 'A' THEN ISNULL(abrda.wRoll_Total,crt.wRoll_Total) ELSE ISNULL(abrdb.wRoll_Total,crt.wRoll_Total) END) AS wRoll_Total,
			--(CASE WHEN crt.wType = 'A' THEN ISNULL(abrda.wRoll_C_HKD,crt.wRoll_C_HKD) ELSE ISNULL(abrdb.wRoll_C_HKD,crt.wRoll_C_HKD) END) AS wRoll_C_HKD, 
			--(CASE WHEN crt.wType = 'A' THEN ISNULL(abrda.wRoll_CI_HKD,crt.wRoll_CI_HKD) ELSE ISNULL(abrdb.wRoll_CI_HKD,crt.wRoll_CI_HKD) END) AS wRoll_CI_HKD,
			--(CASE WHEN crt.wType = 'A' THEN ISNULL(abrda.wRoll_I_HKD,crt.wRoll_I_HKD) ELSE ISNULL(abrdb.wRoll_I_HKD,crt.wRoll_I_HKD) END) AS wRoll_I_HKD, 
			--(CASE WHEN crt.wType = 'A' THEN ISNULL(abrda.wRoll_MI_HKD,crt.wRoll_MI_HKD) ELSE ISNULL(abrdb.wRoll_MI_HKD,crt.wRoll_MI_HKD) END) AS wRoll_MI_HKD, 
			--(CASE WHEN crt.wType = 'A' THEN ISNULL(abrda.wRoll_S_HKD,crt.wRoll_S_HKD) ELSE ISNULL(abrdb.wRoll_S_HKD,crt.wRoll_S_HKD) END) AS wRoll_S_HKD,
			--(CASE WHEN crt.wType = 'A' THEN ISNULL(abrda.wRoll_Total_HKD,crt.wRoll_Total_HKD) ELSE ISNULL(abrdb.wRoll_Total_HKD,crt.wRoll_Total_HKD) END) AS wRoll_Total_HKD,
			crt.wRoll_C AS wRoll_C, 
			crt.wRoll_CI AS wRoll_CI,
			crt.wRoll_I AS wRoll_I, 
			crt.wRoll_MI AS wRoll_MI, 
			crt.wRoll_S AS wRoll_S,
			crt.wRoll_Total AS wRoll_Total,
			crt.wRoll_C_HKD AS wRoll_C_HKD, 
			crt.wRoll_CI_HKD AS wRoll_CI_HKD,
			crt.wRoll_I_HKD AS wRoll_I_HKD, 
			crt.wRoll_MI_HKD AS wRoll_MI_HKD, 
			crt.wRoll_S_HKD AS wRoll_S_HKD,
			crt.wRoll_Total_HKD AS wRoll_Total_HKD,
			ISNULL(crt.wWinLoss,0) AS wWinLoss, ISNULL(crt.wWinLoss_HKD,0) AS wWinLoss_HKD
		FROM cteRollSum crt
		--LEFT JOIN cteAgentBalRollingDayA abrda ON abrda.wType = crt.wType AND abrda.wAgentCodeIn = crt.wAgentCodeIn AND abrda.wCompNo = crt.wCompNo AND abrda.wCurrCode = crt.wCurrCode
		--LEFT JOIN cteAgentBalRollingDayB abrdb ON abrdb.wType = crt.wType AND abrdb.wAgentCodeIn = crt.wAgentCodeIn AND abrdb.wCompNo = crt.wCompNo AND abrdb.wCurrCode = crt.wCurrCode
		LEFT JOIN cteMonthRate cmr ON crt.wYearMth = cmr.wYearMth AND cmr.wCurrCode = crt.wCurrCode
		UNION
		SELECT ctb.wAgentCodeIn, ctb.wCompNo, ctb.wDate, ctb.wCurrCode,
			cmr.wFxRate, 
			(CASE WHEN ctb.wRatio > 0 THEN (CASE WHEN ctb.TelbTranVer = 1 THEN 'BT' ELSE 'BE' END) ELSE (CASE WHEN ctb.TelbTranVer = 1 THEN 'T' ELSE 'E' END) END) AS wType,
			0 AS wRoll_Key_C, 0 AS wRoll_Key_CI,
			0 AS wRoll_Key_I, 0 AS wRoll_Key_MI, 0 AS wRoll_Key_S,
			ctb.wCapital AS wRoll_Key_Total,
			0 AS wRoll_Key_C_HKD, 0 wRoll_Key_CI_HKD,
			0 AS wRoll_Key_I_HKD, 0 AS wRoll_Key_MI_HKD, 
			0 AS wRoll_Key_S_HKD,
			ctb.wCapital * ISNULL(cmr.wFxRate,1) AS wRoll_Key_Total_HKD,
			0 AS wRoll_C, 0 AS wRoll_CI,
			0 AS wRoll_I, 0 AS wRoll_MI, 0 AS wRoll_S,
			ctb.wRolling AS wRoll_Total,
			0 AS wRoll_C_HKD, 0 AS wRoll_CI_HKD,
			0 AS wRoll_I_HKD, 0 AS wRoll_MI_HKD, 
			0 AS wRoll_S_HKD,
			ctb.wRolling * ISNULL(cmr.wFxRate,1) AS wRoll_Total_HKD,
			ISNULL(ctb.wWinLoss,0) AS wWinLoss, ISNULL(ctb.wWinLoss,0) * ISNULL(cmr.wFxRate,1) AS wWinLoss_HKD
		FROM cteEasyBetData ctb
		LEFT JOIN cteMonthRate cmr ON ctb.wYearMth = cmr.wYearMth AND cmr.wCurrCode = ctb.wCurrCode
		UNION
		SELECT cfd.wAgentCodeIn, cfd.wCompNo, cfd.wDate, cfd.wCustCurrCode AS wCurrCode,
			mcp.wFxRateDivide, 'F' AS wType,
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
			ISNULL(cfd.wWinLoss,0) AS wWinLoss, ISNULL(cfd.wWinLoss,0) * ISNULL(mcp.wFxRateDivide,1) AS wWinLoss_HKD
		FROM cteForeignData cfd
		--LEFT JOIN cteMonthRate cmr ON cfd.wYearMth = cmr.wYearMth AND cmr.wCurrCode = cfd.wCapitalCurrCode
		LEFT JOIN dbo.mCurrencyPeriod mcp ON mcp.wCurrCode = 'HKD' AND mcp.wToCurrCode = cfd.wCapitalCurrCode AND mcp.wDate = cfd.wDate
		UNION 
		SELECT cod.wAgentCodeIn, cod.wCompNo, cod.wDate, cod.wCapitalCurrCode AS wCurrCode,
			cmr.wFxRate, 'Y' AS wType,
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
			ISNULL(cod.wWinLoss,0) AS wWinLoss, ISNULL(cod.wWinLoss,0) * ISNULL(cmr.wFxRate,1) AS wWinLoss_HKD
		FROM cteOperateData cod
		LEFT JOIN cteMonthRate cmr ON cod.wYearMth = cmr.wYearMth AND cmr.wCurrCode = cod.wCapitalCurrCode
		)
		SELECT crr.* FROM cteRollResult crr
		INNER JOIN dbo.mAgent ma
			ON ma.wAgentCodeIn = crr.wAgentCodeIn
		WHERE ma.wLineGrp <> 'V'











GO
