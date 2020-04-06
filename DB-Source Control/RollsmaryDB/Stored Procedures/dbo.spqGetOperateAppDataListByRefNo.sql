SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

/*
select * from eoperatetranDtl
where wstatus = 4
order by RowId desc

exec dbo.spqGetOperateAppDataListByRefNo 'YTA014270'
*/
CREATE PROCEDURE [dbo].[spqGetOperateAppDataListByRefNo] (@pRefNo varchar(20))
AS
BEGIN
	SET NOCOUNT ON;

	SELECT * FROM eOperateTran ot
	INNER JOIN eOperateTranComp otc
	ON otc.wOperateTranRID = ot.RowID
	WHERE ot.wRefNo = @pRefNo

	SELECT eotc.wOperateCompRID,
		ot.RowID,
		ot.wCompNo,
		ot.wCageCodeIn,
		ot.wCurDateTime,
		ot.wDate,
		ot.wShift,
		ot.wPeriodCodeIn,
		ot.wRefNo,
		ot.wSPIOURefNo,
		ot.wIntroducer,
		ot.wAgentCodeIn,
		ot.wCustomerRID,
		ot.wCompCommRate,
		ot.wStatus,
		ot.wStatusSMS,
		ot.wMutiplyPercentage,
		ot.wCapitalHKD,
		ot.wRollingHKD,
		ot.wWinLossHKD,
		ot.wUpdBy,
		ot.wUpdDt,
		ot.wStartDate,
		ot.wEndDate,
		ot.wLastSeqNo,
		ot.wCustCName,
		ot.wIsMainIntroduce,
		ot.wIsAllowSubmitRatio,
		ot.wLastSubmitRatioDt,
		ot.wOccupiedPercentage,
		ot.wNotifiedComp,
		ot.wRefNoOutside,
		ot.wMultiplyOutside,
		ot.wCompGroup,
		sum(isnull(otsc.wRealWinLossHKD, 0)) + sum(isnull(otsc.wRealWinLossDiffHKD, 0)) AS wCompWinLossHKD,
		eotc.wRatio as wCompRatio,
		eotc.wCommRate AS wCompCommRate,
		c.wCName AS wCurrCName
	FROM eOperateTran ot
	LEFT JOIN dbo.eOperateTranComp eotc
		ON ot.RowID = eotc.wOperateTranRID
	LEFT JOIN eOperateTranDtl otd
		ON otd.wOperateTranRID = ot.RowID
	LEFT JOIN dbo.eOperateTranSettle otsc
		ON ot.RowID = otsc.wOperateTranRID
	LEFT JOIN mCurrency c
		ON c.wCurrCode = otd.wCapitalCurrCode
	WHERE ot.wRefNo = @pRefNo
	GROUP BY  eotc.wOperateCompRID,
		ot.RowID,
		ot.wCompNo,
		ot.wCageCodeIn,
		ot.wCurDateTime,
		ot.wDate,
		ot.wShift,
		ot.wPeriodCodeIn,
		ot.wRefNo,
		ot.wSPIOURefNo,
		ot.wIntroducer,
		ot.wAgentCodeIn,
		ot.wCustomerRID,
		ot.wCompCommRate,
		ot.wStatus,
		ot.wStatusSMS,
		ot.wMutiplyPercentage,
		ot.wCapitalHKD,
		ot.wRollingHKD,
		ot.wWinLossHKD,
		ot.wUpdBy,
		ot.wUpdDt,
		ot.wStartDate,
		ot.wEndDate,
		ot.wLastSeqNo,
		ot.wCustCName,
		ot.wIsMainIntroduce,
		ot.wIsAllowSubmitRatio,
		ot.wLastSubmitRatioDt,
		ot.wOccupiedPercentage,
		ot.wNotifiedComp,
		ot.wRefNoOutside,
		ot.wMultiplyOutside,
		ot.wCompGroup,
		otsc.wRealWinLossHKD,
		otsc.wRealWinLossDiffHKD,
		eotc.wRatio,
		eotc.wCommRate,
		c.wCName
			--SELECT eotc.wOperateCompRID, 
			--		ot.RowID AS wOperateTranRID,
			--		eotc.wRatio AS wCompRatio,
			--		sum(isnull(otsc.wRealWinLossHKD, 0))+sum(isnull(otsc.wRealWinLossDiffHKD, 0)) AS wCompWinLossHKD,
			--		ot.wStatus,
			--		ot.wLastSeqNo,
			--		otds.wGameSite,
			--		otds.wCapitalCurrCode,
			--		otds.wPlayType,
			--		wFxRate = dbo.fnZeroThanOneElseValue(otds.wCapitalFxRate) / dbo.fnZeroThanOneElseValue(otds.wCapitalFxRateDiv) * dbo.fnZeroThanOneElseValue(otds.wCustFxRate) / dbo.fnZeroThanOneElseValue(otds.wCustFxRateDiv),
			--		wToCompFxRate = dbo.fnZeroThanOneElseValue(otds.wCapitalToCompFxRate) / dbo.fnZeroThanOneElseValue(otds.wCapitalToCompFxRateDiv) * dbo.fnZeroThanOneElseValue(otds.wCustToCompFxRate) / dbo.fnZeroThanOneElseValue(otds.wCustToCompFxRateDiv),
			--		ot.wCapitalHKD,
			--		ot.wRollingHKD,
			--		ot.wWinLossHKD,
			--		ISNULL(otde.wGunterLogin, '') AS wGunterLogin,
			--		ISNULL(otde.wGunterPassword, '') AS wGunterPassword,
			--		otds.wExternalAgentCodeName,
			--		otde.wUpdDt,
			--		otde.wCapitalTempSMSStr
			--	FROM eOperateTran ot
			--	LEFT JOIN dbo.eOperateTranComp eotc
			--	ON ot.RowID = eotc.wOperateTranRID
			--	INNER JOIN eOperateTranDtl otds
			--		ON otds.wOperateTranRID = ot.RowID
			--			AND otds.wSeqNo = 1
			--	LEFT JOIN eOperateTranDtl otde
			--		ON otde.wOperateTranRID = ot.RowID
			--			AND otde.wSeqNo = ot.wLastSeqNo
			--	LEFT JOIN eOperateTranDtl otd
			--		ON otd.wOperateTranRID = ot.RowID
			--	LEFT JOIN dbo.eOperateTranSettle otsc
			--	ON ot.RowID = otsc.wOperateTranRID
			--		AND eotc.wOperateTranRID = otsc.wOperateTranRID
			--		AND otsc.wType = 'COMP'
			--	WHERE ot.wRefNo = @pRefNo
			--	GROUP BY eotc.wOperateCompRID, 
			--		ot.RowID,
			--		eotc.wRatio,
			--		ot.wStatus,
			--		ot.wLastSeqNo,
			--		otds.wGameSite,
			--		otds.wCapitalCurrCode,
			--		otds.wCapitalFxRate,
			--		otds.wCapitalFxRateDiv,
			--		otds.wCustFxRate,
			--		otds.wCustFxRateDiv,
			--		otds.wCapitalToCompFxRate,
			--		otds.wCapitalToCompFxRateDiv,
			--		otds.wCustToCompFxRate,
			--		otds.wCustToCompFxRateDiv,
			--		otds.wPlayType,
			--		ot.wCapitalHKD,
			--		ot.wRollingHKD,
			--		ot.wWinLossHKD,
			--		otde.wGunterLogin,
			--		otde.wGunterPassword,
			--		otds.wExternalAgentCodeName,
			--		otde.wUpdDt,
			--		otde.wCapitalTempSMSStr
END



GO
