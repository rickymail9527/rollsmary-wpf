/*賭場上下數報表*/
--exec [spq].[GetRptCompWinLossTran] 0,'','','','HKD'
CREATE PROCEDURE [spq].[GetRptCompWinLossTran]
	(
	  @pCompNo INT = 0,
	  @pCageCodeIn VARCHAR(14),
	  @pLocation VARCHAR(50) = '',
	  @pYearMth VARCHAR(6) = '',
	  @pCurrCode VARCHAR(3) = 'HKD'
	)
AS
	BEGIN
		SET NOCOUNT ON;

		--SELECT ecwlt.RowID, ecwlt.wCompNo, mclg.wLineGrpCompCName as wCName, mclg.wLineGrpCompEName as wEName, ecwlt.wCurrCode, ecwlt.wPeriodCodeIn, ecwlt.wCurDateTime, ecwlt.wDate, ecwlt.wWinLossAmt, ecwlt.wMthWinLossAmt,
		--	ecwlt.wBuyChipAmt, ecwlt.wMthBuyChipAmt, ecwlt.wRollingAmt, ecwlt.wMthRollingAmt, ecwlt.wCasinoWinLossAmt, ecwlt.wUpdBy, ecwlt.wUpdDt, mu.wCName AS wUpdCName
		--FROM dbo.eCompWinLossTran ecwlt 
		--INNER JOIN dbo.mCompany mc ON mc.wCompNo = ecwlt.wCompNo
		--INNER JOIN dbo.mCompanyLineGrp mclg ON mclg.wCompNo = mc.wCompNo AND mclg.wLineGrp = '' AND mclg.wExpireYearMth = ''
		--INNER JOIN dbo.mSettlePeriod msp ON msp.wPeriodCodeIn = ecwlt.wPeriodCodeIn
		--LEFT JOIN dbo.mUsr mu ON mu.RowID = ecwlt.wUpdBy
		--WHERE 
		--	(ecwlt.wCompNo = @pCompNo OR @pCompNo = 0)
		--AND (mc.wLocation = @pLocation OR @pLocation = '')
		--AND msp.wYear + msp.wMonth = @pYearMth
		--ORDER BY ecwlt.wDate
		
		SELECT
			ecwlt.wDate,
			ecwltd.wChipType,
			ecwlt.wCompNo,
			ecwlt.wCageCodeIn,
			mclg.wLineGrpCompCName AS wCompCName,
			mclg.wLineGrpCompEName AS wCompEName,
			mlu.wTitle AS wCompName,
			ecwltd.wCurrCode,
			ecwltd.wWinLossAmt,
			ecwltd.wWinLossAmt * ( ISNULL(emefr.wFxRate, 1) ) / emefr.wFxRateDivide  AS wWinLossToCurrAmt,
			ecwltd.wBuyChipAmt,
			ecwltd.wBuyChipAmt * ( ISNULL(emefr.wFxRate, 1) ) / emefr.wFxRateDivide AS wBuyChipToCurrAmt,
			ecwltd.wRollingAmt,
			ecwltd.wRollingAmt * ( ISNULL(emefr.wFxRate, 1) ) / emefr.wFxRateDivide AS wRollingToCurrAmt,
			ecwltd.wCasinoWinLossAmt,
			ecwltd.wCasinoWinLossAmt * ( ISNULL(emefr.wFxRate, 1) ) / emefr.wFxRateDivide AS wCasinoWinLossToCurrAmt,
			mc.wSortSeq
		FROM
			dbo.eCompWinLossTran ecwlt
			INNER JOIN dbo.eCompWinLossTranDtl ecwltd
			ON ecwlt.RowID = ecwltd.wCompWLTranRowID
			INNER JOIN dbo.mCompany mc
			ON mc.wCompNo = ecwlt.wCompNo
			INNER JOIN dbo.mCage cg
			ON cg.wCageCodeIn = ecwlt.wCageCodeIn
			INNER JOIN dbo.mCompanyLineGrp mclg
			ON mclg.wCompNo = mc.wCompNo and mclg.wCageCodeIn = cg.wCageCodeIn
			   AND mclg.wLineGrp = ''
			   AND mclg.wExpireYearMth = ''
		--INNER JOIN dbo.mSettlePeriod msp ON msp.wPeriodCodeIn = ecwlt.wPeriodCodeIn
			INNER JOIN dbo.mSettlePeriod msp
			ON msp.wCompNo = ecwlt.wCompNo AND msp.wCageCodeIn = ecwlt.wCageCodeIn
			LEFT JOIN dbo.eMthEndFxRate emefr
			ON emefr.wCurrCode = ecwltd.wCurrCode
			   AND emefr.wToCurrCode = @pCurrCode
			   AND emefr.wYearMth = @pYearMth
			   AND emefr.wType = 'ACCT_WL'
			LEFT JOIN dbo.mUsr mu
			ON mu.RowID = ecwlt.wUpdBy
			LEFT JOIN dbo.mLookUp AS mlu
			ON mlu.wCode = ecwltd.wCompName
			AND mlu.wType = 'ACCT_WL_COMP'
		WHERE
			( ecwlt.wCompNo = @pCompNo
			  OR @pCompNo = 0 )
			AND (ecwlt.wCageCodeIn = @pCageCodeIn
				OR @pCageCodeIn =''
			)
			AND ( mc.wLocation = @pLocation
				  OR @pLocation = '' )
			AND msp.wYear + msp.wMonth = @pYearMth
			AND ecwlt.wDate BETWEEN msp.wStartDate AND msp.wEndDate
		ORDER BY
			ecwlt.wDate,
			ecwltd.wCurrCode;

	--ORDER BY ecwlt.wDate DESC
	END;