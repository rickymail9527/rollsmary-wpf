SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[spqGetOperateAppDataList] (
	/*	
		exec dbo.spqGetOperateAppDataList '2014-01-31', '2014-02-27' , 22, 'N,Y,1'   
		exec dbo.spqGetOperateAppDataList '2014-01-31', '2018-02-27' , 6, 'Y,N'  
		exec dbo.spqGetOperateAppDataList '2015-05-26', '2015-05-27' , 6, 'S,N'  
		
		exec dbo.spqGetOperateAppDataList '2015-09-09', '2015-09-10' , 2, 'Y,N' 
	*/
	@pFromDatetime DATETIME2 = '2013-12-01',
	@pToDatetime DATETIME2 = '9999-12-31',
	@pOperateComp BIGINT,
	@pParams VARCHAR(8000) -- Split with ','	--> 1 : 'Y' = show current data(在場，離場) only
	--> 2 : 'Y' = show settle data(結算) only
	--> 3 : '0' = show all wMain, '1' - 主要來貨, '2' - 其他來貨
	)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sCurrCode varchar(3)
	DECLARE @sCurrCName NVARCHAR(20)
	DECLARE @sShowCurrDataOnly VARCHAR(1)
	DECLARE @sShowSettleDataOnly VARCHAR(1)
	DECLARE @sShowIntroduceMode VARCHAR(2)
	DECLARE @sIsMainIntroduce VARCHAR(1) = 0

	SET @sShowCurrDataOnly = 'N'
	SET @sShowSettleDataOnly = 'N'
	SET @sShowIntroduceMode = '0'

	SELECT @sShowCurrDataOnly = CASE WHEN RowID = 1 THEN t.item ELSE @sShowCurrDataOnly END,
		@sShowSettleDataOnly = CASE WHEN RowID = 2 THEN t.item ELSE @sShowSettleDataOnly END,
		@sShowIntroduceMode = CASE WHEN RowID = 3 THEN t.item ELSE @sShowIntroduceMode END
	FROM fnSplit(@pParams, ',') t
	
	SET @sIsMainIntroduce = (CASE WHEN @sShowIntroduceMode = 0 THEN '' WHEN @sShowIntroduceMode = 1 THEN 'Y' ELSE 'N' END)
	--print('test:' + @sShowCurrDataOnly)
	SET @sCurrCode = 'HKD'
	SET @sCurrCName = N'港幣'
		-- 有太股的 operateTran
		;

	WITH cteMainCompTran
	AS (
		SELECT otc.wOperateTranRID,
			MIN(oc.RowID) AS wOperateCompRID
		FROM eOperateTranComp otc
		INNER JOIN eOperateTran ot
			ON ot.RowID = otc.wOperateTranRID
		INNER JOIN mOperateComp oc
			ON otc.wOperateCompRID = oc.RowID
		WHERE otc.wOperateCompRID = @pOperateComp
			AND (
				@sIsMainIntroduce = ''
				OR (wIsMainIntroduce = @sIsMainIntroduce)
				)
		-- OR (@sShowIntroduceMode = '-1' AND oc.wMain = 1)
		GROUP BY otc.wOperateTranRID
		),
		--第一場
	cteSettleTran
	AS (
		SELECT ots.wType,
			ots.wOperateTranRID,
			ots.wOperateCompRID,
			sum(ots.wRealWinLossHKD) AS wRealWinLossHKD,
			sum(ots.wRealWinLossDiffHKD) AS wRealWinLossDiffHKD
		FROM dbo.eOperateTranSettle ots
		GROUP BY ots.wType,
			ots.wOperateTranRID,
			ots.wOperateCompRID
		),
	cteOperateTran
	AS (
		/* 	OperateTran wStatus: 設定中，未開場, 2: 在場, 3: 離場, 	4: 結算	
			OperateTranDtl wOperateStatus: 1 設定中, 2 要求開場, 3 要求修改, 4 要求取消, 5 要求加彩, 6 要求離場, 9 已取消, 10 已離場	 */
		SELECT ot.RowID AS wOperateTranRID,
			ot.wLastSeqNo,
			otds.wGameSite,
			otds.wCapitalCurrCode,
			otds.wSettleCurrCode,
			otds.wPlayType,
			wFxRate = dbo.fnZeroThanOneElseValue(otds.wCapitalFxRate) / dbo.fnZeroThanOneElseValue(otds.wCapitalFxRateDiv) * dbo.fnZeroThanOneElseValue(otds.wCustFxRate) / dbo.fnZeroThanOneElseValue(otds.wCustFxRateDiv),
			wToCompFxRate = dbo.fnZeroThanOneElseValue(otds.wCapitalToCompFxRate) / dbo.fnZeroThanOneElseValue(otds.wCapitalToCompFxRateDiv) * dbo.fnZeroThanOneElseValue(otds.wCustToCompFxRate) / dbo.fnZeroThanOneElseValue(otds.wCustToCompFxRateDiv),
			MAX(ISNULL(otde.wCapital, 0)) AS wCapital,
			SUM(ISNULL(otd.wRolling, 0)) AS wRolling,
			SUM(ISNULL(otd.wWinLoss, 0)) AS wWinLoss,
			ISNULL(otde.wGunterLogin, '') AS wGunterLogin,
			ISNULL(otde.wGunterPassword, '') AS wGunterPassword,
			otds.wExternalAgentCodeName,
			otde.wUpdDt,
			otde.wCapitalTempSMSStr,
			ISNULL(otds.wOpenBalance,0) AS wStartOpenBalance,
			ISNULL(otde.wOpenBalance,0) AS wCurrOpenBalance,
			ISNULL(otde.wCapitalTempSMS,0) AS wCapitalTempSMS,
			otde.wOpenBalanceRemark,
			ISNULL(otde.wRolling, 0) AS wLastSeqRolling,
			ISNULL(otde.wWinLoss, 0) AS wLastSeqWinLoss,
			otds.wCommRate
		FROM eOperateTran ot
		INNER JOIN eOperateTranDtl otds
			ON otds.wOperateTranRID = ot.RowID
				AND otds.wSeqNo = 1
		LEFT JOIN eOperateTranDtl otde
			ON otde.wOperateTranRID = ot.RowID
				AND otde.wSeqNo = CASE ot.wLastSeqNo WHEN 0 THEN 1 ELSE ot.wLastSeqNo END
		LEFT JOIN eOperateTranDtl otd
			ON otd.wOperateTranRID = ot.RowID
		--2015-01-28 update 已佔成, show 取消
		--AND NOT (
		--	(
		--		otd.wStatusOperate = '4'
		--		AND otd.wStatusPlace = '2'
		--		)
		--	OR otd.wStatusOperate = '9'
		--	)
		--WHERE ot.wStatus != '1'
		--	AND (
		--		(
		--			ot.wEndDate IS NULL
		--			OR ot.wEndDate BETWEEN @pFromDatetime AND @pToDatetime
		--			)
		--		OR @sShowCurrDataOnly = 'Y'
		--		)
		--	AND (
		--		ot.wStatus IN ('2', '3', '4')
		--		OR @sShowCurrDataOnly = 'N'
		--		)
		--	AND (
		--		ot.wStatus IN ('4')
		--		OR @sShowSettleDataOnly = 'N'
		--		)
		WHERE
			(ot.wStatus IN ('4')
			OR @sShowSettleDataOnly = 'N')
			AND 
			(
				((ot.wEndDate IS NULL
					OR ot.wEndDate BETWEEN @pFromDatetime AND @pToDatetime) AND @sShowCurrDataOnly != 'S')
				OR @sShowCurrDataOnly = 'Y'
				OR (@sShowCurrDataOnly = 'S' AND ot.wCurDateTime BETWEEN @pFromDatetime AND DATEADD(day, 1, @pToDatetime))
				) -- 1,2,3,4 都show @sShowCurrDataOnly = 'Y'
			AND ((ot.wLastSeqNo = otde.wSeqNo and otde.wStatusOperate != 9) OR ot.wLastSeqNo != otde.wSeqNo)
		GROUP BY ot.RowID,
			ot.wLastSeqNo,
			otds.wGameSite,
			otds.wCapitalCurrCode,
			otds.wSettleCurrCode,
			otds.wCapitalFxRate,
			otds.wCapitalFxRateDiv,
			otds.wCustFxRate,
			otds.wCustFxRateDiv,
			otds.wCapitalToCompFxRate,
			otds.wCapitalToCompFxRateDiv,
			otds.wCustToCompFxRate,
			otds.wCustToCompFxRateDiv,
			otds.wPlayType,
			otde.wGunterLogin,
			otde.wGunterPassword,
			otds.wExternalAgentCodeName,
			otde.wUpdDt,
			otde.wCapitalTempSMSStr,
			otds.wOpenBalance,
			otde.wOpenBalance,
			otde.wCapitalTempSMS,
			otde.wOpenBalanceRemark,
			otde.wRolling,
			otde.wWinLoss,
			otds.wCommRate
		)
	SELECT TOP 60 ot.RowID,
		ot.wRefNo,
		ot.wAgentCodeIn,
		otd.wCapitalCurrCode AS wCurrCode,
		c.wCName AS wCurrCName,
		cc.wCName AS wSettleCurrCName,
		otd.wCapitalCurrCode,
		--        wFxRate,
		wFxRate = otd.wToCompFxRate,
		ISNULL(otd.wCapital, 0) AS wCapital,
		ISNULL(otd.wRolling, 0) AS wRolling,
		ISNULL(otd.wWinLoss, 0) AS wWinLoss,
		ot.wCapitalHKD,
		ot.wRollingHKD,
		ot.wWinLossHKD,
		ISNULL(otd.wLastSeqRolling, 0) AS wLastSeqRolling,
		ISNULL(otd.wLastSeqWinLoss, 0) AS wLastSeqWinLoss,
		-- 成數, 來貨人用
		ot.wMutiplyPercentage,
		wOpCapitalSubmittedHKD = ot.wRollingHKD * (ot.wMutiplyPercentage / 100),
		-- 太股佔成, 上下數用
		wCompRatio = ISNULL(otc.wRatio, 0),
		wDateTime = ISNULL(ot.wEndDate, ot.wStartDate),
		ot.wCurDateTime,
		ot.wStartDate,
		ot.wEndDate,
		ot.wIntroducer,
		ot.wCompCommRate,
		wGameSite = lu.wTitle,
		-- NULL 係未結算, 0 係平手, 所以唔用ISNULL
		wCompWinLossHKD = otsc.wRealWinLossHKD + otsc.wRealWinLossDiffHKD,
		--		wCompRollingHKD = CASE ot.wStatus WHEN '4' THEN wRollingHKD * (ISNULL(otc.wRatio, 0) / 100) ELSE 0 END,
		--		wCompCapitalHKD = CASE ot.wStatus WHEN '4' THEN wCapitalHKD ELSE 0 END,
		wCompRollingHKD = CASE ot.wStatus WHEN '4' THEN (otd.wRolling * otd.wToCompFxRate) * (ISNULL(otc.wRatio, 0) / 100) ELSE 0 END,
		wCompCapitalHKD = CASE ot.wStatus WHEN '4' THEN (otd.wCapital * otd.wToCompFxRate) ELSE 0 END,
		wCustWinLossHKD = ots.wRealWinLossHKD,
		wStatus = CASE ot.wLastSeqNo WHEN 0 THEN '5' ELSE ot.wStatus END,
		wPlayType = CASE otd.wPlayType WHEN 'TEL' THEN N'電投' WHEN 'LIVE' THEN N'現場' END,
		wPlayTypeURL = CASE otd.wPlayType WHEN 'TEL' THEN 'http://www.ms737.com/mobile' WHEN 'LIVE' THEN '' END,
		ot.wLastSeqNo,
		ISNULL(otd.wGunterLogin, '') AS wGunterLogin,
		ISNULL(otd.wGunterPassword, '') AS wGunterPassword,
		wAgentCode = a.wAgentCode,
		wAgentCName = ISNULL(a.wCName, otd.wExternalAgentCodeName),
		otd.wUpdDt,
		wCapitalTempSMSStr,
		ISNULL(wStartOpenBalance,0) AS wStartOpenBalance,
		ISNULL(wCurrOpenBalance,0) AS wCurrOpenBalance,
		ISNULL(wCapitalTempSMS,0) AS wCapitalTempSMS,
		otd.wOpenBalanceRemark AS wRemark,
		otd.wCommRate
	INTO #sOperateTranDtl
	FROM cteOperateTran otd
	INNER JOIN eOperateTran ot
		ON ot.RowID = otd.wOperateTranRID
	LEFT JOIN mCurrency c
		ON c.wCurrCode = otd.wCapitalCurrCode
	LEFT JOIN mCurrency cc
		ON cc.wCurrCode = otd.wSettleCurrCode
	LEFT JOIN mAgent a
		ON ot.wAgentCodeIn = a.wAgentCodeIn
	INNER JOIN cteMainCompTran fil
		ON ot.RowID = fil.wOperateTranRID
	LEFT JOIN eOperateTranComp otc
		ON ot.rowid = otc.wOperateTranRID
			AND otc.wOperateCompRID = fil.wOperateCompRID
	LEFT JOIN cteSettleTran otsc
		ON ot.RowID = otsc.wOperateTranRID
			AND otsc.wType = 'COMP'
			AND fil.wOperateCompRID = otsc.wOperateCompRID
	LEFT JOIN cteSettleTran ots
		ON ot.RowID = ots.wOperateTranRID
			AND ots.wType = 'CUST'
	LEFT JOIN mLookUp lu
		ON otd.wGameSite = lu.wCode
			AND lu.wType = 'OPERATESITE'
			AND lu.wActive = 'Y'
	ORDER BY
		--ot.wStatus,
		otd.wUpdDt DESC,
		ot.wCurDateTime DESC

	SELECT RowID,
		wRefNo,
		wAgentCodeIn,
		wCurrCode,
		wCurrCName,
		wSettleCurrCName,
		wCapitalCurrCode,
		wFxRate,
		wCapital,
		wRolling,
		wWinLoss,
		wCapitalHKD,
		wRollingHKD,
		wWinLossHKD,
		wLastSeqRolling,
		wLastSeqWinLoss,
		wMutiplyPercentage,
		wOpCapitalSubmittedHKD,
		wCompRatio,
		wDateTime,
		wCurDateTime,
		wStartDate,
		wEndDate,
		wIntroducer,
		wCompCommRate,
		wGameSite,
		wCompWinLossHKD,
		wCompRollingHKD,
		wCompCapitalHKD,
		wCustWinLossHKD,
		wStatus,
		wPlayType,
		wPlayTypeURL,
		wLastSeqNo,
		wGunterLogin,
		wGunterPassword,
		wAgentCode,
		wAgentCName,
		wUpdDt,
		wCapitalTempSMSStr,
		wStartOpenBalance,
		wCurrOpenBalance,
		wCapitalTempSMS,
		wRemark,
		sotd.wCommRate
	FROM #sOperateTranDtl sotd
	ORDER BY 
		wStatus,
		wUpdDt DESC,
		wCurDateTime DESC
	/*SELECT * FROM #sOperateTranDtl
	*/
END



GO
